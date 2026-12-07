"""Utilidades compartidas polas funcións Lambda.

Contrato de TODAS as etapas do pipeline
---------------------------------------
Cada etapa é unha función Lambda cun `handler(event, context)`. Recibe unha
imaxe indicada pola sua ubicación en S3 e, se a procesa, devolve a ubicación da 
imaxe resultante:

    entrada:  {"bucket": "...", "key": "..."}   (tamén se acepta un evento S3 real)
    saída:    {"bucket": "...", "key": "..."}   (a imaxe resultante)
              ou None se a imaxe se descarta e o pipeline debe parar

"bucket" é o nome do bucket de S3 e "key" é o nome do obxecto dentro del
(por exemplo, "fotos/gato.png").

Variables de contorno que usan estas funcións
---------------------------------------------
- OUTPUT_BUCKET:    bucket onde se gardan as imaxes procesadas (lea gardar_imaxe).
- FUNCTION_PREFIX:  prefixo dos nomes das Lambdas (lea invocar).
Ambas as define Terraform no bloque `environment` de cada Lambda.
"""
import json
import os
from io import BytesIO
from urllib.parse import unquote_plus

import boto3
from botocore.config import Config
from PIL import Image

# Os clientes de boto3 créanse UNHA vez, ao cargar o módulo, e fóra das funcións.
# Lambda reutiliza o contedor entre invocacións, así que non hai que crear un
# cliente novo en cada chamada.
#
# Floci inxecta a variable AWS_ENDPOINT_URL dentro das Lambdas, e boto3 faina
# servir: por iso as chamadas van a Floci e non a AWS, sen configurar nada máis.
#
# addressing_style="path" fai que o bucket vaia na ruta da URL
# (http://host/bucket/key) en vez de no nome do dominio (http://bucket.host/key),
# que en local non se resolvería.
_s3 = boto3.client("s3", config=Config(s3={"addressing_style": "path"}))
_lambda = boto3.client("lambda")


def extraer_obxecto(event: dict) -> dict:
    """Le a imaxe a procesar do evento que recibe a Lambda.

    Unha Lambda pode ser chamada de dúas maneiras, e esta función entende as dúas:

    1) Invocación directa (así chama o pipeline ás etapas):
           {"bucket": "imaxes-entrada", "key": "gato.png"}

    2) Evento de S3 (o que recibe o pipeline cando se sobe unha imaxe ao bucket).
       Trae os datos dentro de "Records":
           {"Records": [{"s3": {"bucket": {"name": "imaxes-entrada"},
                                "object": {"key": "gato.png"}}}]}
       S3 codifica o nome do obxecto como unha URL (un espazo vira "+", e "ñ"
       vira "%C3%B1"), polo que hai que descodificalo con unquote_plus. Só se
       le o primeiro rexistro: aquí cada evento trae unha soa imaxe.

    Devolve {"bucket": "...", "key": "..."}, ou None se o evento non trae
    ningunha imaxe (por exemplo, o s3:TestEvent que S3 envía á cola SQS).
    """
    # Evento SQS: o evento S3 vai como texto JSON en Records[0]["body"].
    if event.get("Records") and event["Records"][0].get("eventSource") == "aws:sqs":
        event = json.loads(event["Records"][0]["body"])
    if event.get("Records"):
        s3 = event["Records"][0]["s3"]
        return {"bucket": s3["bucket"]["name"], "key": unquote_plus(s3["object"]["key"])}
    if "bucket" in event and "key" in event:
        return {"bucket": event["bucket"], "key": event["key"]}
    # Mensaxe sen Records (p.ex. s3:TestEvent ao crear a notificación): ignórase.
    return None


