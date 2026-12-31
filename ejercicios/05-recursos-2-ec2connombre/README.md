# 🏷️ Despliegue de una instancia EC2 con etiqueta `Name`

## 1️⃣ Título del proyecto
**Terraform: EC2 con etiqueta `Name`**

## 2️⃣ Descripción del proyecto
Este proyecto continúa el ejercicio `05-recursos-1-ec2sinnombre`. Es el **mismo despliegue** con una única diferencia: la instancia lleva una etiqueta `Name`, así que aparece identificada en la consola de AWS en lugar de salir en blanco.

> **Qué hace exactamente**: crea una instancia EC2 tipo `t3.micro` con **Ubuntu Server 26.04 LTS** en la región `us-east-1`, etiquetada con `Name = "ec2-con-nombre"`.

El objetivo didáctico es entender **qué es una etiqueta** y en qué se diferencia del **nombre local de Terraform**, que son dos cosas que se confunden constantemente al empezar.

## 3️⃣ Requisitos previos
Los mismos que en `05-recursos-1-ec2sinnombre`:

- **Terraform** y **AWS CLI** instalados.
- El perfil **`awsacademy-terraform`** configurado. Si no lo tienes, revisa `00-entorno/README.md`.
- Sesión del **Learner Lab** activa, con las credenciales recién copiadas.

## 4️⃣ Estructura del proyecto
```
.
├── main.tf        # Código principal de Terraform (proveedor + recurso EC2 etiquetado)
└── README.md      # Este documento
```

## 5️⃣ Explicación del código

Los bloques `terraform` y `provider` son idénticos a los del ejercicio anterior y están explicados allí. Lo nuevo es el bloque `tags`:

```hcl
# Creación de una instancia EC2 en AWS
resource "aws_instance" "servidor" {
  ami           = "ami-0a0081a88111d4715" # Ubuntu Server 26.04 LTS (HVM), SSD Volume Type
  instance_type = "t3.micro"

  tags = {
    Name = "ec2-con-nombre"
  }
}
```

- **`tags`**: un mapa de pares clave-valor que se adjunta al recurso en AWS. No cambia en nada el comportamiento de la máquina: es **metadato**, y sirve para localizar recursos, repartir costes y aplicar políticas.
- **`Name`**: una etiqueta como cualquier otra, salvo que la consola de AWS la trata de forma especial y la muestra en la columna **Name** de los listados. Por eso la instancia del ejercicio anterior aparecía en blanco: no es que no tuviera nombre, es que no tenía esta etiqueta.

> ⚠️ **No confundas dos cosas distintas.** En `resource "aws_instance" "servidor"`, la palabra `servidor` es el **nombre local de Terraform**: solo existe en tu código y en tu fichero de estado, y AWS no lo conoce. Lo que viaja a AWS es la etiqueta `Name`. Son independientes: puedes cambiar una sin tocar la otra.

## 6️⃣ Cómo ejecutar el proyecto (paso a paso)

1. **Inicializa Terraform** (descarga el proveedor de AWS):
   ```bash
   terraform init
   ```

2. **Valida la sintaxis**:
   ```bash
   terraform validate
   ```

3. **Previsualiza el plan de cambios**:
   ```bash
   terraform plan
   ```
   Revisa que va a crear **1 recurso**: `aws_instance.servidor`.

4. **Aplica el plan**:
   ```bash
   terraform apply
   ```
   Escribe `yes` cuando Terraform te lo pida.

5. **Comprueba el resultado**: antes de destruir nada, haz las comprobaciones del apartado 7️⃣.

6. **Destruye los recursos**:
   ```bash
   terraform destroy
   ```
   Confirma con `yes`.

> ⚠️ **Costes**: la instancia consume crédito del Learner Lab mientras está encendida. Destrúyela al terminar.

## 7️⃣ Comprobaciones del ejercicio

Haz estas comprobaciones **con la instancia todavía creada**, antes del `terraform destroy`.

