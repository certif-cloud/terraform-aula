# Bloque terraform para definir el proveedor AWS.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
# Configuración del proveedor AWS
provider "aws" {
  profile = "awsacademy-terraform"
  region  = "us-east-1"
}

# Creración de una instancia EC2 en AWS
resource "aws_instance" "ejemplo" {
  ami           = "ami-0a0081a88111d4715" # Ubuntu Server 26.04 LTS (HVM), SSD Volume Type
  instance_type = "t3.micro"

  tags = {
    Name = "terraform-ejemplo"
  }
}
