# =============================================================================
#  05-RECURSOS-4 · Una red pública completa con una máquina dentro
# =============================================================================
#  Esto es lo mismo que montaríais a mano en la consola de AWS, pero escrito.
#  La diferencia esta en que la consola hace cosas por vosotros sin avisar
#  (la tabla de rutas, la asociación, la regla de salida del grupo de
#  seguridad) y aquí hay que declararlas todas. Por eso el código parece más
#  largo que el trabajo manual: no hace mas, lo dice todo.
#
#  Orden de lectura: red → rutas → seguridad → máquina.
#  Terraform no lee el fichero de arriba abajo: el orden real lo deciden las
#  referencias entre recursos.
# =============================================================================


# -----------------------------------------------------------------------------
#  1. LA RED
# -----------------------------------------------------------------------------

# Consola: VPC → Crear VPC.
# Las dos opciones de DNS vienen marcadas por defecto en la consola; aquí hay
# que pedirlas. Sin ellas la instancia no tendría nombre DNS público.
resource "aws_vpc" "principal" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "vpc-principal-tunombre"
  }
}

# Consola: VPC → Pasarelas de internet → Crear, y luego «Conectar a una VPC».
# Aquí los dos pasos son uno solo: el argumento vpc_id ya hace la conexión.
# Sin pasarela, la red es privada: no hay forma de entrar ni de salir.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name = "igw-tunombre"
  }
}

# Consola: VPC → Subredes → Crear subred.
# map_public_ip_on_launch es la casilla «Habilitar asignación automática de IP
# pública», que en la consola está DESMARCADA por defecto. Es lo que convierte
# a esta subred en pública de cara a las máquinas que se lancen dentro.
resource "aws_subnet" "publica" {
  vpc_id                  = aws_vpc.principal.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "subred-publica-tunombre"
  }
}


# -----------------------------------------------------------------------------
#  2. LAS RUTAS
# -----------------------------------------------------------------------------
#  Este es el bloque que más sorprende: en la consola casi no existe, porque
#  AWS crea una tabla de rutas principal con cada VPC y asocia a ella todas las
#  subredes sin preguntar. Terraform no da nada por supuesto.

# Consola: VPC → Tablas de rutas → Crear tabla de rutas.
# Nace vacía salvo la ruta local de la propia VPC, que AWS pone siempre y que
# no se declara porque no se puede tocar.
resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.principal.id

  tags = {
    Name = "rt-publica-tunombre"
  }
}

# Consola: dentro de la tabla, pestaña Rutas → Editar rutas → Agregar ruta.
# «Todo lo que no sea de mi propia red (0.0.0.0/0), mándalo a la pasarela».
# Esta línea es la que de verdad da salida a internet.
resource "aws_route" "internet" {
  route_table_id         = aws_route_table.publica.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Consola: pestaña Asociaciones de subred → Editar asociaciones.
# Una tabla de rutas que no está asociada a ninguna subred no hace nada.
# Es el fallo más habitual: la ruta existe, pero no se aplica a nadie.
resource "aws_route_table_association" "publica" {
  subnet_id      = aws_subnet.publica.id
  route_table_id = aws_route_table.publica.id
}


# -----------------------------------------------------------------------------
#  3. LA SEGURIDAD
# -----------------------------------------------------------------------------

# Consola: EC2 → Grupos de seguridad → Crear grupo de seguridad.
# Ojo: el grupo se declara VACÍO. Las reglas van aparte, una por recurso.
#
# Y un detalle que no se ve: en la consola, un grupo nuevo trae ya una regla de
# salida que permite todo. Terraform la quita si no la declaras. Por eso más
# abajo hay una regla de salida explícita: sin ella la máquina no podría ni
# actualizar paquetes.
resource "aws_security_group" "web" {
  name        = "web-ssh"
  description = "Permite SSH (22), HTTP (80) y HTTPS (443) desde cualquier origen. Solo para el laboratorio."
  vpc_id      = aws_vpc.principal.id

  tags = {
    Name = "web-ssh-tunombre"
  }
}

# Una regla de entrada por recurso. Cada una admite UN solo origen: si quieres
# dos redes distintas, son dos recursos.
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web.id
  description       = "SSH"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.web.id
  description       = "HTTPS"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# La regla de salida. Con ip_protocol = "-1" (todos los protocolos) NO se ponen
# from_port ni to_port: Terraform da error si los pones.
resource "aws_vpc_security_group_egress_rule" "todo" {
  security_group_id = aws_security_group.web.id
  description       = "Todo el trafico de salida"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}


# -----------------------------------------------------------------------------
#  4. LA MÁQUINA
# -----------------------------------------------------------------------------

# Consola: EC2 → Lanzar instancia.
# Fijaos en que aquí no hay nada de red «a mano»: subnet_id y
# vpc_security_group_ids son referencias a lo de arriba. Esas dos líneas son
# las que obligan a Terraform a crear toda la red ANTES que la máquina.
resource "aws_instance" "servidor" {
  ami                         = "ami-0a0081a88111d4715" # Ubuntu Server 26.04 LTS (HVM), SSD Volume Type
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.publica.id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  tags = {
    Name = "ec2-publica-tunombre"
  }
}
