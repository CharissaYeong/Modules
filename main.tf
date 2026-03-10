module "web_app" {
 source = "./modules/web_app"

 name_prefix = "charissa" 

 instance_type  = "t2.micro"
 instance_count = 2

 vpc_id        = "vpc-088855a276eab8d94"
 public_subnet = true
}