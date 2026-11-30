# 3.17 Gestión de paquetes

En Linux el software no se suele descargar de la web del fabricante. Cada distribución tiene unos **repositorios** (servidores con miles de programas preparados para ese sistema) y un **gestor de paquetes** que los descarga, instala, actualiza y elimina.

Un **paquete** es un fichero que contiene los ficheros del programa y sus **dependencias**: los otros paquetes que necesita para funcionar.

| Familia | Distribuciones | Formato | Bajo nivel | Alto nivel |
|---|---|---|---|---|
| **Debian** | Debian, Ubuntu, Mint... | `.deb` | `dpkg` | `apt` |
| **Red Hat** | Fedora, RHEL, Rocky... | `.rpm` | `rpm` | `dnf` |

## Bajo nivel y alto nivel

- **Bajo nivel** (`dpkg`, `rpm`): trabaja con un fichero de paquete que **ya tienes** descargado. **No descarga nada ni resuelve dependencias**: si falta una, da error.
- **Alto nivel** (`apt`, `dnf`): trabaja con los **repositorios**. Busca el paquete, descarga sus dependencias y lo instala todo.

En el día a día se usa `apt` o `dnf`. `dpkg` y `rpm` sirven sobre todo para **consultar** o para instalar un paquete suelto.

## Debian y Ubuntu

Los repositorios se configuran en `/etc/apt/sources.list` y en `/etc/apt/sources.list.d/` (en Ubuntu 24.04, el fichero `ubuntu.sources`). Cada entrada indica la dirección del servidor, la versión de la distribución y las secciones (`main`, `universe`...).

### `apt`

```bash
$ sudo apt update                 # descarga la lista de paquetes (no actualiza nada)
$ apt list --upgradable           # qué se puede actualizar
$ sudo apt upgrade                # actualiza los paquetes instalados
$ apt search tree                 # busca
$ apt show tree                   # información: versión, tamaño, dependencias
$ apt download tree               # descarga el .deb sin instalarlo
$ sudo apt install htop           # instala con sus dependencias
$ sudo apt remove htop            # elimina, pero conserva la configuración
$ sudo apt purge htop             # elimina también la configuración
$ sudo apt autoremove             # elimina dependencias que ya nadie usa
```

`apt` (2014) reúne lo más usado de `apt-get` y `apt-cache` en un solo comando, con una salida más clara. Para scripts se sigue recomendando `apt-get`, porque su salida no cambia entre versiones.

### `dpkg`

```bash
$ sudo dpkg -i tree_*.deb         # instala un .deb
$ dpkg -l tree                    # ¿está instalado? (ii = instalado)
$ dpkg -L tree                    # ficheros que instaló
$ dpkg -S /usr/bin/tree           # a qué paquete pertenece un fichero
$ sudo dpkg -r tree               # elimina
```

## Fedora y Red Hat

Los repositorios son ficheros `.repo` en `/etc/yum.repos.d/`.

### `dnf`

`dnf` sustituyó a `yum` (Fedora 22, RHEL 8): mantiene casi las mismas órdenes, pero resuelve mejor las dependencias y es más rápido. El comando `yum` suele seguir existiendo como enlace a `dnf`.

```bash
$ dnf search tree                 # busca
$ dnf info tree                   # información
$ dnf download tree               # descarga el .rpm sin instalarlo
$ sudo dnf install htop           # instala con sus dependencias
$ sudo dnf remove htop            # elimina
$ sudo dnf upgrade                # actualiza todo el sistema
$ dnf history list                # historial de operaciones
```

`dnf` actualiza la lista de paquetes automáticamente; no hace falta un paso como `apt update`.

### `rpm`

```bash
$ sudo rpm -ivh tree-*.rpm        # instala (-v detalles, -h barra de progreso)
$ rpm -q tree                     # ¿está instalado?
$ rpm -ql tree                    # ficheros que instaló
$ rpm -qf /usr/bin/tree           # a qué paquete pertenece un fichero
$ rpm -qa                         # todos los paquetes instalados
$ sudo rpm -e tree                # elimina
```

## Equivalencias

| Tarea | Debian / Ubuntu | Fedora / Red Hat |
|---|---|---|
| Actualizar la lista de paquetes | `apt update` | `dnf check-update` (automático) |
| Actualizar el sistema | `apt upgrade` | `dnf upgrade` |
| Buscar | `apt search` | `dnf search` |
| Información | `apt show` | `dnf info` |
| Instalar del repositorio | `apt install` | `dnf install` |
| Instalar un fichero descargado | `dpkg -i` | `rpm -ivh` |
| Listar los instalados | `dpkg -l` | `rpm -qa` |
| Ficheros de un paquete | `dpkg -L` | `rpm -ql` |
| Paquete de un fichero | `dpkg -S` | `rpm -qf` |
| Eliminar | `apt remove` / `dpkg -r` | `dnf remove` / `rpm -e` |

!!! warning "Usa los repositorios oficiales"
    Sus paquetes están **firmados** (el gestor comprueba que nadie los ha modificado), reciben **actualizaciones de seguridad** y están probados con el sistema. Un paquete descargado de cualquier web se instala como root y puede hacer cualquier cosa.

## Ejercicios

**1.** ¿Qué pasa si instalas con `dpkg -i` un paquete al que le falta una dependencia?

??? success "Solución"
    `dpkg` no descarga nada: da error y el paquete queda a medias. Se arregla con `sudo apt -f install`, que descarga lo que falta y termina la instalación.

**2.** ¿A qué paquete pertenece el comando `passwd`? Resuélvelo en Ubuntu y en Fedora.

??? success "Solución"
    ```bash
    $ dpkg -S /usr/bin/passwd     # Ubuntu
    $ rpm -qf /usr/bin/passwd     # Fedora
    ```

**3.** Después de ejecutar `sudo apt update`, tus programas siguen en la misma versión. ¿Por qué?

??? success "Solución"
    `apt update` solo descarga la lista de paquetes disponibles. Para actualizarlos hay que ejecutar `sudo apt upgrade`.
