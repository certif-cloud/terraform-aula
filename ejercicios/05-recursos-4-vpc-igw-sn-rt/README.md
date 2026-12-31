# 🌐 Una red pública completa: lo que la consola hace sin preguntar

## 1️⃣ Título del proyecto
**Terraform: VPC, pasarela de internet, subred, rutas y una EC2 accesible**

## 2️⃣ Descripción del proyecto
Este proyecto monta una **red pública completa** y lanza una instancia EC2 dentro, alcanzable desde internet. Es el primer ejercicio con una arquitectura de verdad: seis recursos de red más la máquina.

Esto ya lo sabéis hacer en la consola. Lo que cambia aquí no es la red, es que **hay que declarar todo lo que la consola hace por su cuenta**:

| En la consola | En Terraform |
|---|---|
| Al crear una VPC, AWS te crea una tabla de rutas principal | La tabla de rutas se declara |
| AWS asocia sola las subredes a esa tabla | La asociación se declara |
| Un grupo de seguridad nuevo trae una regla de salida que permite todo | La regla de salida se declara |
| El asistente de lanzamiento te rellena la red por defecto | La subred y el grupo se pasan por referencia |

Por eso el código parece más largo que el trabajo manual. No hace más cosas: las dice todas.

> **Qué se aprende**: a leer una arquitectura entera en código, y a distinguir lo que es infraestructura real de lo que eran comodidades del asistente de la consola.

## 3️⃣ Requisitos previos
- **Terraform** y **AWS CLI** instalados.
- El perfil **`awsacademy-terraform`** configurado. Si no lo tienes, revisa `00-entorno/README.md`.
- Sesión del **Learner Lab** activa, con las credenciales recién copiadas.
- Haber hecho `05-recursos-3`: aquí se dan por sabidas las referencias entre recursos.

## 4️⃣ Estructura del proyecto
```
.
├── providers.tf   # Bloques terraform y provider
├── main.tf        # Los siete recursos
└── README.md      # Este documento
```

El `main.tf` está dividido en cuatro bloques comentados: **red**, **rutas**, **seguridad** y **máquina**.

## 5️⃣ Explicación del código

### Bloque 1 · La red

- **`aws_vpc.principal`** — la red privada, `10.0.0.0/16`. Las dos opciones `enable_dns_support` y `enable_dns_hostnames` vienen marcadas por defecto en la consola; aquí hay que pedirlas, y sin ellas la instancia no tendría nombre DNS público.
- **`aws_internet_gateway.igw`** — la pasarela. En la consola son dos pasos (crearla y luego conectarla a una VPC); aquí el argumento `vpc_id` hace los dos a la vez.
- **`aws_subnet.publica`** — el trozo de red donde irá la máquina. `map_public_ip_on_launch = true` es la casilla «Habilitar asignación automática de IP pública», que en la consola está **desmarcada** por defecto. Es lo que hace que esta subred sea pública para las máquinas que se lancen dentro.

### Bloque 2 · Las rutas

Este es el bloque que más sorprende, porque en la consola casi no existe.

- **`aws_route_table.publica`** — nace vacía, salvo la ruta local de la propia VPC, que AWS pone siempre y que no se declara porque no se puede tocar.
- **`aws_route.internet`** — «todo lo que no sea de mi red (`0.0.0.0/0`), mándalo a la pasarela». Esta línea es la que de verdad da salida a internet.
- **`aws_route_table_association.publica`** — conecta la tabla con la subred.

> ⚠️ **El fallo más habitual** es olvidar la asociación. Terraform aplica sin error, la tabla existe, la ruta existe… y la máquina no tiene internet, porque esa tabla no se le está aplicando a ninguna subred.

### Bloque 3 · La seguridad

El grupo de seguridad se declara **vacío**, y cada regla es un recurso aparte:

- `aws_security_group.web` — el grupo. Su argumento `name` **no puede empezar por `sg-`**: ese prefijo está reservado para los identificadores que genera AWS.
- Tres `aws_vpc_security_group_ingress_rule` — SSH, HTTP y HTTPS.
- Un `aws_vpc_security_group_egress_rule` — la salida.

Dos cosas que no se ven en la consola:

1. **La regla de salida hay que escribirla.** En la consola, un grupo nuevo trae ya una regla que permite todo el tráfico de salida. Terraform la elimina si no la declaras, y entonces la máquina arranca pero no puede ni actualizar paquetes.
2. **Cada regla admite un solo origen.** Donde en la consola pondrías dos CIDR en la misma regla, aquí son dos recursos. A cambio, cada regla tiene su propia descripción y su propio identificador, que es justo lo que faltaba en la forma antigua.

### Bloque 4 · La máquina

En `aws_instance.servidor` no hay nada de red escrito a mano: `subnet_id` y `vpc_security_group_ids` son referencias. Esas dos líneas son las que obligan a Terraform a construir **toda** la red antes que la máquina.

## 6️⃣ Cómo ejecutar el proyecto (paso a paso)

1. ```bash
   terraform init
   ```
2. ```bash
   terraform fmt
   terraform validate
   ```
