# 🎛️ Parametrizar el proveedor: el primer uso de variables

## 1️⃣ Título del proyecto
**Terraform: variables en el bloque `provider`**

## 2️⃣ Descripción del proyecto
Este proyecto no crea nada en AWS. Su único contenido es un **proveedor configurado con variables** en lugar de con valores escritos a pelo.

Es deliberado: sirve para ver el mecanismo de las variables aislado, sin que la atención se vaya al recurso que se está creando.

> **Qué se aprende**: que una variable se **declara** en un sitio y se **usa** en otro con `var.` delante, y que un proyecto de Terraform puede ser perfectamente válido sin un solo recurso, porque la configuración del proveedor también es configuración.

## 3️⃣ Requisitos previos
- **Terraform** y **AWS CLI** instalados.
- El perfil **`awsacademy-terraform`** configurado. Si no lo tienes, revisa `00-entorno/README.md`.

No hace falta tener el Learner Lab levantado: como no se despliega nada, las comprobaciones de este proyecto funcionan sin credenciales activas.

## 4️⃣ Estructura del proyecto
```
.
├── providers.tf   # Los bloques terraform y provider: USA las variables
├── variables.tf   # DECLARA las variables
└── README.md      # Este documento
```

**No hay `main.tf`, y es a propósito.** Es donde irían los recursos, y aquí no hay ninguno. Es la separación que explica la diapositiva 27: `variables.tf` dice *qué parámetros acepta* el proyecto, `main.tf` diría *qué se construye*.

## 5️⃣ Explicación del código

### `variables.tf` · declarar

```hcl
variable "perfil_aws" {
  description = "Perfil de AWS CLI configurado en tu equipo"
  type        = string
  default     = "awsacademy-terraform"
}
```

Las cuatro partes:

- **`variable`** — la palabra clave.
- **`"perfil_aws"`** — el nombre que le das. Es el que usarás después con `var.`
- **`description`** — para qué sirve. No es obligatorio, pero se pone siempre: es lo que lee quien hereda tu código.
- **`type`** — el tipo de dato. Aquí `string`.
- **`default`** — el valor si no se indica otro. **No** es obligatorio; si lo quitas, Terraform te pedirá el valor por pantalla al ejecutar.

> 📌 **Dónde va cada variable.** Un `variable` es un bloque de primer nivel, igual que `resource` o `provider`: **nunca se escribe dentro de otro bloque**. Para añadir una nueva, se pega al final del `variables.tf` y ya está.
>
> Dos cosas que no importan: el **fichero** (Terraform lee todos los `.tf` de la carpeta como si fueran uno solo, así que funcionaría igual en `providers.tf`, aunque la convención es `variables.tf`) y el **orden** (no hace falta declarar una variable antes de usarla; Terraform resuelve las referencias cuando ya lo ha leído todo).

### `providers.tf` · usar

```hcl
provider "aws" {
  profile = var.perfil_aws
  region  = var.region
}
```

Donde antes había `"awsacademy-terraform"` y `"us-east-1"` entre comillas, ahora hay dos referencias. **Si ves `var.` delante, es una variable.**

El bloque `provider` no ha cambiado de forma: sigue aceptando un perfil y una región. Lo que ha cambiado es de dónde salen esos dos valores.

## 6️⃣ Cómo ejecutar el proyecto (paso a paso)

1. **Inicializa**:
   ```bash
   terraform init
   ```

2. **Valida**:
   ```bash
   terraform validate
   ```
   Tiene que responder `Success`.

3. **Comprueba los valores**: apartado 7️⃣.

No hay `apply` ni `destroy` en este proyecto: no hay nada que crear ni que destruir.

## 7️⃣ Comprobaciones del ejercicio

Aquí no vamos a la consola de AWS, porque no hay nada que mirar allí. Se comprueba desde Terraform.

1. **Mira los valores con `terraform console`.** Es una consola interactiva donde puedes evaluar expresiones sin desplegar nada:
   ```bash
   terraform console
   ```
   Y dentro:
   ```
   > var.region
   "us-east-1"
   > var.perfil_aws
   "awsacademy-terraform"
   ```
   Se sale con `exit` o con `Ctrl+D`.

   Esta herramienta os va a servir todo el curso: es donde se prueba una expresión o una referencia antes de meterla en el código.

