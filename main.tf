# Add your code here: 

# 1. Create a subnet
resource "aws_subnet" "grafana" {
  vpc_id = var.vpc_id
  cidr_block = "10.0.3.0/24"
  availability_zone = "eu-central-1a"

  tags = {
    Name = "grafana"
  }
}
# 2. Create an Internet Gateway and attach it to the vpc
resource "aws_internet_gateway" "mate-aws-grafana-lab" {
  vpc_id = var.vpc_id

  tags = {
    Name = "mate-aws-grafana-lab"
  }
}
# 3. Configure routing for the Internet Gateway
resource "aws_route_table" "mate-aws-grafana-lab" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mate-aws-grafana-lab.id
  }

  tags = {
    Name = "mate-aws-grafana-lab"
  }
}

resource "aws_route_table_association" "grafana" {
  subnet_id = aws_subnet.grafana.id
  route_table_id = aws_route_table.mate-aws-grafana-lab.id
}

# 4. Create a Security Group and inbound rules
resource "aws_security_group" "mate-aws-grafana-lab" {
  name = "mate-aws-grafana-lab"
  vpc_id = var.vpc_id

  ingress {
    description = "Grafana UI"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "mate-aws-grafana-lab"
  }
}

resource "aws_vpc_security_group_ingress_rule" "grafana-ui" {
  security_group_id = aws_security_group.mate-aws-grafana-lab.id

  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 3000
  to_port = 3000
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.mate-aws-grafana-lab.id

  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.mate-aws-grafana-lab.id

  cidr_ipv4 = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port = 443
  to_port = 443
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.mate-aws-grafana-lab.id

  cidr_ipv4 = "172.18.80.1/32"
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
}
# 5. Uncommend (and update the value of security_group_id if required) outbound rule - it required 
# to allow outbound traffic from your virtual machine: 
 resource "aws_vpc_security_group_egress_rule" "allow_all_eggress" {
   security_group_id = aws_security_group.mate-aws-grafana-lab.id
   cidr_ipv4   = "0.0.0.0/0"
   ip_protocol = -1
 }
