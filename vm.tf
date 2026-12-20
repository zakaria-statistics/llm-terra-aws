resource "random_password" "admin" {
  length           = 20
  override_special = "_-"
}

resource "aws_vpc" "openwebui" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "openwebui-vpc"
  }
}

resource "aws_subnet" "openwebui" {
  vpc_id                  = aws_vpc.openwebui.id
  cidr_block              = cidrsubnet(aws_vpc.openwebui.cidr_block, 4, 1)
  map_public_ip_on_launch = false
  availability_zone       = "${var.region}a"
  tags = {
    Name = "openwebui-subnet"
  }
}

resource "aws_internet_gateway" "openwebui" {
  vpc_id = aws_vpc.openwebui.id
  tags = {
    Name = "openwebui-igw"
  }
}

resource "aws_route_table" "openwebui" {
  vpc_id = aws_vpc.openwebui.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.openwebui.id
  }
  tags = {
    Name = "openwebui-rt"
  }
}

resource "aws_route_table_association" "openwebui" {
  subnet_id      = aws_subnet.openwebui.id
  route_table_id = aws_route_table.openwebui.id
}

resource "aws_security_group" "openwebui" {
  vpc_id = aws_vpc.openwebui.id
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "openwebui_allow_web_ssh"
  }
}

resource "aws_key_pair" "openwebui" {
  key_name   = "openwebui-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
  tags = {
    Name = "openwebui_ssh_key"
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Allocate a new Elastic IP
resource "aws_eip" "openwebui" {
  domain = "vpc"
  tags = {
    Name = "openwebui_eip"
  }
}


resource "aws_instance" "openwebui" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.openwebui.id
  vpc_security_group_ids      = [aws_security_group.openwebui.id]
  key_name                    = aws_key_pair.openwebui.key_name
  associate_public_ip_address = false

  tags = {
    Name = "openwebui_server_instance"
  }

  user_data = templatefile("${path.module}/scripts/provision.sh", {
    admin_email    = var.admin_email
    admin_password = random_password.admin.result
  })

  root_block_device {
    volume_size = 64
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  depends_on = [aws_route_table_association.openwebui]
}

# Associate it with your instance
resource "aws_eip_association" "openwebui" {
  instance_id   = aws_instance.openwebui.id
  allocation_id = aws_eip.openwebui.id
}

resource "terracurl_request" "openwebui" {
  name   = "Check LLM Server"
  url    = "http://${aws_eip.openwebui.public_ip}"
  method = "GET"

  depends_on     = [aws_eip_association.openwebui]
  response_codes = [200]
  max_retry      = 120
  retry_interval = 10

}
