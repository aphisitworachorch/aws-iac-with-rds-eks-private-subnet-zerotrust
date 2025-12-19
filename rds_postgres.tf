resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "rds-pg-dev-subnet-group"
  depends_on = [aws_subnet.private-subnet]
  subnet_ids = [aws_subnet.private-subnet["ap-southeast-1a"].id, aws_subnet.private-subnet["ap-southeast-1b"].id]

  tags = {
    Name       = "rds-pg-dev-subnet-group"
    owners     = local.owners
    evironment = local.environment
  }
}

resource "aws_db_instance" "default" {
  allocated_storage         = 20
  identifier                = var.postgresql_db_name
  storage_type              = "gp3"
  engine                    = "postgres"
  engine_version            = "18.1"
  instance_class            = var.postgresql_db_instance_type
  db_name                   = var.postgresql_db_database_name
  username                  = var.postgresql_db_username
  password                  = var.postgresql_db_password
  final_snapshot_identifier = "postgresql-snapshot"
  publicly_accessible       = false
  vpc_security_group_ids    = [aws_security_group.instance.id]
  db_subnet_group_name      = aws_db_subnet_group.db_subnet_group.name
  tags = {
    Name        = var.postgresql_db_name
    owners      = local.owners
    environment = local.environment
  }
}

resource "aws_security_group" "instance" {
  name   = "rds-pg-dev-sg"
  vpc_id = aws_vpc.vpc.id
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.vpc.cidr_block]
  }
  egress {
    protocol    = -1
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "address" {
  description = "The address to connect to the DB instance."
  value       = aws_db_instance.default.address
}

output "arn" {
  description = "The ARN of the DB instance."
  value       = aws_db_instance.default.arn
}
