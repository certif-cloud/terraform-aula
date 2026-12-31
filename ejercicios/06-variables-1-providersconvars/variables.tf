variable "perfil_aws" {
  description = "Perfil de AWS CLI configurado en tu equipo"
  type        = string
  default     = "awsacademy-terraform"
}

variable "region" {
  description = "Región de AWS donde se despliega"
  type        = string
  default     = "us-east-1"
}
