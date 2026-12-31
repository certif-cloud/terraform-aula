# terraform-aula

Material de **Terraform** del módulo de Computación en la Nube, 2º de ASIR.

Aquí está el **código** que se usa en clase: los ejercicios de la teoría y las prácticas guiadas de cada sesión. Los documentos (guías, fichas y presentaciones) están en la web del proyecto, no en este repositorio.

---

## Cómo se usa

Tres reglas, y la tercera es la importante:

1. **Clónalo una vez**, al principio del bloque:
   ```bash
   git clone https://github.com/certif-cloud/terraform-aula.git
   ```

2. **Actualízalo al empezar cada sesión**, porque se corrigen cosas sobre la marcha:
   ```bash
   git pull
   ```

3. **No trabajes dentro de este repositorio.** Copia la carpeta del ejercicio a **tu** repositorio `cn-iac-<tunombre>` y trabaja allí.

> ⚠️ **Por qué la tercera regla.** Los enunciados te piden modificar el código: cambiar nombres, añadir etiquetas, tocar rangos de red. Si haces esos cambios aquí dentro y después se publica una corrección, el `git pull` de la sesión siguiente te dará un conflicto y perderás tiempo resolviéndolo en lugar de haciendo la práctica.

---

## Qué hay dentro

| Carpeta | Contenido |
|---|---|
| `00-entorno/` | Cómo preparar el equipo: credenciales, perfil de AWS CLI, caché de proveedores, instalación de herramientas. **Empieza por aquí.** |
| `ejercicios/` | Los proyectos que acompañan a la presentación de teoría. Cada uno con su `README.md`. |

Las carpetas `sesion-NN/` con las prácticas guiadas se irán añadiendo a lo largo del bloque.

---

## Antes de empezar

Lee **`00-entorno/README.md`** y déjalo hecho. En resumen:

- Terraform, AWS CLI y Git instalados.
- El perfil de AWS CLI configurado con el nombre **`awsacademy-terraform`**.
- La caché de proveedores activada, para no descargar el proveedor en cada proyecto.
- El ritual de inicio de cada sesión: abrir el Learner Lab, esperar al indicador verde y copiar las credenciales.

> Las credenciales del Learner Lab **caducan al cerrar la sesión**. Hay que volver a copiarlas cada día.

---

## Convenciones del curso

Son las mismas en todos los proyectos. Si algo no cuadra, probablemente sea una errata: avisa.

| | |
|---|---|
| Perfil de AWS CLI | `awsacademy-terraform` |
| Región | `us-east-1` (N. Virginia) |
| Versión del proveedor | `~> 6.0` |
| Sistema operativo | Ubuntu Server 26.04 LTS |
| Tipo de instancia | `t3.micro` |

**Cómo se nombran los recursos**, dos reglas:

1. El **nombre de Terraform** describe el *papel* del recurso, nunca su tipo, en minúsculas y con guion bajo. Se escribe `aws_subnet.publica`, no `aws_subnet.subred_publica`, porque el tipo ya va delante.
2. La **etiqueta `Name`** sí se ve en la consola de AWS: guiones medios y tu nombre, por ejemplo `subred-publica-ana`. En una cuenta compartida es la única forma de saber de quién es cada recurso.

---

## Al terminar, siempre

```bash
terraform destroy
```

Y una comprobación en la consola de AWS de que no queda nada encendido. El crédito del Learner Lab es limitado y se consume mientras los recursos existen, aunque no los estés usando.

---

## Qué no se sube nunca a Git

El `.gitignore` ya lo cubre, pero conviene saberlo:

- El fichero de estado (`terraform.tfstate`) y la carpeta `.terraform/`.
- Las credenciales, en cualquier formato.
- Las claves privadas: `vockey.pem`, `*.ppk`.
- Los `*.tfvars` con valores reales. Sí se sube `terraform.tfvars.ejemplo`.

El `.terraform.lock.hcl` **sí se sube**: es lo que garantiza que toda la clase instale exactamente la misma versión del proveedor.

---

## Licencia y créditos

Material docente de **CERTIF-CLOUD**, publicado bajo **CC BY-NC-SA 4.0**.

Elaborado con apoyo de IA generativa y revisado por el profesorado.
