resource "aws_instance" "instances" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance-type
  key_name      = var.sshkey
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.sg.id]
  associate_public_ip_address = true


  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"

  
}


  
  tags = {
    Name = "bastion-host"
  }

  # Ensure the key pair exists before SSH provisioning
  depends_on = [aws_key_pair.key-pair]

  connection {
      type        = "ssh"
      user        = "ubuntu"
      private_key = tls_private_key.private-key.private_key_pem
      host        = self.public_ip
  }

  provisioner "file" {
    source      = "scripts/bootstrap-bastion.sh"
    destination = "/home/ubuntu/bootstrap-bastion.sh"
  }

  provisioner "file" {
    source      = "pod/blueapp.yml"
    destination = "/home/ubuntu/blueapp.yml"
  }

  
  provisioner "remote-exec" {
    inline = [
      "chmod +x /home/ubuntu/bootstrap-bastion.sh",
      "sudo /home/ubuntu/bootstrap-bastion.sh"
    ]

    
  }

  
}




# resource "aws_instance" "instances" {
#   ami           = data.aws_ami.ubuntu.id
#   instance_type = var.instance-type
#   key_name      = var.sshkey
#   metadata_options {
#     http_endpoint = "enabled"
#     http_tokens   = "required"
#   }
#   subnet_id                   =  var.subnet_id
#   vpc_security_group_ids      = [aws_security_group.sg.id] 
#   associate_public_ip_address = true
#   tags = {
#     "Name" : "bastion-host"
#   }
# }