3. ```bash
   terraform plan
   ```
   Va a crear **12 recursos**. Antes de aplicar, lee el apartado 7️⃣.
4. ```bash
   terraform apply
   ```
5. **Comprueba el resultado**: apartado 7️⃣, antes de destruir.
6. ```bash
   terraform destroy
   ```

> ⚠️ **Costes**: la red es gratis, pero la instancia consume crédito del Learner Lab mientras está encendida. Destruye al terminar.

## 7️⃣ Comprobaciones del ejercicio

1. **Cuenta los recursos del plan.** Son **12**: VPC, pasarela, subred, tabla de rutas, ruta, asociación, grupo de seguridad, cuatro reglas e instancia. Si te sale otro número, falta o sobra algo.

2. **Las dependencias, en el plan.** Busca en la instancia las líneas `subnet_id` y `vpc_security_group_ids`: las dos ponen `(known after apply)`. La máquina no se puede crear hasta que existan la subred y el grupo.

3. **El orden de creación.** En la salida del `apply`, la VPC termina primero y la instancia la última. Nadie ha escrito ese orden.

4. **La red, en la consola.** VPC → Subredes: `subred-publica-tunombre` cuelga de `vpc-principal-tunombre`. Pestaña **Asociaciones de subred** de la tabla de rutas: tiene que aparecer la subred. Si está vacía, la asociación no se aplicó.

5. **La máquina es alcanzable.** EC2 → Instancias: la instancia tiene **IP pública**. Conéctate:
   ```bash
   ssh -i vockey.pem ubuntu@<IP-publica>
   ```
   El usuario es **`ubuntu`**, no `ec2-user`: esa imagen es Ubuntu, no Amazon Linux.

6. **La salida funciona.** Ya dentro de la máquina:
   ```bash
   ping -c 3 8.8.8.8
   ```
   Si responde, la ruta y la asociación están bien. Si no, vuelve al punto 4.

7. **Idempotencia.** Vuelve a lanzar `terraform plan`: tiene que responder **`No changes`**.

8. **El orden de borrado.** En el `destroy`, la instancia se va primero y la VPC la última.

## 8️⃣ Posibles mejoras / ampliaciones

1. **Variables** — los dos CIDR, el tipo de instancia y la AMI. Es lo que se hace en `06-VARIABLES-*`.
2. **Un `output` con la IP pública** — para no tener que buscarla en la consola después de cada `apply`.
3. **Cerrar el SSH** — `0.0.0.0/0` significa «desde cualquier sitio del mundo». En algo real se restringe a un rango conocido.
4. **Una segunda subred privada** — con su tabla de rutas propia, sin ruta a la pasarela. Es el salto a `05-recursos-5`.

---

## 🧪 Actividades sugeridas para clase
- Comenta el recurso `aws_route_table_association.publica`, aplica, y comprueba desde la máquina que ya no hay salida a internet. Vuelve a ponerlo. Es la forma más rápida de entender para qué sirve.
- Restringe el SSH para que solo se permita desde la red del instituto, en lugar de `0.0.0.0/0`.
- Añade una cuarta regla de entrada y observa que el `plan` dice `1 to add`, no que recree el grupo entero.

## ❓ Resolución de problemas (FAQ)
- **La instancia no tiene IP pública**: revisa `map_public_ip_on_launch` en la subred y `associate_public_ip_address` en la instancia.
- **Tengo IP pública pero no puedo conectarme**: casi siempre es la asociación de la tabla de rutas, o el puerto 22 cerrado en el grupo de seguridad.
- **Conecto por SSH pero la máquina no sale a internet**: falta la regla de salida del grupo de seguridad, o la ruta `0.0.0.0/0`.
- **`Value (sg-...) for parameter GroupName is invalid`**: el argumento `name` del grupo de seguridad no puede empezar por `sg-`, porque AWS reserva ese prefijo para los identificadores de grupo. La etiqueta `Name` sí admite cualquier valor: son dos cosas distintas.
- **`Invalid rule description`**: el campo `description` de una regla de grupo de seguridad **no admite tildes ni eñes**. El juego de caracteres válido es `a-zA-Z0-9. _-:/()#,@[]+=&;{}!$*`. Escribe las descripciones sin acentos.
- **`Permission denied (publickey)`**: o el usuario no es `ubuntu`, o falta `chmod 400 vockey.pem` (solo en Linux).
- **Autenticación fallida con AWS**: en el Learner Lab las credenciales caducan al cerrar la sesión. Vuelve a copiarlas y comprueba con `aws sts get-caller-identity --profile awsacademy-terraform`.

## 🔒 Buenas prácticas mínimas
- `0.0.0.0/0` en el puerto 22 es aceptable **solo** en un laboratorio. Nunca en nada real.
- Una regla por recurso, con su descripción: dentro de seis meses, nadie recuerda para qué se abrió un puerto.
- Destruye siempre al terminar. Una red olvidada no cuesta dinero; una instancia, sí.

---

### Créditos
Material docente del módulo de Computación en la Nube (2º ASIR), elaborado con apoyo de IA generativa y revisado por el profesorado.
