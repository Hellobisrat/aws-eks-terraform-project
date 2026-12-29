resource "aws_db_subnet_group" "postgres" {
  name = "${local.cluster_name}-db-subnet-group"
  subnet_ids = [aws_subnet.private_zone1.id, aws_subnet.private_zone2.id]
  tags = { Name = "${local.cluster_name}-db-subnet-group" }
}
resource "aws_db_instance" "postgres" {
  identifier = "${local.cluster_name}-postgres"
  engine = "postgres"
  instance_class = var.db_instance_class
  allocated_storage = var.db_allocated_storage
  storage_type = "gp3"
  storage_encrypted = true
  db_name = "appdb"
  username = "appadmin"
  manage_master_user_password = true
  db_subnet_group_name = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible = false
  backup_retention_period = 7
  multi_az = var.db_multi_az
  deletion_protection = var.db_deletion_protection
  skip_final_snapshot = var.db_skip_final_snapshot
  # Required when skip_final_snapshot is false at deletion time.
  final_snapshot_identifier = "${local.cluster_name}-postgres-final"
  tags = { Name = "${local.cluster_name}-postgres" }
}
