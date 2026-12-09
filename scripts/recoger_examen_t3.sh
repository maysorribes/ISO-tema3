#!/bin/bash
# =====================================================================
#  ISO · Tema 3 · Examen práctico
#  recoger_examen_t3.sh — recoge el estado de la máquina para corregir
#
#  Uso, al terminar el examen (como tu usuario normal):
#      sudo bash recoger_examen_t3.sh
#  Sube a Aules el fichero EXAMEN_T3_<usuario>.tar.gz que se crea
#  en tu directorio personal.
# =====================================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "Ejecuta el script con sudo: sudo bash $0" >&2
    exit 1
fi
ALUMNO="${SUDO_USER:-}"
if [ -z "$ALUMNO" ] || [ "$ALUMNO" = "root" ]; then
    echo "Ejecuta el script con sudo desde tu usuario normal." >&2
    exit 1
fi
HOME_ALUMNO=$(getent passwd "$ALUMNO" | cut -d: -f6)
TMP=$(mktemp -d)
DEST="$TMP/EXAMEN_T3_$ALUMNO"
mkdir -p "$DEST"
INF="$DEST/estado_sistema.txt"

sec() { printf '\n########## %s ##########\n' "$1" >> "$INF"; }
run() { printf '\n$ %s\n' "$*" >> "$INF"; eval "$@" >> "$INF" 2>&1; }

{
    echo "Recogida del examen ISO T3"
    echo "Usuario: $ALUMNO   Máquina: $(hostname)   Fecha: $(date '+%d/%m/%Y %H:%M')"
} > "$INF"

sec "C2-C3 · Ficheros de trabajo"
run "ls -laR '$HOME_ALUMNO/EXAMEN'"
run "tar -tzf '$HOME_ALUMNO/EXAMEN/empresa.tar.gz'"

sec "C1 · Procesos"
run "ps -C calculo_pesado,sleep -o pid,ppid,user,ni,stat,%cpu,cmd"

sec "C5 · Usuarios y grupos"
run "getent group ventas soporte"
run "grep -E '^(marta|jorge):' /etc/passwd"
printf '\n$ /etc/shadow (sin el hash): usuario estado ultimo min max aviso inactivo expira\n' >> "$INF"
awk -F: '$1 ~ /^(marta|jorge)$/ {
    estado = (substr($2,1,1) == "!") ? "BLOQUEADA" : "activa"
    print $1, estado, $3, $4, $5, $6, $7, $8 }' /etc/shadow >> "$INF"
run "grep -E '^(ventas|soporte):' /etc/gshadow"
run "id marta"
run "id jorge"
run "chage -l marta"
run "chage -l jorge"

sec "C6 · Permisos"
run "ls -ld /srv/proyectos"
run "ls -la /srv/proyectos"
run "ls -ld '$HOME_ALUMNO/EXAMEN/empresa/admin' '$HOME_ALUMNO/EXAMEN/empresa/admin/nominas'"
run "ls -l '$HOME_ALUMNO/EXAMEN/empresa/admin/nominas'"

sec "C7 · Enlaces"
run "ls -li '$HOME_ALUMNO/EXAMEN/hosts_duro' '$HOME_ALUMNO/EXAMEN/empresa/tecnico/incidencias/hosts.bak'"
run "ls -l '$HOME_ALUMNO/EXAMEN/logs'"

sec "C8 · Paquetes"
run "dpkg -l tree"
run "grep -E ' (install|remove|purge) tree' /var/log/dpkg.log | tail -5"

# ---------- Datos para el corrector automático (clave=valor) ----------
DAT="$DEST/datos_correccion.txt"
E="$HOME_ALUMNO/EXAMEN"
d() { printf '%s=%s\n' "$1" "$2" >> "$DAT"; }
st() { stat -c '%A %U %G %i %h' "$1" 2>/dev/null || echo "NO_EXISTE"; }
: > "$DAT"
d version 3
d alumno "$ALUMNO"
d calculo_vivo "$(ps -C calculo_pesado -o stat= 2>/dev/null | grep -qv '^Z' && echo 1 || echo 0)"
d calculo_ni "$(ps -C calculo_pesado -o ni= 2>/dev/null | head -1 | tr -d ' ')"
d grupo_ventas "$(getent group ventas)"
d grupo_soporte "$(getent group soporte)"
d passwd_marta "$(getent passwd marta)"
d passwd_jorge "$(getent passwd jorge)"
d shadow_marta "$(awk -F: '$1=="marta"{print $3":"$4":"$5":"$6":"$7":"$8}' /etc/shadow)"
d grupos_marta "$(id -Gn marta 2>/dev/null)"
d grupos_jorge "$(id -Gn jorge 2>/dev/null)"
d proyectos "$(st /srv/proyectos)"
d informe "$(st /srv/proyectos/informe.txt)"
d admin "$(st "$E/empresa/admin")"
d nominas_txt "$(st "$E/empresa/admin/nominas/nominas.txt")"
d hosts_bak "$(st "$E/empresa/tecnico/incidencias/hosts.bak")"
d hosts_duro "$(st "$E/hosts_duro")"
d logs_tipo "$(stat -c %F "$E/logs" 2>/dev/null)"
d logs_destino "$(readlink "$E/logs" 2>/dev/null)"
d tree "$(dpkg-query -W -f='${Status}' tree 2>/dev/null)"

# Ficheros del alumno
cp -a "$HOME_ALUMNO/EXAMEN" "$DEST/EXAMEN" 2>/dev/null
rm -f "$DEST"/EXAMEN/*.deb

# Historial de comandos de todos los usuarios desde que empezó el examen,
# con la hora de cada comando
INICIO=$(cat /var/lib/examen_t3_inicio 2>/dev/null || echo 0)
HIST="$DEST/historial_comandos.txt"
: > "$HIST"
for h in /root $(getent passwd | awk -F: '$3 >= 1000 && $3 < 60000 {print $6}'); do
    f="$h/.bash_history"
    [ -f "$f" ] || continue
    usuario=$(stat -c %U "$f")
    lineas=$(awk -v ini="$INICIO" '
        /^#[0-9]+$/ { ts = substr($0, 2); next }
        ts != "" && ts >= ini {
            c = "date -d @" ts " +%H:%M:%S"; c | getline hora; close(c)
            print hora "  " $0 }' "$f")
    [ -n "$lineas" ] || continue
    printf '\n########## Comandos de %s ##########\n%s\n' "$usuario" "$lineas" >> "$HIST"
done

SALIDA="$HOME_ALUMNO/EXAMEN_T3_$ALUMNO.tar.gz"
tar -czf "$SALIDA" -C "$TMP" "EXAMEN_T3_$ALUMNO"
chown "$ALUMNO": "$SALIDA"
rm -rf "$TMP"

# Parar el proceso del examen, si sigue vivo, y quitar la configuración
# del historial que puso el script de preparación
pkill -x calculo_pesado 2>/dev/null
sed -i '/# >>> EXAMEN_T3 historial >>>/,/# <<< EXAMEN_T3 historial <<</d' /etc/bash.bashrc

echo "Recogida terminada: $SALIDA"
echo "Vuelve a conectar internet (Dispositivos > Red > 'Conectar cable de red')"
echo "y sube ese fichero a la tarea del examen en Aules."
