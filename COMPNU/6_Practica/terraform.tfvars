project_name = "cn-p6-adrian"

subnets = {
  public-a = { cidr = "10.0.1.0/24", az = "a", public = true }
  public-b = { cidr = "10.0.2.0/24", az = "b", public = true }
  private  = { cidr = "10.0.10.0/24", az = "a", public = false }
}

ingress_rules = [
  { port = 80, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], description = "HTTP" },
  { port = 443, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"], description = "HTTPS" },
  { port = 9090, protocol = "tcp", cidr_blocks = ["10.0.0.0/16"], description = "Metricas internas" }
]
