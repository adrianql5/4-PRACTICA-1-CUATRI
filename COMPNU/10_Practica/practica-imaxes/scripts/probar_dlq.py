"""(Opcional, ampliación SQS) Sube unha "imaxe" rota e agarda a que acabe na cola de fallidas.

Uso:  uv run scripts/probar_dlq.py
Tarda uns 3 minutos: 3 intentos x 60 s de visibility timeout.
"""
import time

import boto3
from botocore.config import Config

kw = dict(endpoint_url="http://localhost:4566", region_name="us-east-1",
          aws_access_key_id="test", aws_secret_access_key="test")
s3 = boto3.client("s3", config=Config(s3={"addressing_style": "path"}), **kw)
sqs = boto3.client("sqs", **kw)

s3.put_object(Bucket="imaxes-entrada", Key="roto.png", Body=b"isto non e un png")
dlq = sqs.get_queue_url(QueueName="imaxes-fallidas")["QueueUrl"]
print("Subido roto.png. Agardando a que se esgoten os reintentos (ata 4 min)...")

for _ in range(24):
    time.sleep(10)
    msgs = sqs.receive_message(QueueUrl=dlq, MaxNumberOfMessages=1).get("Messages")
    if msgs:
        print("Mensaxe na cola de fallidas:")
        print(msgs[0]["Body"][:300])
        break
else:
    print("Non apareceu ningunha mensaxe na cola de fallidas.")
