resource "aws_s3_bucket" "inxesta" {
  bucket = "${var.project_name}-inxesta-datos"
}

resource "aws_s3_bucket_versioning" "inxesta" {
  bucket = aws_s3_bucket.inxesta.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "inxesta" {
  bucket = aws_s3_bucket.inxesta.id

  rule {
    id     = "expirar-30-dias"
    status = "Enabled"

    filter {}

    expiration {
      days = 30
    }
  }

  depends_on = [aws_s3_bucket_versioning.inxesta]
}


resource "aws_s3_bucket" "legacy" {
  bucket = "${var.project_name}-legacy-audit"
}

import {
  to = aws_s3_bucket.legacy
  id = "${var.project_name}-legacy-audit"
}
