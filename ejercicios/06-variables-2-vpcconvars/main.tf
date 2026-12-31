resource "aws_vpc" "principal" {
  cidr_block = var.cidr_vpc

  tags = {
    Name = "vpc-principal-${var.nombre_alumno}"
  }
}

resource "aws_subnet" "publica" {
  vpc_id            = aws_vpc.principal.id
  cidr_block        = var.cidr_subred
  availability_zone = var.zona_disponibilidad

  tags = {
    Name = "subred-publica-${var.nombre_alumno}"
  }
}