def ler_imaxe(bucket: str, key: str) -> Image.Image:
    """Descarga unha imaxe de S3 e devólvea como obxecto PIL.Image.

    Pasos:
      1. get_object pide o obxecto a S3. A súa clave "Body" é un fluxo de bytes
         e .read() descárgao enteiro a memoria.
      2. BytesIO envolve eses bytes como se fosen un ficheiro, que é o que espera
         Image.open (non hai ficheiros en disco nunha Lambda).
      3. Image.open le só a cabeceira; img.load() obriga a ler e descodificar
         os píxeles agora, así a imaxe queda cargada de verdade.

    Se o obxecto non é unha imaxe válida, Pillow lanza unha excepción
    (UnidentifiedImageError) e a Lambda falla.
    """
    corpo = _s3.get_object(Bucket=bucket, Key=key)["Body"].read()
    img = Image.open(BytesIO(corpo))
    img.load()
    return img


def gardar_imaxe(img: Image.Image, etapa: str, key_orixinal: str) -> dict:
    """Garda unha imaxe procesada en S3 e devolve onde quedou.

    - Bucket: o da variable de contorno OUTPUT_BUCKET.
    - Nome: "<etapa>/<nome do ficheiro orixinal>". Por exemplo, para a etapa
      "marcos" e a entrada "fotos/gato.png" gárdase "marcos/gato.png": consérvase
      só o nome do ficheiro (sen as carpetas) e a etapa pasa a ser o "directorio".
    - Formato: PNG se o nome remata en ".png" e JPEG en calquera outro caso.
      JPEG non admite transparencia nin paleta, polo que se a imaxe está noutro
      modo que RGB ou L (escala de grises) convértese antes a RGB.

    Pillow garda a imaxe nun buffer en memoria (BytesIO) e despois sóbese a S3
    con put_object.

    Devolve {"bucket": ..., "key": ...} co sitio da imaxe gardada, que é o que
    debe devolver o `handler` da etapa para que o pipeline llo pase á seguinte.
    """
    bucket = os.environ["OUTPUT_BUCKET"]
    nome = key_orixinal.rsplit("/", 1)[-1]
    formato = "PNG" if nome.lower().endswith(".png") else "JPEG"
    if formato == "JPEG" and img.mode not in ("RGB", "L"):
        img = img.convert("RGB")
    buf = BytesIO()
    img.save(buf, format=formato)
    key = f"{etapa}/{nome}"
    _s3.put_object(Bucket=bucket, Key=key, Body=buf.getvalue())
    return {"bucket": bucket, "key": key}


def invocar(etapa: str, obj: dict):
    """Invoca a Lambda dunha etapa e devolve o seu resultado.

    O nome da Lambda é "<FUNCTION_PREFIX>-<etapa>" (por exemplo, "imaxes-vertical"):
    o prefixo vén da variable de contorno FUNCTION_PREFIX, que define Terraform.

    A invocación é síncrona (por defecto, tipo "RequestResponse"): a chamada
    agarda a que a outra Lambda remate e devolve a súa resposta. Hai que enviar
    e recibir os datos como bytes, polo que:
      - `obj` convértese a JSON e codifícase como bytes (Payload=...).
      - A resposta chega en resposta["Payload"], un fluxo de bytes: .read()
        descárgao e json.loads converte o JSON de novo nun dict (ou None).

    Se a función chamada lanza unha excepción, Lambda non fai fallar a chamada a
    invoke(): devolve a resposta con unha clave extra "FunctionError", e en
    "Payload" vai o detalle do erro (errorMessage, errorType...).

    Devolve unha tupla (resultado, fallou):
      - resultado: o que devolveu a función ({"bucket","key"} ou None),
                   ou o detalle do erro se a función fallou.
      - fallou:    True se a función lanzou unha excepción, False se non.
    """
    resposta = _lambda.invoke(
        FunctionName=f"{os.environ['FUNCTION_PREFIX']}-{etapa}",
        Payload=json.dumps(obj).encode(),
    )
    resultado = json.loads(resposta["Payload"].read())
    return resultado, "FunctionError" in resposta
