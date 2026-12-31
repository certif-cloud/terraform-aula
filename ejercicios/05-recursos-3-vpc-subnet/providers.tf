terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
/*
Bloque provider (configuración de AWS).
Aquí defines:
-- Perfil AWS CLI.
-- Región.
RECUERDA:
El perfil debe estar configurado previamente en tu AWS CLI (archivo ~/.aws/credentials).
*/

provider "aws" {
  profile = "awsacademy-terraform"
  region  = "us-east-1"
}

