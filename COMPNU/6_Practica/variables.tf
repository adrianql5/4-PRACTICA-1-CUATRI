variable "aws_region" {
  type        = string
  default     = "eu-west-1"
  description = "Rexión AWS emulada en Floci"
}

variable "emulator_endpoint" {
  type        = string
  default     = "http://localhost:4566"
  description = "URL do endpoint de Floci"
}

variable "project_name" {
  type        = string
  description = "Prefixo identificativo do proxecto"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "Bloque CIDR principal da rede"
}

variable "subnets" {
  type = map(object({
    cidr   = string
    az     = string
    public = bool
  }))
  description = "Subredes a crear dentro de la vpc"
}

variable "ingress_rules" {
  type = list(object({
    port        = number
    protocol    = string
    cidr_blocks = list(string)
    description = string
  }))
  description = "Reglas de entrada del security group perimetral"
}


