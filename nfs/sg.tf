resource "aws_security_group" "sg" {
  name   = "bastion-sg"
  vpc_id = var.vpc_id
  # SSH from your own IP only
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }
  # NFS from inside the VPC only
  dynamic "ingress" {
    for_each = var.ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = [var.vpc_cidr]
    }
  }
  #outboud rule for updates and other outbound traffic
  dynamic "egress" {
    for_each = var.eports
    content {
      from_port   = egress.value
      to_port     = egress.value
      protocol    = -1
      cidr_blocks = [var.internet]
    }
  }
  
}