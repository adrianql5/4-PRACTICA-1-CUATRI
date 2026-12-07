output "vpc_id" {
  description = "ID de la VPC"
  value       = aws_vpc.main.id
}

output "subnet_ids" {
  description = "Mapa clave de subred => ID real"
  value       = { for k, s in aws_subnet.subnets : k => s.id }
}

output "s3_ingesta_arn" {
  description = "ARN del bucket de ingesta"
  value       = aws_s3_bucket.inxesta.arn
}

output "sqs_main_url" {
  description = "URL de la cola principal"
  value       = aws_sqs_queue.main.url
}

output "worker_role_arn" {
  description = "ARN del rol del worker"
  value       = aws_iam_role.worker.arn
}
