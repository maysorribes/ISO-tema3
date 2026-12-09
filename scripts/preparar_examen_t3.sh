#!/bin/bash
# =====================================================================
#  ISO · Tema 3 · Examen práctico
#  preparar_examen_t3.sh — prepara el escenario en la máquina virtual
#
#  Uso (como tu usuario normal, desde el directorio donde está el script):
#      sudo bash preparar_examen_t3.sh
# =====================================================================

if [ "$(id -u)" -ne 0 ]; then
    echo "Ejecuta el script con sudo: sudo bash $0" >&2
    exit 1
fi

ALUMNO="${SUDO_USER:-}"
if [ -z "$ALUMNO" ] || [ "$ALUMNO" = "root" ]; then
    echo "Ejecuta el script con sudo desde tu usuario normal, no como root." >&2
    exit 1
fi
HOME_ALUMNO=$(getent passwd "$ALUMNO" | cut -d: -f6)
BASE=/opt/examen_t3

echo "Preparando el examen para el usuario $ALUMNO..."

# ---------- Datos de trabajo ----------
rm -rf "$BASE"
mkdir -p "$BASE"/{datos,enlaces,privado}

cd "$BASE/datos" || exit 1
for a in 2025 2026; do
    for m in 01 02 03 04 05 06 07 08 09 10 11 12; do
        [ "$a" = 2026 ] && [ "$m" \> 06 ] && continue
        echo "Informe mensual $m/$a" > "informe_${a}_${m}.txt"
    done
done
for f in A01 A02 B07 B15 C03 D11 a05; do
    echo "Factura $f" > "factura_${f}.pdf"
done
touch notas.odt presupuesto.ods leeme
truncate -s 15M copia_seguridad.img
truncate -s 12M video_formacion.mp4
truncate -s 2M  manual.pdf

# Fechas: los informes de 2025 y algunas facturas son "antiguos"
touch -d "2025-06-15 10:00" informe_2025_*.txt factura_A*.pdf manual.pdf
touch -d "2 days ago" informe_2026_*.txt
touch -d "1 day ago" video_formacion.mp4

# Directorio sin permisos para provocar errores en find
echo "No deberías poder leer esto" > "$BASE/privado/secreto.txt"
truncate -s 20M "$BASE/privado/oculto.bin"
chmod 700 "$BASE/privado"

# Paquete tree: se desinstala y se deja su .deb descargado para el
# bloque C8, de modo que el examen se pueda hacer sin internet
echo "Descargando el paquete tree (necesita internet)..."
apt-get purge -y tree >/dev/null 2>&1
mkdir -p "$BASE/paquetes"
( cd "$BASE/paquetes" && apt-get download tree >/dev/null 2>&1 ) \
    || ( apt-get update >/dev/null 2>&1 && cd "$BASE/paquetes" && apt-get download tree >/dev/null 2>&1 )
