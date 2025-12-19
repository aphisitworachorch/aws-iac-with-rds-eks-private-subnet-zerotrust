# IAM role for eks

resource "aws_iam_role" "role" {
  name = "aws-cluster-iam-role"
  tags = {
    Name        = "aws-cluster-iam-role"
    tag-key     = "aws-cluster-iam-role"
    owners      = local.owners
    environment = local.environment
  }

  assume_role_policy = <<POLICY
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": [
                    "eks.amazonaws.com"
                ]
            },
            "Action": "sts:AssumeRole"
        }
    ]
}
POLICY
}

# eks policy attachment

resource "aws_iam_role_policy_attachment" "role_policy_attachment" {
  role       = aws_iam_role.role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# bare minimum requirement of eks

resource "aws_eks_cluster" "eks" {
  name     = var.eks_cluster_name
  role_arn = aws_iam_role.role.arn

  vpc_config {
    endpoint_private_access = true
    endpoint_public_access  = false
    subnet_ids              = [aws_subnet.private-subnet["ap-southeast-1a"].id, aws_subnet.private-subnet["ap-southeast-1b"].id]
  }

  tags = {
    Name        = var.eks_cluster_name
    owners      = local.owners
    environment = local.environment
  }

  depends_on = [aws_iam_role_policy_attachment.role_policy_attachment]
}

resource "aws_vpc_security_group_ingress_rule" "allow_k8s_443" {
  security_group_id = aws_security_group.jumpbox.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "allow_k8s_10250" {
  security_group_id = aws_security_group.jumpbox.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 10250
  ip_protocol       = "tcp"
  to_port           = 10250
}

resource "aws_vpc_security_group_ingress_rule" "allow_k8s_53_tcp" {
  security_group_id = aws_security_group.jumpbox.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 53
  ip_protocol       = "tcp"
  to_port           = 53
}

resource "aws_vpc_security_group_ingress_rule" "allow_k8s_53_udp" {
  security_group_id = aws_security_group.jumpbox.id
  cidr_ipv4         = aws_vpc.vpc.cidr_block
  from_port         = 53
  ip_protocol       = "udp"
  to_port           = 53
}

resource "aws_security_group" "jumpbox" {
  name   = "jumpbox-to-eks"
  vpc_id = aws_vpc.vpc.id
}
