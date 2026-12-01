resource "aws_vpc" "TerrVPC" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "TerrVPC"
  }
}

resource "aws_internet_gateway" "terrIgw" {
  vpc_id = aws_vpc.TerrVPC.id

  tags = {
    Name = "TerrIgw"
  }
}

resource "aws_route_table" "terrRouteTable" {
  vpc_id = aws_vpc.TerrVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.terrIgw.id
  }

  tags = {
    Name = "TerrRouteTable"
  }
}

resource "aws_route_table" "terrRouteTablePrivate" {
  vpc_id = aws_vpc.TerrVPC.id

  tags = {
    Name = "TerrRouteTablePrivate"
  }
}

resource "aws_subnet" "terrSubnet" {
  vpc_id                  = aws_vpc.TerrVPC.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "TerrSubnet"
  }
}

resource "aws_subnet" "terrSubnetPrivate" {
  vpc_id                  = aws_vpc.TerrVPC.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "TerrSubnetPrivate"
  }
}

resource "aws_route_table_association" "terrRouteTableAssociation" {
  subnet_id      = aws_subnet.terrSubnet.id
  route_table_id = aws_route_table.terrRouteTable.id
}

resource "aws_route_table_association" "terrRouteTableAssociationPrivate" {
  subnet_id      = aws_subnet.terrSubnetPrivate.id
  route_table_id = aws_route_table.terrRouteTablePrivate.id
}

resource "aws_security_group" "terrSecurityGroup" {
  vpc_id      = aws_vpc.TerrVPC.id
  name        = "terrSecurityGroup"
  description = "Allow approved SSH and public HTTP/HTTPS traffic"

  dynamic "ingress" {
    for_each = var.ssh_allowed_cidrs

    content {
      description = "SSH from an approved CIDR"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terrSecurityGroup"
  }
}
