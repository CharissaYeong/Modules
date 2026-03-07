module "web_app" {
 source = "./modules/web_app"


 name_prefix = "charissa" 


 instance_type  = "t2.micro"
 instance_count = 2


 vpc_id        = "vpc-xxxxx"
 public_subnet = true
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "var.name_prefix-vpc"
  }
}