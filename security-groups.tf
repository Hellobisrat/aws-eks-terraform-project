resource "aws_security_group" "rds" {
  name = "${local.cluster_name}-rds-sg"
  description = "PostgreSQL access from EKS cluster security group"
  vpc_id = aws_vpc.main.id
  tags = { Name = "${local.cluster_name}-rds-sg" }
}
resource "aws_vpc_security_group_ingress_rule" "rds_from_eks" {
  security_group_id = aws_security_group.rds.id
  referenced_security_group_id = aws_eks_cluster.eks.vpc_config[0].cluster_security_group_id
  from_port = 5432
  to_port = 5432
  ip_protocol = "tcp"
  description = "PostgreSQL from EKS nodes (broad node-level access)"
}
