resource "aws_network_interface" "terrNetworkInterface" {
  subnet_id       = aws_subnet.terrSubnet.id
  private_ips     = [var.public_instance_private_ip]
  security_groups = [aws_security_group.terrSecurityGroup.id]

  tags = {
    Name = "terrNetworkInterface"
  }
}

resource "aws_eip" "terrEip" {
  domain                    = "vpc"
  network_interface         = aws_network_interface.terrNetworkInterface.id
  associate_with_private_ip = var.public_instance_private_ip
  depends_on                = [aws_internet_gateway.terrIgw, aws_instance.Ec2instance-one]

  tags = {
    Name = "terrEip"
  }
}

resource "aws_key_pair" "terraform_key" {
  key_name   = "ec2-terraform"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "aws_instance" "Ec2instance-one" {
  ami               = var.ami_id
  instance_type     = var.production_instance_type
  availability_zone = var.availability_zone
  key_name          = aws_key_pair.terraform_key.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.terrNetworkInterface.id
  }

  tags = {
    Name = "prod-server"
  }
}

resource "aws_instance" "dev-server-1" {
  ami                    = var.ami_id
  instance_type          = var.development_instance_one_type
  availability_zone      = var.availability_zone
  key_name               = aws_key_pair.terraform_key.key_name
  subnet_id              = aws_subnet.terrSubnetPrivate.id
  vpc_security_group_ids = [aws_security_group.terrSecurityGroup.id]

  tags = {
    Name = "dev-server-1"
  }
}

resource "aws_instance" "dev-server-2" {
  ami                    = var.ami_id
  instance_type          = var.development_instance_two_type
  availability_zone      = var.availability_zone
  key_name               = aws_key_pair.terraform_key.key_name
  subnet_id              = aws_subnet.terrSubnetPrivate.id
  vpc_security_group_ids = [aws_security_group.terrSecurityGroup.id]

  tags = {
    Name = "dev-server-2"
  }
}
