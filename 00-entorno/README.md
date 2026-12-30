# 00 · Entorno de trabajo

## Ritual de inicio (cada sesión)

1. Abrir el Learner Lab y esperar al indicador **verde** (Ready).
2. Anotar el crédito disponible.
3. **AWS Details → Show** y copiar los tres valores al fichero de credenciales.
4. Comprobar que funcionan.

## Dónde va el fichero de credenciales

| Sistema | Ruta |
|---|---|
| Linux Mint | `~/.aws/credentials` |
| Windows | `C:\Users\<usuario>\.aws\credentials` |

Contenido:

```ini
[awsacademy-terraform]
aws_access_key_id     = ASIA...
aws_secret_access_key = ...
aws_session_token     = ...
```

> El perfil se llama **`awsacademy-terraform`** en todo el curso. Es el nombre
> que aparece en el bloque `provider` de todos los proyectos, así que tiene que
> coincidir exactamente.

Comprobación:

```bash
aws sts get-caller-identity --profile awsacademy-terraform
```

Debe devolver un JSON con `UserId`, `Account` y `Arn`.

## La clave SSH

El Learner Lab genera `vockey.pem`. **En Linux hay que ajustarle los permisos**
o SSH se niega a usarla:

```bash
chmod 400 vockey.pem
```

En Windows no hace falta.

> `vockey.pem` NUNCA se sube a Git. El `.gitignore` lo excluye.

## La caché de proveedores

Sin esto, cada proyecto se descarga su propia copia del proveedor de AWS, que
son varios cientos de megas. Con veinte equipos a la vez, la línea del centro
lo nota.

Se configura **una sola vez** por equipo:

| Sistema | Fichero | Contenido |
|---|---|---|
| Linux Mint | `~/.terraformrc` | `plugin_cache_dir = "$HOME/.terraform.d/plugin-cache"` |
| Windows | `%APPDATA%\terraform.rc` | `plugin_cache_dir = "C:/Users/<usuario>/AppData/Roaming/terraform.d/plugin-cache"` |

La carpeta tiene que existir antes. En Windows, **con barras normales**, no
invertidas.

## Comprobar las herramientas

```bash
terraform --version
aws --version
git --version
```

## Instalación

| | Windows | Linux Mint |
|---|---|---|
| Terraform | `winget install HashiCorp.Terraform` | Repositorio de HashiCorp con `apt` |
| AWS CLI | `winget install Amazon.AWSCLI` | `sudo apt install awscli` |
| Git | `winget install Git.Git` | `sudo apt install git` |

## Al terminar SIEMPRE

```bash
terraform destroy
```

Y comprobar en la consola de AWS que no queda nada. El NAT Gateway, cuando
llegue, cuesta dinero cada hora que siga encendido.
