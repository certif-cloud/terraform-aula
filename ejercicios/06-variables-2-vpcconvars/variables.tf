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

variable "nombre_alumno" {
  description = "Tu nombre, para etiquetar los recursos"
  type        = string
}

variable "cidr_vpc" {
  description = "Rango de direcciones de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "cidr_subred" {
  description = "Rango de direcciones de la subred pública"
  type        = string
  default     = "10.0.1.0/24"
}

variable "zona_disponibilidad" {
  description = "Zona de disponibilidad donde se crea la subred"
  type        = string
  default     = "us-east-1a"
}
