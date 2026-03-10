locals {
 selected_subnet_ids = var.public_subnet ? data.aws_subnets.public.ids : data.aws_subnets.private.ids
}


resource "aws_instance" "web_app" {
 count = var.instance_count

 ami                    = "ami-04c913012f8977029"
 instance_type          = var.instance_type
 subnet_id              = local.selected_subnet_ids[count.index % length(local.selected_subnet_ids)]
 vpc_security_group_ids = [aws_security_group.web_app.id]
 user_data = templatefile("${path.module}/init-script.sh", {
   file_content = "webapp-#${count.index}"
 })

 associate_public_ip_address = true
 tags = {
   Name = "${var.name_prefix}-webapp-${count.index}"
 }

 key_name = aws_key_pair.key_pair.key_name
}

resource "aws_security_group" "web_app" {
 name_prefix = "${var.name_prefix}-webapp"
 description = "Allow traffic to webapp"
 vpc_id      = data.aws_vpc.selected.id

 ingress {
  # Allow HTTP
   from_port        = 80
   to_port          = 80
   protocol         = "tcp"
   cidr_blocks      = ["0.0.0.0/0"]
   ipv6_cidr_blocks = ["::/0"]
 }

   # Allow SSH
  ingress {
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }

 egress {
   from_port        = 0
   to_port          = 0
   protocol         = "-1"
   cidr_blocks      = ["0.0.0.0/0"]
   ipv6_cidr_blocks = ["::/0"]
 }

 lifecycle {
   create_before_destroy = true
 }
}

resource "tls_private_key" "key_pair" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "key_pair" {
  key_name   = "${var.name_prefix}-terraform-key"
  public_key = tls_private_key.key_pair.public_key_openssh
}