2. **Comprueba que `plan` no propone nada.**
   ```bash
   terraform plan
   ```
   No va a crear ningún recurso, porque no hay ninguno declarado. Que diga que no hay cambios **no** significa que esté roto: significa que lo que pides y lo que existe coinciden, y aquí ambas cosas están vacías.

3. **Comprueba la prioridad de los valores.** Lanza la consola pasando un valor por la línea de comandos:
   ```bash
   terraform console -var="region=eu-west-1"
   ```
   Y dentro:
   ```
   > var.region
   "eu-west-1"
   ```
   El `default` decía `us-east-1`, pero la línea de comandos manda más. Es la escala de prioridades de la diapositiva 28, comprobada sin crear nada.

4. **Comprueba que cambiar la variable cambia el proyecto.** Edita el `default` de `region` en `variables.tf`, ponle `eu-west-1`, y vuelve a entrar en la consola. Fíjate en que **no has tocado `providers.tf`**: el código se queda igual y el comportamiento cambia. Eso es todo lo que las variables hacen.

   Deja el valor como estaba antes de seguir.

## 8️⃣ Posibles mejoras / ampliaciones

1. **Quitar el `default`** — y ver qué hace Terraform cuando una variable no tiene valor.
2. **Añadir un `terraform.tfvars`** — y comprobar que gana al `default`. Es lo que se hace en los proyectos siguientes.
3. **Añadir una variable de otro tipo** — un `number` o un `list(string)`, para ver que no todo son cadenas.

---

## 🧪 Actividades sugeridas para clase
- Borra la línea `default` de la variable `region` y lanza `terraform console`. Terraform **no da error**: te pregunta el valor por pantalla con un `Enter a value:` y espera. Escribe uno y comprueba que lo usa.
- Añade una tercera variable, `nombre_alumno`, con tu nombre, y compruébala en la consola. Va en `variables.tf`, al final, como un bloque más y al mismo nivel que los otros dos. La vas a necesitar en los ejercicios siguientes para etiquetar recursos.
- Equivócate a propósito: cambia `var.region` por `var.regionn` en `providers.tf` y lanza `terraform validate`. Responde **`Success`**, aunque esa variable no existe.

  No es un fallo de Terraform. Este proyecto no tiene recursos, así que nadie necesita el proveedor, su configuración nunca llega a evaluarse y la errata no se descubre. Haz la misma prueba en `06-variables-2`, que sí tiene una VPC: allí la misma errata **sí** da error, y además te sugiere el nombre correcto.

  La conclusión es la que importa: `validate` no dice «esto está bien», dice «no he encontrado nada mal **en lo que he mirado**». Acuérdate de deshacer el cambio.

## ❓ Resolución de problemas (FAQ)
- **`terraform plan` dice que no hay cambios**: es lo esperado. Este proyecto no declara recursos.
- **`Reference to undeclared input variable`**: has usado `var.algo` sin declararlo en `variables.tf`. El nombre tiene que coincidir exactamente, incluidos los guiones bajos. Ojo: en **este** proyecto ese error no aparece aunque te equivoques, por lo que se explica en las actividades.
- **Terraform me pide un valor por pantalla**: esa variable no tiene `default` y no se lo has dado por ninguna otra vía. No es un error.
- **`terraform console` no arranca**: comprueba que has hecho `terraform init` antes.

## 🔒 Buenas prácticas mínimas
- Ponle siempre `description` a las variables, aunque no sea obligatorio.
- Ponle siempre `type`: evita errores difíciles de leer cuando el valor llega de un `.tfvars`.
- Un `default` está bien para un valor cómodo y sin riesgo, como la región. Para un dato crítico, mejor sin `default`, para que nadie despliegue por descuido con un valor que no quería.
- Que `validate` responda `Success` no garantiza que el código esté bien: garantiza que no hay errores en la parte que Terraform ha tenido que evaluar.

---

### Créditos
Material docente del módulo de Computación en la Nube (2º ASIR), elaborado con apoyo de IA generativa y revisado por el profesorado.
