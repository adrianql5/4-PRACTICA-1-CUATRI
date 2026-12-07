from PIL import ImageOps

from imaxes.common import extraer_obxecto, gardar_imaxe, ler_imaxe


def handler(event, context):
    obj = extraer_obxecto(event)
    img = ler_imaxe(obj["bucket"], obj["key"])
    img = ImageOps.grayscale(img)
    return gardar_imaxe(img, "branco_negro", obj["key"])
