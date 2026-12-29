# Development cost tradeoff: one zonal NAT gateway shared across two AZs.
# For production, use per-AZ NAT gateways and separate private route tables.
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = { Name = "${var.env}-nat-eip" }
}
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id = aws_subnet.public_zone1.id
  depends_on = [aws_internet_gateway.igw]
  tags = { Name = "${var.env}-nat" }
}
