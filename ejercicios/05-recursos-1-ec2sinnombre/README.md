
# 🚀 Despliegue de una instancia EC2 en AWS con Terraform

## 1️⃣ Título del proyecto
**Terraform: EC2 mínima en AWS**

## 2️⃣ Descripción del proyecto
Este repositorio contiene un ejemplo **mínimo y didáctico** de Terraform para desplegar una instancia **Amazon EC2** en **AWS**. Está pensado para introducir a alumnado del módulo de Computación en la Nube a la **Infraestructura como Código (IaC)** con un caso simple, entendible y reproducible en el aula.

> **Qué hace exactamente**: crea una instancia EC2 tipo `t3.micro` con **Ubuntu Server 26.04 LTS** en la región `us-east-1`, usando un ID de AMI escrito a mano.

## 3️⃣ Requisitos previos
- **Cuenta de AWS** con permisos para crear recursos EC2 (instancias, claves, etc.).
- **Credenciales configuradas** en tu equipo (por ejemplo, con `aws configure` o con un perfil de AWS CLI).
- **Terraform** instalado (v1.4+ recomendado). Comprueba con:
  ```bash
  terraform -version
  ```
- **AWS CLI** instalado (opcional pero recomendado):
  ```bash
  aws --version
  ```

> 💡 Este ejemplo usa el perfil `awsacademy-terraform`, que es el que utiliza **todo el curso**. Si no lo tienes configurado, revisa `00-entorno/README.md`.

## 4️⃣ Estructura del proyecto
```
.
├── main.tf        # Código principal de Terraform (proveedor + recurso EC2)
└── README.md      # Este documento
```

## 5️⃣ Explicación del código
A continuación, el contenido del archivo `main.tf` comentado por bloques:

```hcl
# Bloque terraform para definir el proveedor AWS.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```
- **`terraform.required_providers`**: indica que usaremos el proveedor oficial de AWS de HashiCorp.
- **`version = "~> 6.0"`**: permite cualquier versión `6.x` compatible (protege de cambios mayores rompientes).

```hcl
# Configuración del proveedor AWS
provider "aws" {
  profile = "awsacademy-terraform"
  region  = "us-east-1"
}
```
- **`provider "aws"`**: configura cómo Terraform se conecta a AWS.
- **`profile`**: nombre del perfil de credenciales de AWS CLI en tu equipo. En este curso siempre es `awsacademy-terraform`.
- **`region`**: región de AWS donde se crearán los recursos (aquí, **N. Virginia** `us-east-1`).

```hcl
# Creación de una instancia EC2 en AWS
resource "aws_instance" "servidor" {
  ami           = "ami-0a0081a88111d4715" # Ubuntu Server 26.04 LTS (HVM), SSD Volume Type
  instance_type = "t3.micro"
}
```
- **`resource "aws_instance" "servidor"`**: define una instancia EC2. El nombre local es `servidor`.
- **`ami`**: ID de la imagen del sistema operativo a lanzar. **Importante**: los AMI cambian con el tiempo y por región. Este ID está fijado para `us-east-1`.
- **`instance_type`**: tamaño de la instancia. `t3.micro` es uno de los tipos permitidos en el Learner Lab. Ojo: en el Learner Lab no hay capa gratuita, hay un presupuesto en créditos que se consume mientras la instancia está encendida.

## 6️⃣ Cómo ejecutar el proyecto (paso a paso)
> Estos pasos asumen que ya tienes credenciales de AWS configuradas y acceso a la región `us-east-1`.

1. **Clona el repositorio** (o copia el `main.tf` en una carpeta vacía):
   ```bash
   git clone <URL-de-tu-repo>
   cd <carpeta-del-repo>
   ```

2. **(Opcional) Ajusta el perfil y la región** en `main.tf` si trabajas en otra región.

3. **Inicializa Terraform** (descarga el proveedor de AWS):
   ```bash
   terraform init
   ```

4. **Valida la sintaxis** del proyecto:
   ```bash
   terraform validate
   ```

5. **Previsualiza el plan de cambios**:
   ```bash
   terraform plan
   ```
   Revisa que va a crear **1 recurso** `aws_instance.servidor`.

6. **Aplica el plan (despliegue)**:
   ```bash
   terraform apply
   ```
   - Escribe `yes` cuando Terraform te lo pida.
   - Al terminar, Terraform mostrará los **outputs** (si los hubiera) y confirmará que los recursos se han creado.

