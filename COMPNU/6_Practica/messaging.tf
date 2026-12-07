resource "aws_sqs_queue" "dlq" {
  name                      = "${var.project_name}-eventos-dlq"
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue" "main" {
  name = "${var.project_name}-eventos-main"

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = 3
  })
}
