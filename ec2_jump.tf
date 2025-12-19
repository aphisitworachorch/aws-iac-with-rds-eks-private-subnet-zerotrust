resource "twingate_remote_network" "ap_aws_network" {
  name = "AP AWS Network"
}

resource "twingate_connector" "ap_aws_connector" {
  remote_network_id = twingate_remote_network.ap_aws_network.id
}

resource "twingate_connector_tokens" "ap_aws_connector_tokens" {
  connector_id = twingate_connector.ap_aws_connector.id
}

resource "twingate_group" "ap_aws_group" {
  name = "AP AWS Group"
}

resource "twingate_resource" "ap_aws_resources" {
  depends_on        = [aws_eks_cluster.eks]
  name              = "AP AWS Resources"
  address           = replace(aws_eks_cluster.eks.endpoint, "https://", "")
  remote_network_id = twingate_remote_network.ap_aws_network.id

  access_group {
    group_id = twingate_group.ap_aws_group.id
  }

  protocols = {
    allow_icmp = true
    tcp = {
      policy = "RESTRICTED"
      ports  = ["22", "6443", "1433", "6379"]
    }
    udp = {
      policy = "ALLOW_ALL"
    }
  }

}

data "aws_ami" "twingate" {
  most_recent = true

  filter {
    name   = "name"
    values = ["twingate/images/hvm-ssd/twingate-amd64-*"]
  }

  owners = ["617935088040"] # Twingate
}

resource "aws_security_group" "allow_ssh" {
  name        = var.jumpbox_security_group_name
  description = "Allow SSH traffic"
  vpc_id      = aws_vpc.vpc.id
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    protocol    = "-1"
    to_port     = 0
  }
  tags = {
    Name        = var.jumpbox_security_group_name
    owners      = local.owners
    environment = local.environment
  }
}

resource "aws_instance" "server" {
  ami                         = data.aws_ami.twingate.id
  instance_type               = var.jumpbox_instance_type
  key_name                    = var.keypair_name
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.public-subnet["ap-southeast-1a"].id
  vpc_security_group_ids      = [aws_security_group.allow_ssh.id]
  depends_on                  = [aws_subnet.public-subnet]

  user_data = <<-EOT
    #!/bin/bash
    set -e
    mkdir -p /etc/twingate/
    {
      echo TWINGATE_URL="https://${var.tg_network}.twingate.com"
      echo TWINGATE_ACCESS_TOKEN="${twingate_connector_tokens.ap_aws_connector_tokens.access_token}"
      echo TWINGATE_REFRESH_TOKEN="${twingate_connector_tokens.ap_aws_connector_tokens.refresh_token}"
    } > /etc/twingate/connector.conf
    sudo systemctl enable --now twingate-connector
  EOT

  tags = {
    Name        = var.jumpbox_name
    owners      = local.owners
    environment = local.environment
  }
}