chmod 644 "$BASE"/paquetes/*.deb 2>/dev/null
if ! ls "$BASE"/paquetes/tree_*.deb >/dev/null 2>&1; then
    echo "AVISO: no se ha podido descargar tree. Comprueba que hay internet y vuelve a ejecutar el script." >&2
fi

# Enlaces simbólicos: dos rotos y dos correctos
ln -s ../datos/leeme            "$BASE/enlaces/leeme_ok"
ln -s /etc/hostname             "$BASE/enlaces/hostname_ok"
ln -s ../datos/informe_2024_12.txt "$BASE/enlaces/informe_viejo"
ln -s /etc/noexiste.conf        "$BASE/enlaces/config_perdida"

# Registro de accesos: fecha;hora;usuario;ip;servicio;resultado
cat > "$BASE/accesos.log" <<'EOF'
2026-12-01;08:02:11;marta;192.168.10.15;ssh;OK
2026-12-01;08:05:43;jorge;192.168.10.22;web;OK
2026-12-01;08:17:02;admin;10.0.5.200;ssh;FALLO
2026-12-01;08:17:09;admin;10.0.5.200;ssh;FALLO
2026-12-01;08:17:15;admin;10.0.5.200;ssh;FALLO
2026-12-01;09:01:30;eva;192.168.10.31;smb;OK
2026-12-01;09:12:44;toni;192.168.10.40;ftp;FALLO
2026-12-01;09:13:02;toni;192.168.10.40;ftp;OK
2026-12-01;10:20:18;rosa;192.168.10.18;web;OK
2026-12-01;11:45:00;root;10.2.33.7;ssh;FALLO
2026-12-02;08:00:52;marta;192.168.10.15;smb;OK
2026-12-02;08:03:27;jorge;192.168.10.22;ssh;OK
2026-12-02;08:40:10;luis;192.168.20.8;web;OK
2026-12-02;09:15:33;admin;10.0.5.200;ssh;FALLO
2026-12-02;09:15:39;root;10.0.5.200;ssh;FALLO
2026-12-02;10:02:04;eva;192.168.10.31;web;OK
2026-12-02;12:30:21;marta;192.168.10.15;ftp;FALLO
2026-12-02;12:30:40;marta;192.168.10.15;ftp;OK
2026-12-02;13:10:08;rosa;192.168.10.18;smb;OK
2026-12-03;07:58:14;jorge;192.168.10.22;web;OK
2026-12-03;08:22:47;luis;192.168.20.8;ssh;FALLO
2026-12-03;08:23:05;luis;192.168.20.8;ssh;OK
2026-12-03;09:44:19;root;10.2.33.7;ssh;FALLO
2026-12-03;09:44:26;root;10.2.33.7;ssh;FALLO
2026-12-03;11:11:11;toni;192.168.10.40;web;OK
2026-12-03;12:05:50;eva;192.168.10.31;ssh;OK
2026-12-03;16:47:02;marta;192.168.10.15;web;OK
2026-12-03;17:30:39;jorge;192.168.10.22;smb;OK
EOF
chmod 644 "$BASE/accesos.log"

# ---------- Proceso que consume CPU ----------
pkill -x calculo_pesado 2>/dev/null
id contable &>/dev/null || useradd -m -s /bin/bash -c "Cuenta del contable" contable
cat > /usr/local/bin/calculo_pesado <<'EOF'
#!/bin/bash
# Simula un cálculo que no termina nunca
while :; do :; done
EOF
chmod 755 /usr/local/bin/calculo_pesado
su - contable -c "nohup /usr/local/bin/calculo_pesado >/dev/null 2>&1 &"

# ---------- Historial de comandos ----------
# Cada comando se guarda al momento y con la fecha y la hora,
# para todos los usuarios (también si se entra con su - otro_usuario).
MARCA_INI="# >>> EXAMEN_T3 historial >>>"
MARCA_FIN="# <<< EXAMEN_T3 historial <<<"
[ -f /var/lib/examen_t3_inicio ] || date +%s > /var/lib/examen_t3_inicio
sed -i "/$MARCA_INI/,/$MARCA_FIN/d" /etc/bash.bashrc
cat >> /etc/bash.bashrc <<EOF
$MARCA_INI
export HISTTIMEFORMAT='%d/%m %H:%M:%S  '
export HISTSIZE=10000 HISTFILESIZE=20000
shopt -s histappend
PROMPT_COMMAND="history -a\${PROMPT_COMMAND:+; \$PROMPT_COMMAND}"
$MARCA_FIN
EOF

# ---------- Directorio de trabajo del alumno ----------
mkdir -p "$HOME_ALUMNO/EXAMEN"
RESP="$HOME_ALUMNO/EXAMEN/respuestas.txt"
if [ ! -f "$RESP" ]; then
    cat > "$RESP" <<EOF
EXAMEN PRÁCTICO ISO · TEMA 3
Alumno/a:
Usuario: $ALUMNO

No hace falta copiar los comandos: se recogen solos del historial.
Escribe aquí solo las respuestas a las preguntas de estos ejercicios.

=== Ejercicio 1 · Nombre y usuario del proceso que consume la CPU ===

=== Ejercicio 2 · ¿Has necesitado sudo? ¿Por qué? ===

=== Ejercicio 16 · Valor octal de los permisos de /srv/proyectos ===

=== Ejercicio 17 · chmod que has usado (numérico o simbólico). ¿A qué grupo pertenece informe.txt y por qué? ===

=== Ejercicio 18 · chmod que has usado (numérico o simbólico) para el fichero y el directorio ===
EOF
fi
chown -R "$ALUMNO": "$HOME_ALUMNO/EXAMEN"

echo
echo "Listo. Escenario creado en $BASE y directorio de trabajo en $HOME_ALUMNO/EXAMEN"
echo
echo "AHORA:"
echo "  1. Desconecta internet: menú Dispositivos > Red > desmarca 'Conectar cable de red'."
echo "  2. Cierra esta terminal y abre una nueva (para que se guarde el historial)."
