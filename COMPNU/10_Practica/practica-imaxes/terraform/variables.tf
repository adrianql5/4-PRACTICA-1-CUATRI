variable "prefixo" {
  description = "Prefixo dos nomes dos recursos (buckets, Lambdas, rol, colas). Se o cambiades, cambiade tamén os nomes dos buckets en scripts/probar*.py."
  type        = string
  default     = "imaxes"
}
