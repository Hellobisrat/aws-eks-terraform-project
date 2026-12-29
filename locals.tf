data "aws_availability_zones" "available" { state = "available" }
locals {
  cluster_name = "${var.env}-${var.eks_name}"
  zone1 = data.aws_availability_zones.available.names[0]
  zone2 = data.aws_availability_zones.available.names[1]
  common_tags = {
    Environment = var.env
    Project     = var.eks_name
    ManagedBy   = "Terraform"
  }
}
