env = "prod"
aws_region = "us-east-1"
eks_name = "myeks"
# Verify this version is supported in your region before applying.
eks_version = "1.34"
vpc_cidr = "10.20.0.0/16"
private_subnet_cidrs = ["10.20.0.0/19", "10.20.32.0/19"]
public_subnet_cidrs = ["10.20.64.0/19", "10.20.96.0/19"]
node_instance_type = "t3.large"
node_desired_size = 3
node_min_size = 2
node_max_size = 5
# REPLACE with your real trusted public IPv4 /32 before deploying.
eks_public_access_cidrs = ["203.0.113.10/32"]
db_instance_class = "db.t3.medium"
db_allocated_storage = 100
db_multi_az = true
db_deletion_protection = true
db_skip_final_snapshot = false
# NOTE: This example retains a single zonal NAT; redesign for production HA.
