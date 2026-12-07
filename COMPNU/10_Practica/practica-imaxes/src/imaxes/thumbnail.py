from imaxes.common import extraer_obxecto, gardar_imaxe, ler_imaxe


def handler(event, context):
    # TODO: xerar un thumbnail de como máximo 128x128 píxeles, mantendo a proporción.
    #
    # Guía:
    #   1. Obtede o obxecto e lede a imaxe, como en branco_negro.py.
    #   2. Pillow ten un método pensado para xerar miniaturas sen deformar a
    #      imaxe. Mirade na documentación como se usa e, sobre todo, se devolve
    #      unha imaxe nova ou modifica a que xa tedes.
    #   3. Gardade o resultado coa etapa "thumbnail".
    obj=extraer_obxecto(event)
    img=ler_imaxe(obj["bucket"],obj["key"])
    img.thumbnail((128,128))
    return gardar_imaxe(img, "thumbnail", obj["key"])