1. **La instancia aparece con nombre.** Consola de AWS → EC2 → Instancias, región **N. Virginia (`us-east-1`)**. La columna **Name** muestra ahora `ec2-con-nombre`. Compáralo con lo que viste en `05-recursos-1`, donde esa columna estaba vacía: esa es toda la diferencia entre los dos ejercicios.

2. **El nombre local sigue sin aparecer en AWS.** Ejecuta:
   ```bash
   terraform state list
   ```
   Sigue respondiendo `aws_instance.servidor`, igual que en el ejercicio anterior. Busca `servidor` en la consola: no está en ninguna parte. Lo único que ha cambiado en AWS es la etiqueta.

3. **Las etiquetas se modifican sin recrear la máquina.** Cambia el valor de `Name` en el `main.tf`, por ejemplo a `"ec2-renombrada"`, y lanza:
   ```bash
   terraform plan
   ```
   Fíjate en el símbolo del principio de la línea: sale `~` y el resumen dice **`1 to change`**. Terraform va a **modificar la instancia en su sitio**, sin destruirla.

4. **Hay cambios que sí obligan a recrearla.** Deshaz lo anterior y prueba ahora a cambiar el valor de `ami`. Lanza `terraform plan` otra vez: ahora sale `-/+` y el resumen dice **`1 to add, 1 to destroy`**. La AMI no se puede cambiar en caliente, así que Terraform destruye la instancia y crea otra. **No apliques este plan**: deshaz el cambio y vuelve al valor original.

   La diferencia entre `~` y `-/+` es una de las cosas más importantes que hay que mirar antes de dar a `apply` en un entorno real.

5. **El despliegue es idempotente.** Con el código en su estado original, vuelve a lanzar:
   ```bash
   terraform plan
   ```
   Tiene que responder **`No changes`**.

6. **No queda nada encendido.** Después del `terraform destroy`, comprueba en la consola que la instancia figura como `terminated`.

## 8️⃣ Posibles mejoras / ampliaciones

1. **Más etiquetas organizativas**
   - Añade `Owner`, `Environment`, `Course` o `Lesson` al mismo bloque `tags`.
   - Son la base del control de costes y del inventario en cualquier cuenta real.

2. **`default_tags` en el proveedor**
   - Se pueden declarar etiquetas una sola vez en el bloque `provider` y que se apliquen automáticamente a todos los recursos.
   - Evita repetir el mismo bloque `tags` en cada recurso cuando la infraestructura crece.

3. **Variables**
   - Parametriza el valor de `Name` para que cada persona ponga el suyo sin tocar el código.
   - Es justo lo que se ve en los proyectos `06-VARIABLES-*`.

---

## 🧪 Actividades sugeridas para clase
- Cambia el valor de `Name` y observa el `~` del `plan` antes de aplicar.
- Cambia la `ami` y observa el `-/+`. No lo apliques.
- Añade una segunda etiqueta y comprueba en la consola, en la pestaña **Tags** de la instancia, que aparecen las dos.

## ❓ Resolución de problemas (FAQ)
- **`InvalidAMIID.NotFound`**: el ID de AMI no existe en esta región o ha quedado obsoleto. Para obtener el actual de Ubuntu 26.04 LTS en `us-east-1`:
  ```bash
  aws ssm get-parameter --profile awsacademy-terraform --region us-east-1 \
    --name /aws/service/canonical/ubuntu/server/26.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
    --query Parameter.Value --output text
  ```
- **Autenticación fallida**: en el Learner Lab las credenciales caducan al cerrar la sesión. Vuelve a copiarlas y comprueba con `aws sts get-caller-identity --profile awsacademy-terraform`.
- **La etiqueta no se ve en la consola**: refresca el listado, y comprueba que estás mirando la región `us-east-1`.

## 🔒 Buenas prácticas mínimas
- Nunca subas **claves privadas** ni ficheros con secretos al repositorio.
- Etiqueta todos los recursos: sin etiquetas, una cuenta con cien máquinas es inmanejable.
- Lee siempre el `plan` antes de aplicar, y fíjate en si propone modificar o recrear.

---

### Créditos
Material docente del módulo de Computación en la Nube (2º ASIR), elaborado con apoyo de IA generativa y revisado por el profesorado.
