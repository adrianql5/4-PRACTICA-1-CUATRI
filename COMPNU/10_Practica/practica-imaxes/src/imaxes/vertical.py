from imaxes.common import extraer_obxecto, gardar_imaxe, ler_imaxe


def handler(event, context):
    # TODO: se a imaxe é apaisada (máis ancha que alta), rotala para que quede
    # en vertical.
    #
    # Guía:
    #   1. Obtede o obxecto e lede a imaxe, como en branco_negro.py.
    #   2. Decidide se hai que rotala a partir das súas dimensións. Se xa é
    #      vertical (ou cadrada), déixase igual. A imaxe que devolve ler_imaxe()
    #      é un obxecto PIL.Image, que garda o seu tamaño en atributos (mirade a
    #      documentación da clase Image: width, height, size).
    #   3. Pillow ten un método para rotar imaxes. Mirade na súa documentación
    #      que opción evita que a imaxe quede cortada ao cambiar de orientación.
    #   4. Gardade o resultado coa etapa "vertical".
    obj=extraer_obxecto(event)
    img = ler_imaxe(obj["bucket"], obj["key"])
    if img.width > img.height:
        img = img.rotate(90, expand=True) 

    return gardar_imaxe(img, "vertical", obj["key"])