7. **Comprueba el resultado**: antes de destruir nada, haz las comprobaciones del apartado 7️⃣.

8. **Destruye los recursos** cuando termines (para no generar costes):
   ```bash
   terraform destroy
   ```
   Confirma con `yes` cuando se te solicite.

> ⚠️ **Costes**: aunque este ejemplo es mínimo, crear recursos en AWS puede generar costes. Destruye la infraestructura al finalizar la práctica.

## 7️⃣ Comprobaciones del ejercicio

Haz estas comprobaciones **con la instancia todavía creada**, antes del `terraform destroy`.

1. **La instancia existe.** Consola de AWS → EC2 → Instancias. Asegúrate de estar en la región **N. Virginia (`us-east-1`)**: la consola filtra por región, y si estás en otra no verás nada aunque el `apply` haya ido bien.

2. **La instancia no tiene nombre.** En el listado, la columna **Name** aparece **vacía**. Eso es justo lo que demuestra este ejercicio: hemos creado una instancia sin etiquetarla. En `05-recursos-2` se añade la etiqueta y la diferencia se ve de un vistazo.

3. **`servidor` no aparece por ninguna parte en AWS.** Ejecuta:
   ```bash
   terraform state list
   ```
   Responde `aws_instance.servidor`. Ese nombre es **local de Terraform**: vive en el código y en el estado, y AWS no lo conoce. Lo que rellenaría la columna Name de la consola es la etiqueta `Name`, que aquí no hemos puesto. Es la confusión más habitual al empezar.

4. **Los datos coinciden.** Compara lo que ves en la consola con lo que dice Terraform:
   ```bash
   terraform show
   ```
   El tipo tiene que ser `t3.micro` y la AMI, la misma que escribiste en el `main.tf`.

5. **El despliegue es idempotente.** Vuelve a lanzar:
   ```bash
   terraform plan
   ```
   Tiene que responder **`No changes`**. Si propone cambios, la realidad no coincide con el código y hay que averiguar por qué.

6. **No queda nada encendido.** Después del `terraform destroy`, vuelve a la consola y comprueba que la instancia figura como `terminated`.

## 8️⃣ Posibles mejoras / ampliaciones (muy didáctico)
Estas ideas ayudan a progresar desde el ejemplo mínimo hacia mejores prácticas de IaC. Se proponen en orden creciente de complejidad.

1. **Variables y `terraform.tfvars`**  
   - Parametriza `region`, `profile`, `instance_type` y `ami` con variables (`variables.tf`).  
   - Crea un archivo `terraform.tfvars` para valores por defecto del aula.

2. **Tags (etiquetas) organizativas**  
   - Añade etiquetas como `Name`, `Owner`, `Environment`, `Course`, `Lesson`.  
   - Útiles para gobierno, costes y búsqueda.

---

## 🧪 Actividades sugeridas para clase
- Cambia el `instance_type` y observa el nuevo `plan`.
- Añade una etiqueta `Name = "ec2-minima-<tu_nombre>"` y verifica en la consola. 
- Prueba a destruir y volver a crear la instancia cambiando el AMI.

## ❓ Resolución de problemas (FAQ)
- **`InvalidAMIID.NotFound`**: el AMI no existe en tu región, o el ID ha quedado obsoleto. Para obtener el ID actual de Ubuntu 26.04 LTS en `us-east-1`:
  ```bash
  aws ssm get-parameter --profile awsacademy-terraform --region us-east-1 \
    --name /aws/service/canonical/ubuntu/server/26.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
    --query Parameter.Value --output text
  ```
- **Autenticación fallida**: revisa `aws configure list` o el `profile` usado. En el Learner Lab las credenciales caducan con la sesión; hay que volver a copiarlas.
- **`InsufficientInstanceCapacity`**: el tipo no está disponible temporalmente; prueba otro `instance_type` o zona de disponibilidad.

## 🔒 Buenas prácticas mínimas
- Nunca subas **claves privadas** ni archivos con secretos al repositorio.  
- Usa **variables** y **backends remotos** cuando trabajes en equipo.  
- Etiqueta todos los recursos para facilitar el control de costes.

---

### Créditos
Creado con fines docentes para introducir Terraform y AWS EC2.
