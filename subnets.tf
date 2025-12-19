resource "aws_subnet" "public-subnet" {
  for_each                = var.public_subnet_vpc_cidr
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = {
    Name                                            = "public-${each.key}"
    "kubernetes.io/role/elb"                        = "1" #this instruct the kubernetes to create public load balancer in these subnets
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "owned"
    owners                                          = local.owners
    environment                                     = local.environment
  }
}

resource "aws_subnet" "private-subnet" {
  for_each                = var.private_subnet_vpc_cidr
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = {
    Name                                            = "private-${each.key}"
    "kubernetes.io/role/elb"                        = "1" #this instruct the kubernetes to create public load balancer in these subnets
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "owned"
    owners                                          = local.owners
    environment                                     = local.environment
  }
}
