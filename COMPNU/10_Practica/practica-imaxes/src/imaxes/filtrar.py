from imaxes.common import extraer_obxecto

EXTENSIONS = (".jpg", ".jpeg", ".png")


def handler(event, context):
    # TODO: devolver o obxecto se é unha imaxe e None se hai que descartalo.
    #
    # Guía:
    #   1. Obtede o {"bucket", "key"} do evento con extraer_obxecto(event)
    #      (igual que en branco_negro.py).
    #   2. Mirade se o nome do ficheiro (obj["key"]) remata nalgunha das
    #      extensións de EXTENSIONS. Ollo coas maiúsculas: "FOTO.JPG" tamén vale
    #      (pista: str.lower()). str.endswith() acepta unha tupla de extensións.
    #   3. Se NON é unha imaxe, devolvede None: o pipeline descartará o ficheiro.
    #   4. Se SI é unha imaxe, devolvede obj tal cal. Esta etapa non le nin
    #      garda imaxes en S3: só decide se o ficheiro segue ou non no pipeline.
    obj = extraer_obxecto(event)
    if not obj["key"].lower().endswith(EXTENSIONS):
        return None 
    return obj
