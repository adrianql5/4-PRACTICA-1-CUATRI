"""Composición: executa as etapas en orde invocando cada Lambda."""
from imaxes.common import extraer_obxecto, invocar

ETAPAS = ["filtrar", "vertical", "marcos", "branco_negro", "thumbnail"]


def handler(event, context):
    # TODO: executar as etapas de ETAPAS en orde, pasando a saída de cada unha
    # como entrada da seguinte. Usade invocar() de common.py (xa feita: lede o
    # seu docstring para ver que recibe e que devolve).
    #
    # Guía:
    #   1. Obtede o obxecto do evento (S3).
    #   2. Para cada etapa, chamade a invocar() co obxecto actual.
    #   3. Hai tres casos despois de cada etapa:
    #        - A etapa fallou: lanzade unha excepción, dicindo que etapa foi.
    #        - A etapa devolveu None: a imaxe descártase. Paradea e devolvede
    #          {"estado": "descartada", "etapa": etapa}.
    #        - A etapa devolveu un obxecto novo: é a entrada da seguinte.
    #   4. Cando acaben todas, devolvede {"estado": "ok", **obj}.
    obj = extraer_obxecto(event)
    if obj is None:
        return {"estado": "ignorado"}
    for etapa in ETAPAS:
        resultado, fallou = invocar (etapa, obj)
        if fallou:
            raise RuntimeError(f"Fallou a etapa {etapa}: {resultado}")
        if resultado is None:
            return {"estado": "descartada", "etapa": etapa}
        obj = resultado
    return {"estado": "ok", **obj}
