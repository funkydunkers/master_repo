
#START of optional but good to have to know which version we are using
terraform {
  backend "s3" {
    bucket = "ashutoshh-tf-test-bucket"
    key = "prem-remote/terraform.tfstate"
    encrypt = true
    region = "ap-south-1"
    use_lockfile = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}
#END of optional

#added by us to make   region = "us-east-2"

provider "aws" {
  # Configuration options
  region = var.aws_region_name
}