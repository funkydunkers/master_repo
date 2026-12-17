
#using tls method with rsa to choose key also

# RSA key of size 4096 bits
resource "tls_private_key" "rsa-4096-example" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# creating aws key pair and register public key to aws portal
resource "aws_key_pair" "deployer" {
  key_name   = var.login_key_name
  public_key = tls_private_key.rsa-4096-example.public_key_openssh
  depends_on = [ tls_private_key.rsa-4096-example ]
}

# storing private key in client machine
resource "local_file" "prem_keyfile" {
  
    content = tls_private_key.rsa-4096-example.private_key_pem
   # content = "value of public_ip is ${aws_instance.vm1.public_ip}"
    #filename = "output.txt"
   filename = "${path.module}/${var.login_key_name}.pem" # this will actually make sure file will be created in the same folder from where the code is running
    depends_on = [ aws_key_pair.deployer ]
    
}

#creating ec2 vm
resource "aws_instance" "vm1" {
    ami = var.aws_ami_id
    instance_type = var.vm_size
    key_name = var.login_key_name
    
    # using security group we created
    vpc_security_group_ids = [aws_security_group.allow_tls.id]
    
    #giving vm a name
    tags = {
     Name = var.vm_name
    }
    depends_on = [ aws_key_pair.deployer ]
    
    # lets use provisioner to install httpd software
    provisioner "remote-exec" {
      inline = [
        "sudo dnf install httpd -y",
        "sudo systemctl enable --now httpd"
      ]
    }
    
    # define connection to login into vm --ssh
    connection {
      type = "ssh"
      user = "ec2-user"
      host = self.public_ip
      timeout = "3m"
      private_key = file("${path.module}/${var.login_key_name}.pem")
    }
}

# to write output of public_ip value to a file
#resource "local_file" "output_file" {
  
    #content = aws_instance.vm1.public_ip
 #   content = "value of public_ip is ${aws_instance.vm1.public_ip}"
  #  filename = "output.txt"
    
#}

# calling existing vpc
data "aws_vpc" "existing_vpc" {
    id = var.vpc_existing_id
}

# creating security group
resource "aws_security_group" "allow_tls" {
  
    name = "allow_tls-${var.vm_name}"
    description = "Allow TLS inbound traffic and all outbound traffic"
    vpc_id = data.aws_vpc.existing_vpc.id

    tags = {
        Name = "security-${var.vm_name}"
    }
}
# done with security group creation

# ingress rule for the security group created above for port 80
resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0" # allow from everywhere
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

# ingress rule for the security group created above for port 22
resource "aws_vpc_security_group_ingress_rule" "allow_22port_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0" # allow from everywhere
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}


# egress allow all outgoing connections for ipv4
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}


# egress allow all outgoing connections for ipv6
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv6" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}
