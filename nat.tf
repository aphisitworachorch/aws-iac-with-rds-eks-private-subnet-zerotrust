resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name        = "nat"
    owners      = local.owners
    environment = local.environment
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public-subnet["ap-southeast-1a"].id

  tags = {
    Name        = "nat"
    owners      = local.owners
    environment = local.environment
  }

  depends_on = [aws_subnet.public-subnet, aws_internet_gateway.igw]
}
