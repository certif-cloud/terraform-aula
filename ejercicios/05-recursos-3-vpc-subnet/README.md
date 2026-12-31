# 🔗 Una VPC y una subred: la primera referencia entre recursos

## 1️⃣ Título del proyecto
**Terraform: VPC con una subred**

## 2️⃣ Descripción del proyecto
Este proyecto crea una **VPC** y, dentro de ella, una **subred**. No hay ninguna máquina: solo red.

Hasta ahora cada proyecto declaraba **un único recurso aislado**. Aquí hay dos, y el segundo necesita saber dónde va. Ese es el salto de verdad de esta sección:

> **Qué se aprende**: que un recurso puede **referirse a otro**, que esa referencia crea una **dependencia**, y que es la dependencia —y no el orden en que escribes el código— la que decide qué se crea primero.

## 3️⃣ Requisitos previos
Los mismos que en los ejercicios anteriores:

- **Terraform** y **AWS CLI** instalados.
- El perfil **`awsacademy-terraform`** configurado. Si no lo tienes, revisa `00-entorno/README.md`.
- Sesión del **Learner Lab** activa, con las credenciales recién copiadas.

## 4️⃣ Estructura del proyecto
```
.
├── providers.tf   # Bloques terraform y provider
├── main.tf        # Los recursos: la VPC y la subred
└── README.md      # Este documento
```

A diferencia de los ejercicios 1 y 2, aquí la configuración está repartida en **dos ficheros**. No cambia nada: **Terraform lee todos los `.tf` de la carpeta como si fueran uno solo**. Separar el proveedor en `providers.tf` es la costumbre habitual en cuanto el proyecto crece.

## 5️⃣ Explicación del código

### La VPC

```hcl
resource "aws_vpc" "principal" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "vpc-clase"
  }
}
```

- **`cidr_block`**: el rango de direcciones privadas de la red. `10.0.0.0/16` da algo más de 65.000 direcciones, de la `10.0.0.0` a la `10.0.255.255`.
- **`principal`** es el nombre de Terraform: describe el papel del recurso, no su tipo. No se llama `vpc_principal` porque el tipo `aws_vpc` ya va delante.

### La subred, y la referencia

```hcl
resource "aws_subnet" "publica" {
  vpc_id            = aws_vpc.principal.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "subred-publica"
  }
}
```

- **`cidr_block`**: un trozo del rango de la VPC. `10.0.1.0/24` son 256 direcciones, y cae dentro de `10.0.0.0/16`. **Tiene que estar contenido en el rango de la VPC**, o AWS rechaza la subred.
- **`availability_zone`**: el centro de datos concreto, dentro de la región, donde vive la subred.
- **`vpc_id = aws_vpc.principal.id`** es la línea importante de todo el proyecto.

> 🔑 **Cómo se lee `aws_vpc.principal.id`.** Son tres partes: el **tipo** (`aws_vpc`), el **nombre local** que tú elegiste (`principal`) y el **atributo** que quieres leer (`id`). No es una función ni una llamada a un método: es una **referencia** al valor de otro recurso.

### Por qué esto importa

Ese identificador **no existe hasta que AWS crea la VPC**. Tú no puedes escribirlo en el código porque todavía no lo sabe nadie.

Al encontrar la referencia, Terraform deduce dos cosas:

1. Que la subred **depende** de la VPC.
2. Que, por tanto, tiene que **crear la VPC primero** y la subred después, usando el ID que AWS acaba de devolver.

Y al destruir, lo hace al revés: primero la subred, luego la VPC. Tú no escribes ese orden en ninguna parte. Sale de las referencias.

## 6️⃣ Cómo ejecutar el proyecto (paso a paso)

1. **Inicializa Terraform**:
   ```bash
   terraform init
   ```

2. **Valida la sintaxis**:
   ```bash
   terraform validate
   ```

3. **Previsualiza el plan**:
   ```bash
   terraform plan
   ```
   Va a crear **2 recursos**. Antes de seguir, lee el apartado 7️⃣: en este plan hay algo que merece la pena mirar.

4. **Aplica**:
   ```bash
   terraform apply
   ```

5. **Comprueba el resultado**: apartado 7️⃣, antes de destruir.

