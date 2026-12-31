# 🧩 La misma red, sin un solo valor escrito a pelo

> **Este proyecto es una solución.** Resuelve el enunciado 2 de la diapositiva de ejercicios del capítulo de variables. Si todavía no lo has intentado por tu cuenta sobre `05-recursos-3`, hazlo antes de leer esto.

## 1️⃣ Título del proyecto
**Terraform: una VPC y una subred parametrizadas**

## 2️⃣ Descripción del proyecto
Es el mismo despliegue que `05-recursos-3`: una VPC y una subred dentro. La infraestructura no cambia **en nada**. Lo que cambia es que ya no hay ningún valor escrito dentro de los recursos.

Compara los dos `main.tf` uno al lado del otro. En el del `05` pone `"10.0.0.0/16"`; aquí pone `var.cidr_vpc`. Y ya está. Esa es toda la diferencia.

> **Qué se aprende**: que parametrizar no es rehacer el código, es sacarle los valores. El recurso describe *qué* se construye; las variables dicen *con qué datos*. Y que un mismo `main.tf` sirve para desplegar redes distintas sin tocar una línea.

## 3️⃣ Requisitos previos
- **Terraform** y **AWS CLI** instalados.
- El perfil **`awsacademy-terraform`** configurado. Si no lo tienes, revisa `00-entorno/README.md`.
- Sesión del **Learner Lab** activa, con las credenciales recién copiadas.
- Haber hecho `05-recursos-3` y `06-variables-1`.

## 4️⃣ Estructura del proyecto
```
.
├── providers.tf   # Los bloques terraform y provider, ya parametrizados
├── variables.tf   # DECLARA las seis variables
├── main.tf        # USA las variables: la VPC y la subred
└── README.md      # Este documento
```

Es la separación de la diapositiva 27, ahora con los tres ficheros a la vez: `variables.tf` dice qué parámetros acepta el proyecto, `main.tf` dice qué se construye.

## 5️⃣ Explicación del código

### Las seis variables

| Variable | Para qué | ¿Tiene `default`? |
|---|---|---|
| `perfil_aws` | El perfil de AWS CLI | Sí |
| `region` | La región | Sí |
| `nombre_alumno` | Tu nombre, para etiquetar | **No** |
| `cidr_vpc` | El rango de la VPC | Sí |
| `cidr_subred` | El rango de la subred | Sí |
| `zona_disponibilidad` | La zona donde va la subred | Sí |

`nombre_alumno` no tiene `default` **a propósito**: es el único dato que no puede traer un valor razonable de fábrica, porque depende de quién ejecuta. Al lanzar `plan` verás qué hace Terraform cuando una variable no tiene valor.

### El recurso, ya sin valores dentro

```hcl
resource "aws_vpc" "principal" {
  cidr_block = var.cidr_vpc

  tags = {
    Name = "vpc-principal-${var.nombre_alumno}"
  }
}
```

Dos formas distintas de meter una variable, y conviene no confundirlas:

- **`cidr_block = var.cidr_vpc`** — el valor *es* la variable. Sin comillas.
- **`Name = "vpc-principal-${var.nombre_alumno}"`** — la variable va *dentro de un texto*. Eso se llama **interpolación**, y necesita las comillas y el `${...}`.

Si `nombre_alumno` vale `ana`, la etiqueta acaba siendo `vpc-principal-ana`.

### No todo lo que viene de fuera es una variable

En el mismo fichero conviven estas dos líneas:

```hcl
  cidr_block = var.cidr_subred          # viene de una variable
  vpc_id     = aws_vpc.principal.id     # viene de otro recurso
```

Las dos traen un valor de otro sitio, pero no son lo mismo:

- **`var.algo`** es un dato que tú das desde fuera del código, y lo conoces de antemano.
- **`aws_vpc.principal.id`** es un dato que genera **AWS**, y no existe hasta que el recurso está creado.

Por eso en el `plan` la primera aparece ya con su valor y la segunda pone `(known after apply)`.

## 6️⃣ Cómo ejecutar el proyecto (paso a paso)

1. ```bash
   terraform init
   ```
2. ```bash
   terraform validate
   ```
3. ```bash
   terraform plan
   ```
   Te va a **pedir tu nombre por pantalla** antes de continuar. Es lo esperado: mira el apartado 7️⃣.
4. ```bash
   terraform apply
   ```
