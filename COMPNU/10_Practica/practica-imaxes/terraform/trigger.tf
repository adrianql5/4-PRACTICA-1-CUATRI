# Ampliación SQS: subir un ficheiro ao bucket "entrada" envía unha mensaxe á cola
# SQS "entrada" (s3:ObjectCreated:*). A cola dispara a Lambda do pipeline mediante
# o aws_lambda_event_source_mapping de sqs.tf.


resource "aws_s3_bucket_notification" "entrada" {
  bucket = aws_s3_bucket.entrada.id
  queue {
    queue_arn = aws_sqs_queue.entrada.arn
    events    = ["s3:ObjectCreated:*"]
  }
  depends_on = [aws_sqs_queue_policy.entrada]
}
