# terraform/terraform.tfvars

aws_region           = "us-east-1"
project              = "devops-assignment"
environment          = "production"
vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b"]
node_instance_type   = "t3.medium"
node_desired_capacity = 2
node_min_size        = 1
node_max_size        = 3
bucket_name          = "" # Will use auto-generated name with project/environment prefix and random suffix