6. **Destruye**:
   ```bash
   terraform destroy
   ```

> 💡 **Coste**: este proyecto no cuesta nada. Las VPC y las subredes son gratuitas. Aun así, destruye al terminar: el Learner Lab tiene un límite de recursos y conviene dejar la cuenta limpia.

## 7️⃣ Comprobaciones del ejercicio

1. **El ID que todavía no existe.** En la salida de `terraform plan`, busca la subred y fíjate en su línea `vpc_id`. Pone:
   ```
   vpc_id = (known after apply)
   ```
   Terraform te está diciendo que ese valor no lo sabe aún y que lo rellenará cuando AWS le devuelva el ID de la VPC. Es la prueba visible de la dependencia.

2. **El orden de creación.** En la salida de `terraform apply`, mira el orden de las líneas `Creation complete`. La VPC termina **antes** que la subred, aunque en el código podrías haberlas escrito al revés.

3. **Los dos recursos están en el estado.**
   ```bash
   terraform state list
   ```
   Tiene que devolver `aws_vpc.principal` y `aws_subnet.publica`.

4. **La subred está dentro de la VPC.** Consola de AWS → VPC → **Subredes**, región `us-east-1`. Busca `subred-publica` y comprueba que la columna **VPC** apunta a `vpc-clase`, y que la zona de disponibilidad es `us-east-1a`.

5. **Idempotencia.** Vuelve a lanzar `terraform plan`: tiene que responder **`No changes`**.

6. **El orden de borrado.** En la salida de `terraform destroy`, comprueba que la subred se destruye **antes** que la VPC. Es el orden inverso al de creación, y por el mismo motivo.

## 8️⃣ Posibles mejoras / ampliaciones

1. **Variables**
   - Parametriza los dos `cidr_block` y la zona de disponibilidad.
   - Es lo que se hace en los proyectos `06-VARIABLES-*`.

2. **No fijar la zona de disponibilidad a mano**
   - `us-east-1a` está escrita a pelo, y las zonas no son iguales en todas las cuentas.
   - Con el data source `aws_availability_zones` se pueden consultar las disponibles. Se ve en la sesión 4.

3. **Completar la red**
   - A esta red le falta salida a internet: un *internet gateway*, una tabla de rutas y su asociación.
   - Eso es exactamente lo que hace `05-recursos-4`.

---

## 🧪 Actividades sugeridas para clase
- Cambia el `cidr_block` de la VPC a `192.168.0.0/16` y lanza `terraform plan` **sin tocar la subred**. Falla. Averigua por qué y arréglalo.
- Con ese mismo cambio ya corregido, fíjate en que el `plan` propone `-/+` para **los dos** recursos: al recrear la VPC, la subred que depende de ella también se recrea. Las dependencias también se propagan al destruir.
- Añade una segunda subred, `privada`, con el rango `10.0.2.0/24`. ¿Cuántos recursos crea ahora el `plan`?

## ❓ Resolución de problemas (FAQ)
- **`InvalidSubnet.Range: The CIDR ... is invalid`**: el rango de la subred no está contenido en el de la VPC. Si la VPC es `192.168.0.0/16`, la subred no puede ser `10.0.1.0/24`.
- **`InvalidParameterValue` en la zona de disponibilidad**: la zona indicada no existe en tu región. Comprueba que estás en `us-east-1` y que la zona es `us-east-1a`, `us-east-1b`, etc.
- **Autenticación fallida**: en el Learner Lab las credenciales caducan al cerrar la sesión. Vuelve a copiarlas y comprueba con `aws sts get-caller-identity --profile awsacademy-terraform`.
- **No veo nada en la consola**: comprueba que estás en la región **N. Virginia (`us-east-1`)**.

## 🔒 Buenas prácticas mínimas
- Deja que las **referencias** marquen el orden. No intentes forzarlo escribiendo los recursos en un orden concreto: Terraform no lee el fichero de arriba abajo.
- Planifica el direccionamiento antes de escribir: cambiar el rango de una VPC implica recrearla, y con ella todo lo que cuelga.
- Etiqueta todos los recursos.

---

### Créditos
Material docente del módulo de Computación en la Nube (2º ASIR), elaborado con apoyo de IA generativa y revisado por el profesorado.
