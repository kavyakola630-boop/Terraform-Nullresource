data "aws_vpc" "myalreadyvpc" {
default = true
} 
data "aws_security_group" "myalreadysg" {
  filter { 
    name = "group-name" 
    values = [ "default" ]
  }
} 
data "aws_ami" "myalreadyami" {
  most_recent = true 
  owners = [ "099720109477" ] 
  filter {
    name = "name" 
    values = [ "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-20250925" ]
  }
} 
resource "aws_key_pair" "myownkey" {
  public_key = file("~/.ssh/id_rsa.pub") 
  key_name = "mysshkey"
} 
resource "aws_instance" "myownec2" {
  ami = data.aws_ami.myalreadyami.id 
  key_name = aws_key_pair.myownkey.id 
  instance_type = "t3.micro" 
  associate_public_ip_address = true 
  vpc_security_group_ids = [ data.aws_security_group.myalreadysg.id ] 
  tags = {
    Name = "myec2"
  }  
} 
resource "null_resource" "somechanges" {
  triggers = {
    build_id = "1.0"
  } 
    connection { 
    type = "ssh" 
    user = "ubuntu" 
    private_key = file("~/.ssh/id_rsa") 
    host = aws_instance.myownec2.public_ip
  } 
  provisioner "remote-exec" {
    inline = [ "sudo apt update" , 
                    "mkdir kavya" ,
                     "sudo apt install nginx -y" ]
  }
}