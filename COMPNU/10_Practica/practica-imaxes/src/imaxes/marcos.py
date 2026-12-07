from PIL import ImageOps
from imaxes.common import extraer_obxecto, gardar_imaxe, ler_imaxe


def handler(event, context):
    # TODO: engadir un marco branco de 20 píxeles arredor da imaxe.
    #
    # Guía:
    #   1. Obtede o obxecto e lede a imaxe, como en branco_negro.py.
    #   2. O módulo ImageOps de Pillow ten unha función para engadir bordes.
    #      Mirade na documentación que parámetros leva.
    #   3. Unha imaxe de Pillow ten un "modo" (img.mode) que di como se
    #      representan os seus píxeles: "RGB" (cor), "L" (escala de grises),
    #      "RGBA" (cor con transparencia), "P" (paleta)... A función que engade
    #      o marco conserva o modo da imaxe de entrada, e a cor pódese indicar
    #      polo seu nome (por exemplo, "white"). Non fai falta facer nada máis,
    #      pero se queredes que o resultado sexa sempre en cor (RGB), podedes
    #      converter a imaxe antes de engadir o marco (mirade na documentación
    #      o método Image.convert).
    #   4. Gardade o resultado coa etapa "marcos".
    obj = extraer_obxecto(event)
    img=ler_imaxe(obj["bucket"],obj["key"])
    img = img.convert("RGB")
    img=ImageOps.expand(img, border=20, fill="white")
    return gardar_imaxe(img, "marcos", obj["key"])
