resource "aws_sqs_queue" "fallidas" {
  name = "${var.prefixo}-fallidas"
}

resource "aws_sqs_queue" "entrada" {
  name                       = "${var.prefixo}-entrada"
  visibility_timeout_seconds = 60
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.fallidas.arn
    maxReceiveCount     = 3
  })
}

resource "aws_sqs_queue_policy" "entrada" {
  queue_url = aws_sqs_queue.entrada.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.entrada.arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_s3_bucket.entrada.arn } }
    }]
  })
}

resource "aws_lambda_event_source_mapping" "entrada" {
  event_source_arn = aws_sqs_queue.entrada.arn
  function_name    = aws_lambda_function.pipeline.arn
  batch_size       = 1
}