5. **Comprueba el resultado**: apartado 7️⃣, antes de destruir.
6. ```bash
   terraform destroy
   ```

> 💡 **Coste**: cero. Las VPC y las subredes son gratuitas. Aun así, destruye al terminar.

## 7️⃣ Comprobaciones del ejercicio

1. **Terraform pregunta lo que no sabe.** Al lanzar `plan`, antes de nada sale:
   ```
   var.nombre_alumno
     Tu nombre, para etiquetar los recursos

     Enter a value:
   ```
   Fíjate en que te muestra la `description` de la variable. Por eso se pone siempre: es lo que lee quien ejecuta tu código. **Terraform no da error** cuando falta un valor: lo pide.

   Para no teclearlo cada vez: `terraform plan -var="nombre_alumno=ana"`.

2. **Mira los valores sin desplegar.**
   ```bash
   terraform console -var="nombre_alumno=ana"
   ```
   Y dentro, prueba también la interpolación entera:
   ```
   > var.cidr_vpc
   "10.0.0.0/16"
   > "vpc-principal-${var.nombre_alumno}"
   "vpc-principal-ana"
   ```

3. **Las dos clases de referencia, en el `plan`.** Busca la subred: `cidr_block` ya tiene su valor escrito, porque sale de una variable; `vpc_id` pone `(known after apply)`, porque lo da AWS. Son las dos líneas del apartado 5.

4. **Las etiquetas llevan tu nombre.** Después del `apply`, en la consola de AWS → VPC, la columna **Name** tiene que poner `vpc-principal-<tunombre>` y `subred-publica-<tunombre>`.

5. **El código no cambia, la infraestructura sí.** Lanza:
   ```bash
   terraform plan -var="nombre_alumno=ana" -var="cidr_vpc=192.168.0.0/16"
   ```
   Propone recrear la VPC con otro rango **sin que hayas tocado un solo fichero `.tf`**. Eso es todo lo que las variables hacen, y es la frase de la diapositiva 25: el recurso no cambia nunca.

   (Ese plan fallaría al aplicarse, porque la subred `10.0.1.0/24` ya no cabría en `192.168.0.0/16`. No lo apliques.)

6. **Idempotencia.** Vuelve a lanzar `plan` con los valores originales: **`No changes`**.

## 8️⃣ Posibles mejoras / ampliaciones

1. **Quitar todos los `default`** y poner los valores en un `terraform.tfvars`. Es el proyecto siguiente.
2. **Calcular la subred** en vez de darla a mano, con la función `cidrsubnet()`. Pruébala primero en `terraform console`.
3. **Una lista de zonas** en lugar de una sola, con `type = list(string)`. Es el paso previo a las cuatro subredes con `for_each`.

---

## 🧪 Actividades sugeridas para clase
- Despliega con tu nombre y comprueba las etiquetas. Luego haz `destroy` y vuelve a desplegar con otro nombre. Es el mismo código.
- Quita el `default` de `region` y mira cuántas cosas te pregunta ahora Terraform.
- Añade una segunda subred, `privada`, reutilizando `zona_disponibilidad` y con una variable nueva para su rango.

## ❓ Resolución de problemas (FAQ)
- **Terraform me pide un valor por pantalla**: es `nombre_alumno`, que no tiene `default`. No es un error. Pásalo con `-var="nombre_alumno=..."` si te cansa teclearlo.
- **`Reference to undeclared input variable`**: te has equivocado al escribir un `var.algo`. El mensaje te sugiere el nombre correcto.
- **`InvalidSubnet.Range`**: el rango de la subred no cabe dentro del de la VPC. Si cambias uno, revisa el otro.
- **La etiqueta sale literalmente como `vpc-principal-${var.nombre_alumno}`**: te han faltado las comillas o el `$`. La interpolación necesita las dos cosas.

## 🔒 Buenas prácticas mínimas
- Ponle `description` a todas las variables: es el texto que Terraform enseña cuando pide el valor.
- Un `default` para lo que tenga un valor razonable por defecto; sin `default` para lo que dependa de quién ejecuta.
- Que el `main.tf` no tenga valores dentro no es cosmética: es lo que permite usar el mismo código en clase, en casa y en producción.

---

### Créditos
Material docente del módulo de Computación en la Nube (2º ASIR), elaborado con apoyo de IA generativa y revisado por el profesorado.
