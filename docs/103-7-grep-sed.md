# 3.10 Búsqueda y edición de texto con `grep` y `sed`

Ya conocemos lo básico de `grep` y `sed` (apartado 3.2) y sabemos escribir expresiones regulares (apartado 3.9). Ahora vamos a usarlos juntos.

- `grep` **busca**: muestra las líneas que contienen un patrón.
- `sed` **modifica**: muestra el texto cambiado (borra, sustituye o selecciona líneas).

## `grep`

```bash
grep [opciones] PATRÓN [FICHEROS...]
```

| Opción | Efecto |
|---|---|
| `-i` | Ignora mayúsculas y minúsculas |
| `-v` | Muestra las líneas que **no** coinciden |
| `-c` | Cuenta las líneas que coinciden |
| `-n` | Muestra el número de línea |
| `-o` | Muestra **solo** la parte que coincide, no la línea entera |
| `-w` | Solo palabras completas |
| `-r` | Busca en todos los ficheros de un directorio |
| `-l` | Muestra solo el nombre de los ficheros que coinciden |
| `-E` | Expresiones regulares extendidas (permite usar `+`, `?`, `{}` y `()` sin `\`) |

```bash
$ grep -n 'root' /etc/passwd             # líneas con "root" y su número
$ grep -c 'bash' /etc/passwd             # cuántos usuarios usan bash
$ grep -v '^#' fichero                   # sin las líneas de comentario
$ grep -w 'root' /etc/passwd             # "root" como palabra (no "chroot")
$ grep -rl 'localhost' /etc 2>/dev/null  # qué ficheros de /etc lo contienen
$ grep -Eo '[0-9]+' fichero              # solo los números
```

Con `-o` y una expresión regular se pueden **extraer datos**, por ejemplo las IPs de un fichero:

```bash
$ grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' fichero
```

## `sed`

`sed` lee el texto **línea a línea**, le aplica una orden y muestra el resultado. **No cambia el fichero** salvo que se use `-i`.

```bash
sed [opciones] 'ORDEN' [FICHERO]
```

Las tres órdenes que más se usan son estas:

| Orden | Qué hace | Ejemplo |
|---|---|---|
| `p` | Muestra líneas (con `-n`, para que no salgan las demás) | `sed -n '3,6p' fichero` |
| `d` | Borra líneas de la salida | `sed '/^#/d' fichero` |
| `s` | Sustituye texto | `sed 's/viejo/nuevo/g' fichero` |

### Elegir las líneas

Delante de la orden se puede indicar a qué líneas se aplica. Si no se indica, se aplica a todas.

| Delante de la orden | Líneas |
|---|---|
| `5` | La línea 5 |
| `3,6` | De la 3 a la 6 |
| `$` | La última |
| `/patrón/` | Las que contienen el patrón |

```bash
$ sed -n '3,6p' fichero        # muestra las líneas 3 a 6
$ sed -n '$p' fichero          # muestra la última línea
$ sed '1d' fichero             # todo menos la primera línea
$ sed '/srv-/d' fichero        # todo menos las líneas que contienen "srv-"
$ sed '/^$/d' fichero          # sin las líneas vacías
```

### Sustituir

```bash
s/BUSCAR/REEMPLAZO/        # solo la primera vez en cada línea
s/BUSCAR/REEMPLAZO/g       # todas las veces (g = global)
```

```bash
$ sed 's/A101/Aula 101/' equipos.txt
$ sed 's/http:/https:/g' enlaces.txt
```

Si el texto tiene `/` (por ejemplo, rutas), se puede usar otro separador, como `|`:

```bash
$ sed 's|/bin/bash|/bin/zsh|' /etc/passwd
```

### Sustituir con grupos

Con `-E`, lo que va entre paréntesis forma un **grupo**. En el reemplazo, `\1` es lo que encontró el primer grupo, `\2` el segundo, etc. Sirve para **reordenar** o **quedarse con partes** de una línea.

```bash
$ echo "Garcia, Ana" | sed -E 's/(.*), (.*)/\2 \1/'
Ana Garcia
```

Primer grupo: `Garcia`. Segundo grupo: `Ana`. El reemplazo los escribe al revés.

### Modificar el fichero: `-i`

```bash
$ sed -i.bak 's/22.04/24.04/g' equipos.txt
```

Cambia el fichero y guarda una copia del original en `equipos.txt.bak`. Con `diff equipos.txt.bak equipos.txt` se ve qué ha cambiado.

!!! warning "Prueba antes sin `-i`"
    Ejecuta primero la orden sin `-i` para ver el resultado en pantalla. Cuando esté bien, añade `-i.bak`.

## Resumen

| Quiero... | Comando |
|---|---|
| Buscar líneas | `grep 'patrón' fichero` |
| Contarlas | `grep -c` |
| Ver las que **no** coinciden | `grep -v` |
| Extraer solo lo que coincide | `grep -Eo` |
| Ver unas líneas concretas | `sed -n '3,6p'` |
| Borrar líneas | `sed '/patrón/d'` |
| Sustituir texto | `sed 's/viejo/nuevo/g'` |
| Reordenar partes de una línea | `sed -E 's/(...)(...)/\2\1/'` |
| Cambiar el fichero de verdad | `sed -i.bak ...` |

## Ejercicios

**1.** Muestra las líneas de `/etc/passwd` que contienen `bash`, con su número de línea. Después, cuenta cuántas son.

??? success "Solución"
    ```bash
    $ grep -n 'bash' /etc/passwd
    $ grep -c 'bash' /etc/passwd
    ```

**2.** Muestra `/etc/ssh/sshd_config` (o cualquier fichero de configuración) sin comentarios ni líneas vacías.

??? success "Solución"
    ```bash
    $ grep -v '^#' /etc/ssh/sshd_config | grep -v '^$'
    ```
    O con `sed`: `sed '/^#/d; /^$/d' /etc/ssh/sshd_config`

**3.** Crea un fichero `ips.txt` con varias líneas que tengan IPs mezcladas con texto. Extrae solo las IPs.

??? success "Solución"
    ```bash
    $ grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' ips.txt
    ```

**4.** Copia `/etc/passwd` a `mipasswd`. Muestra solo las líneas 2 a 4 y después el fichero sin la primera línea.

??? success "Solución"
    ```bash
    $ cp /etc/passwd mipasswd
    $ sed -n '2,4p' mipasswd
    $ sed '1d' mipasswd
    ```

**5.** En `mipasswd`, cambia `/bin/bash` por `/bin/zsh` **en el fichero**, guardando una copia. Comprueba el cambio.

??? success "Solución"
    ```bash
    $ sed -i.bak 's|/bin/bash|/bin/zsh|' mipasswd
    $ diff mipasswd.bak mipasswd
    ```

**6.** Con `sed` y grupos, convierte `2026-10-24` en `24/10/2026`.

??? success "Solución"
    ```bash
    $ echo "2026-10-24" | sed -E 's|([0-9]{4})-([0-9]{2})-([0-9]{2})|\3/\2/\1|'
    ```
    Tres grupos: año, mes y día. El reemplazo los escribe en orden inverso. Se usa `|` como separador porque el resultado lleva `/`.
