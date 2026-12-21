#!/bin/sh
# Publica en el repositorio los .deb que esperan en entrante/ y firma los
# índices con TU clave (la privada no sale de tu máquina).
#
# Uso, desde la raíz de r7de-apt:
#   export GNUPGHOME=~/.r7de-gnupg
#   scripts/publicar-entrante.sh            (pregunta antes del push)
#   SIN_PUSH=1 scripts/publicar-entrante.sh (solo arma y firma)
#
# Necesita: git, gpg, dpkg-scanpackages (dpkg-dev), gzip y python3.
set -eu
cd "$(dirname "$0")/.."
git pull --ff-only
FIRMA=${FIRMA:-$(gpg --with-colons --list-secret-keys | awk -F: '/^fpr:/ {print $10; exit}')}
[ -n "$FIRMA" ] || { echo "No hay clave privada en GNUPGHOME=${GNUPGHOME:-~/.gnupg}" >&2; exit 1; }
set -- entrante/*.deb
[ -f "$1" ] || { echo "entrante/ está vacía" >&2; exit 1; }

# 1) Cada paquete nuevo reemplaza a sus versiones anteriores en pool/.
for deb in "$@"; do
    pkg=$(dpkg-deb -f "$deb" Package)
    l=$(printf %s "$pkg" | cut -c1)
    dir="pool/main/$l/$pkg"
    git rm -q --ignore-unmatch "$dir"/*.deb
    rm -f "$dir"/*.deb
    mkdir -p "$dir"
    git mv -f "$deb" "$dir/" 2>/dev/null || mv "$deb" "$dir/"
    echo "  $pkg $(dpkg-deb -f "$dir/$(basename "$deb")" Version)"
done

# 2) Índices.
D=dists/trixie/main/binary-amd64
mkdir -p "$D"
printf 'Archive: stable\nComponent: main\nOrigin: R7DE\nLabel: R7DE\nArchitecture: amd64\nDescription: Escritorio R7DE para Debian 13 (trixie)\n' > "$D/Release"
dpkg-scanpackages pool /dev/null 2>/dev/null > "$D/Packages"
gzip -9nc "$D/Packages" > "$D/Packages.gz"
python3 -I - <<'PY'
import email.utils, hashlib, os
base = 'dists/trixie'
files = ['main/binary-amd64/Packages', 'main/binary-amd64/Packages.gz', 'main/binary-amd64/Release']
fecha = email.utils.formatdate(usegmt=True).replace('GMT', 'UTC')
out = ('Origin: R7DE\nLabel: R7DE\nSuite: stable\nCodename: trixie\nDate: %s\n'
       'Architectures: amd64\nComponents: main\n'
       'Description: Escritorio R7DE para Debian 13 (trixie)\n') % fecha
for nombre, alg in (('MD5Sum', 'md5'), ('SHA1', 'sha1'), ('SHA256', 'sha256')):
    out += nombre + ':\n'
    for f in files:
        b = open(os.path.join(base, f), 'rb').read()
        out += ' %s %d %s\n' % (hashlib.new(alg, b).hexdigest(), len(b), f)
open(os.path.join(base, 'Release'), 'w').write(out)
PY

# 3) Firma (pide la frase de paso) y copia para el alias stable.
rm -f dists/trixie/InRelease dists/trixie/Release.gpg
gpg --default-key "$FIRMA" --clearsign -o dists/trixie/InRelease dists/trixie/Release
gpg --default-key "$FIRMA" -abs -o dists/trixie/Release.gpg dists/trixie/Release
gpg --verify dists/trixie/InRelease
rm -rf dists/stable && cp -r dists/trixie dists/stable   # Pages no sigue enlaces

# 4) Clave pública y paquete del keyring en la raíz (para instalar).
gpg --armor --export "$FIRMA" > r7de-archive-keyring.asc
kr=$(find pool -name 'r7de-archive-keyring_*_all.deb' | sort -V | tail -1)
[ -z "$kr" ] || cp "$kr" r7de-archive-keyring.deb

git add -A
git commit -qm "Publicar: $(grep -c '^Package:' "$D/Packages") paquetes, firmado con ${FIRMA#"${FIRMA%????????}"}"
git --no-pager log --oneline -1
if [ "${SIN_PUSH:-0}" != 1 ]; then
    printf '¿Subir a GitHub? [s/N] '
    read -r r
    [ "$r" = s ] && git push
fi
