output "vpc_id" { value = aws_vpc.main.id }
output "eks_cluster_name" { value = aws_eks_cluster.eks.name }
output "eks_cluster_endpoint" { value = aws_eks_cluster.eks.endpoint }
output "eks_cluster_security_group_id" { value = aws_eks_cluster.eks.vpc_config[0].cluster_security_group_id }
output "frontend_ecr_url" { value = aws_ecr_repository.frontend.repository_url }
output "backend_ecr_url" { value = aws_ecr_repository.backend.repository_url }
output "rds_endpoint" { value = aws_db_instance.postgres.address }
output "rds_master_secret_arn" { value = aws_db_instance.postgres.master_user_secret[0].secret_arn }
