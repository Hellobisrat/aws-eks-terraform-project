resource "aws_subnet" "private_zone1" {
  vpc_id = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[0]
  availability_zone = local.zone1
  tags = { Name = "${var.env}-private-${local.zone1}", "kubernetes.io/role/internal-elb" = "1" }
}
resource "aws_subnet" "private_zone2" {
  vpc_id = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[1]
  availability_zone = local.zone2
  tags = { Name = "${var.env}-private-${local.zone2}", "kubernetes.io/role/internal-elb" = "1" }
}
resource "aws_subnet" "public_zone1" {
  vpc_id = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[0]
  availability_zone = local.zone1
  map_public_ip_on_launch = true
  tags = { Name = "${var.env}-public-${local.zone1}", "kubernetes.io/role/elb" = "1" }
}
resource "aws_subnet" "public_zone2" {
  vpc_id = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[1]
  availability_zone = local.zone2
  map_public_ip_on_launch = true
  tags = { Name = "${var.env}-public-${local.zone2}", "kubernetes.io/role/elb" = "1" }
}
