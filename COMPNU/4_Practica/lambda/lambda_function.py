"""Lambda: copia ficheros PHP desde S3 a EFS de forma atomica.

Variables de entorno:
  TARGET_DIR      Directorio de montaje del EFS (por defecto /mnt/efs)
  ALLOWED_PREFIX  Prefijo S3 permitido (por defecto "" = todos)
  ALLOWED_EXT     Extensiones permitidas, separadas por coma (por defecto .php)
  MAX_BYTES       Tamano maximo del fichero (por defecto 1 MiB)
"""
import logging
import os
import tempfile
from urllib.parse import unquote_plus

import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")

TARGET_DIR = os.environ.get("TARGET_DIR", "/mnt/efs")
ALLOWED_PREFIX = os.environ.get("ALLOWED_PREFIX", "")
ALLOWED_EXT = tuple(
    e.strip().lower() for e in os.environ.get("ALLOWED_EXT", ".php").split(",") if e.strip()
)
MAX_BYTES = int(os.environ.get("MAX_BYTES", 1024 * 1024))


def _deploy(bucket, key):
    """Copia UN objeto de S3 al EFS de forma segura.

    Parametros:
      bucket: nombre del bucket de S3 donde se ha subido el fichero.
      key:    "ruta" del objeto dentro del bucket. En S3 no hay carpetas
              reales: la key es el nombre completo del objeto, por ejemplo
              "index.php" o "web/index.php" (aqui "web/" seria un prefijo).

    Pasos:
      1. Valida prefijo y extension (ignora lo que no sea un .php esperado).
      2. Comprueba el tamano (no vacio y menor que MAX_BYTES).
      3. Descarga a un fichero temporal en el EFS y lo renombra al final.
    """
    # 1. Filtros: si no cumple, se ignora sin error.
    if ALLOWED_PREFIX and not key.startswith(ALLOWED_PREFIX):
        logger.info("Ignorado (prefijo no permitido): %s", key)
        return
    if not key.lower().endswith(ALLOWED_EXT):
        logger.info("Ignorado (extension no permitida): %s", key)
        return

    # Nos quedamos solo con el nombre del fichero: "web/index.php" -> "index.php".
    # basename tambien evita que una key maliciosa como "../../etc/x" escriba
    # fuera del directorio de destino (path traversal).
    filename = os.path.basename(key)
    if not filename:
        return
    dest = os.path.join(TARGET_DIR, filename)

    # 2. head_object pide solo los metadatos (no descarga el contenido).
    head = s3.head_object(Bucket=bucket, Key=key)
    if head["ContentLength"] == 0 or head["ContentLength"] > MAX_BYTES:
        raise ValueError(f"Tamano invalido ({head['ContentLength']} bytes) para {key}")

    # 3. Descarga segura. El temporal se crea en el MISMO directorio (EFS) que el
    #    destino para que os.replace sea una operacion atomica: Apache ve
    #    siempre la version antigua completa o la nueva completa, nunca a medias.
    fd, tmp_path = tempfile.mkstemp(dir=TARGET_DIR, prefix=f".{filename}.", suffix=".tmp")
    try:
        with os.fdopen(fd, "wb") as f:
            s3.download_fileobj(bucket, key, f)  # S3 -> fichero temporal
            f.flush()
            os.fsync(f.fileno())  # fuerza la escritura real al EFS
        os.chmod(tmp_path, 0o644)  # lectura para todos (Apache puede leerlo)
        os.replace(tmp_path, dest)  # renombrado atomico: publica la nueva version
    except Exception:
        # Si algo falla, borramos el temporal y relanzamos el error
        # (aparecera en CloudWatch y la invocacion contara como error).
        if os.path.exists(tmp_path):
            os.remove(tmp_path)
        raise
    logger.info("Desplegado s3://%s/%s -> %s", bucket, key, dest)


def lambda_handler(event, context):
    """Punto de entrada: Lambda lo llama cada vez que se dispara el trigger de S3.

    Parametros:
      event:    diccionario con los datos del evento. Para S3 contiene una lista
                "Records" (normalmente con un solo elemento) con esta forma:
                  {"Records": [{"eventName": "ObjectCreated:Put",
                                "s3": {"bucket": {"name": "mi-bucket"},
                                       "object": {"key": "index.php"}}}]}
      context:  informacion de la ejecucion (id de la peticion, tiempo restante,
                memoria...). En esta practica no se usa.

    Devuelve un diccionario; con un trigger de S3 el valor devuelto se ignora.
    """
    for record in event.get("Records", []):
        bucket = record["s3"]["bucket"]["name"]
        # La key llega codificada como URL (los espacios son "+", la "n" con
        # tilde "%C3%B1", etc.); unquote_plus la devuelve a su nombre real.
        key = unquote_plus(record["s3"]["object"]["key"])
        logger.info("Evento %s: s3://%s/%s", record.get("eventName"), bucket, key)
        _deploy(bucket, key)
    return {"status": "ok"}
