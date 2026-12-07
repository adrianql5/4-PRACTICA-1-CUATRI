"""Sube imaxes de proba ao bucket de entrada e mostra o que aparece no de saída.

Uso:  uv run scripts/probar.py
"""
import os
import time
from io import BytesIO

import boto3
from botocore.config import Config
from PIL import Image, ImageDraw

s3 = boto3.client(
    "s3", endpoint_url="http://localhost:4566", region_name="us-east-1",
    aws_access_key_id="test", aws_secret_access_key="test",
    config=Config(s3={"addressing_style": "path"}),
)

img = Image.new("RGB", (800, 400), "tomato")  # apaisada
ImageDraw.Draw(img).ellipse((100, 50, 700, 350), fill="royalblue")
buf = BytesIO()
img.save(buf, "PNG")

s3.put_object(Bucket="imaxes-entrada", Key="proba.png", Body=buf.getvalue())
s3.put_object(Bucket="imaxes-entrada", Key="notas.txt", Body=b"isto non e unha imaxe")
print("Subidos proba.png e notas.txt. Agardando ao pipeline...")

for _ in range(30):
    time.sleep(2)
    obxs = s3.list_objects_v2(Bucket="imaxes-saida").get("Contents", [])
    if any(o["Key"].startswith("thumbnail/") for o in obxs):
        break
for o in obxs:
    print(" ", o["Key"], o["Size"], "bytes")
