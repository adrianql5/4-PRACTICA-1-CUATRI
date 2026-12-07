# locals usase para definir variables que non se supon que o usuario final deba tocar

locals {
  etapas = ["filtrar", "vertical", "marcos", "branco_negro", "thumbnail"]
  zip    = "${path.module}/../build/lambda.zip"
}

resource "aws_s3_bucket" "entrada" {
  bucket = "${var.prefixo}-entrada"
}

resource "aws_s3_bucket" "saida" {
  bucket = "${var.prefixo}-saida"
}

resource "aws_iam_role" "lambda" {
  name = "${var.prefixo}-lambda"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# EXEMPLO: unha Lambda (a etapa branco_negro).
# TODO 1: substituíde este recurso por un único recurso con for_each que cree
#         unha Lambda por cada etapa de local.etapas (nome: "<prefixo>-<etapa>",
#         handler: "imaxes.<etapa>.handler").
resource "aws_lambda_function" "etapa" {
  for_each = toset(local.etapas)

  function_name    = "${var.prefixo}-${each.key}"
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.13"
  handler          = "imaxes.${each.key}.handler"
  filename         = local.zip
  source_code_hash = filebase64sha256(local.zip)
  timeout          = 30
  memory_size      = 256

  environment {
    variables = {
      OUTPUT_BUCKET = aws_s3_bucket.saida.bucket
    }
  }
}

# TODO 2: Lambda "<prefixo>-pipeline" (handler imaxes.pipeline.handler,
#         timeout 60) co environment FUNCTION_PREFIX = var.prefixo.
#         O recurso debe chamarse "pipeline" (aws_lambda_function.pipeline):
#         trigger.tf (xa feito) fai referencia a el.

resource "aws_lambda_function" "pipeline" {
  function_name    = "${var.prefixo}-pipeline"
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.13"
  handler          = "imaxes.pipeline.handler"
  filename         = local.zip
  source_code_hash = filebase64sha256(local.zip)
  timeout          = 60
  memory_size      = 256

  environment {
    variables = {
      FUNCTION_PREFIX = var.prefixo
    }
  }
}
