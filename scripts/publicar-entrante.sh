#!/bin/sh
# Publica en el repositorio los .deb que esperan en entrante/ y firma los
# índices con TU clave (la privada no sale de tu máquina).
#
# Uso, desde la raíz de r7de-apt:
#   export GNUPGHOME=~/.r7de-gnupg
#   scripts/publicar-entrante.sh            (pregunta antes del push)
#   SIN_PUSH=1 scripts/publicar-entrante.sh (solo arma y firma)
#   SIN_FIRMA=1 SIN_PUSH=1 ...              (solo índices, para probar)
#
# Un solo pool/ para todas las suites y arquitecturas. Cada .deb va a la
# suite que dice su versión: con «+forky» (rama forky de r7de) a forky, con
# «+ubuntu26.04» (rama ubuntu-26.04) a resolute, el resto a trixie; y a la
# arquitectura de su nombre (_amd64, _arm64; los _all a todas).
#
# Necesita: git, gpg, dpkg-scanpackages (dpkg-dev), gzip y python3.
set -eu
cd "$(dirname "$0")/.."

suite_de_version() {
    case "$1" in
        *+forky*) echo forky ;;
        *+ubuntu26.04*) echo resolute ;;
        *) echo trixie ;;
    esac
}

# Suites y arquitecturas que se publican.
SUITES=${SUITES:-"trixie resolute forky"}
ARQS=${ARQS:-"amd64"}

[ "${SIN_PUSH:-0}" = 1 ] || git pull --ff-only
if [ "${SIN_FIRMA:-0}" != 1 ]; then
    FIRMA=${FIRMA:-$(gpg --with-colons --list-secret-keys | awk -F: '/^fpr:/ {print $10; exit}')}
    [ -n "$FIRMA" ] || { echo "No hay clave privada en GNUPGHOME=${GNUPGHOME:-~/.gnupg}" >&2; exit 1; }
fi

# 1) Cada paquete nuevo reemplaza a sus versiones anteriores en pool/ de
# la misma suite y arquitectura (las de la otra suite se quedan).
set -- entrante/*.deb
if [ -f "$1" ]; then
    for deb in "$@"; do
        pkg=$(dpkg-deb -f "$deb" Package)
        arq=$(dpkg-deb -f "$deb" Architecture)
        ver=$(dpkg-deb -f "$deb" Version)
        l=$(printf %s "$pkg" | cut -c1)
        dir="pool/main/$l/$pkg"
        mkdir -p "$dir"
        for viejo in "$dir"/*_"$arq".deb; do
            [ -f "$viejo" ] || continue
            [ "$(suite_de_version "$(dpkg-deb -f "$viejo" Version)")" = "$(suite_de_version "$ver")" ] || continue
            git rm -q --ignore-unmatch "$viejo"; rm -f "$viejo"
        done
        git mv -f "$deb" "$dir/" 2>/dev/null || mv "$deb" "$dir/"
        echo "  $pkg $ver $arq"
    done
elif [ "${SOLO_INDICES:-0}" != 1 ]; then
    echo "entrante/ está vacía (SOLO_INDICES=1 rearma los índices igual)" >&2
    exit 1
fi

# 2) Índices por suite y arquitectura.
desc() {
    case "$1" in
        trixie) echo "Escritorio R7DE para Debian 13 (trixie)" ;;
        forky) echo "Escritorio R7DE para Debian 14 (forky)" ;;
        resolute) echo "Escritorio R7DE para Ubuntu 26.04 LTS (resolute)" ;;
        *) echo "Escritorio R7DE ($1)" ;;
    esac
}
for s in $SUITES; do
    rm -rf "dists/$s"
    for a in $ARQS; do
        D="dists/$s/main/binary-$a"
        mkdir -p "$D"
        archivo=stable; [ "$s" = trixie ] || archivo=$s
        printf 'Archive: %s\nComponent: main\nOrigin: R7DE\nLabel: R7DE\nArchitecture: %s\nDescription: %s\n' \
            "$archivo" "$a" "$(desc "$s")" > "$D/Release"
        # Párrafos de la suite, por el sufijo de la versión.
        dpkg-scanpackages -m -a "$a" pool /dev/null 2>/dev/null | awk -v s="$s" '
            BEGIN { RS = ""; ORS = "\n\n" }
            {
                su = "trixie"
                if ($0 ~ /\nVersion: [^\n]*\+forky/) su = "forky"
                else if ($0 ~ /\nVersion: [^\n]*\+ubuntu26\.04/) su = "resolute"
            }
            su == s { print }
        ' > "$D/Packages"
        gzip -9nc "$D/Packages" > "$D/Packages.gz"
    done
    python3 -I - "$s" "$(desc "$s")" $ARQS <<'PY'
import email.utils, hashlib, os, sys
s, desc, arqs = sys.argv[1], sys.argv[2], sys.argv[3:]
base = 'dists/' + s
files = []
for a in arqs:
    files += ['main/binary-%s/%s' % (a, f) for f in ('Packages', 'Packages.gz', 'Release')]
fecha = email.utils.formatdate(usegmt=True).replace('GMT', 'UTC')
suite = 'stable' if s == 'trixie' else s
out = ('Origin: R7DE\nLabel: R7DE\nSuite: %s\nCodename: %s\nDate: %s\n'
       'Architectures: %s\nComponents: main\nDescription: %s\n') % (suite, s, fecha, ' '.join(arqs), desc)
for nombre, alg in (('MD5Sum', 'md5'), ('SHA1', 'sha1'), ('SHA256', 'sha256')):
    out += nombre + ':\n'
    for f in files:
        b = open(os.path.join(base, f), 'rb').read()
        out += ' %s %d %s\n' % (hashlib.new(alg, b).hexdigest(), len(b), f)
open(os.path.join(base, 'Release'), 'w').write(out)
PY
    # 3) Firma (pide la frase de paso).
    if [ "${SIN_FIRMA:-0}" != 1 ]; then
        gpg --default-key "$FIRMA" --clearsign -o "dists/$s/InRelease" "dists/$s/Release"
        gpg --default-key "$FIRMA" -abs -o "dists/$s/Release.gpg" "dists/$s/Release"
        gpg --verify "dists/$s/InRelease"
    fi
done
# Alias stable = trixie (Pages no sigue enlaces).
case " $SUITES " in *" trixie "*) rm -rf dists/stable && cp -r dists/trixie dists/stable ;; esac

# 4) Clave pública y paquete del keyring de trixie en la raíz (para instalar).
if [ "${SIN_FIRMA:-0}" != 1 ]; then
    gpg --armor --export "$FIRMA" > r7de-archive-keyring.asc
    kr=$(find pool -name 'r7de-archive-keyring_*_all.deb' ! -name '*+*' | sort -V | tail -1)
    [ -z "$kr" ] || cp "$kr" r7de-archive-keyring.deb
    krf=$(find pool -name 'r7de-archive-keyring_*+forky*_all.deb' | sort -V | tail -1)
    [ -z "$krf" ] || cp "$krf" r7de-archive-keyring-forky.deb
    kru=$(find pool -name 'r7de-archive-keyring_*+ubuntu26.04*_all.deb' | sort -V | tail -1)
    [ -z "$kru" ] || cp "$kru" r7de-archive-keyring-ubuntu26.04.deb
fi

resumen=$(for s in $SUITES; do for a in $ARQS; do
    printf '%s/%s %s, ' "$s" "$a" "$(grep -c '^Package:' "dists/$s/main/binary-$a/Packages" || true)"
done; done)
echo "Índices: ${resumen%, }"
[ "${SIN_FIRMA:-0}" = 1 ] && exit 0
git add -A
git commit -qm "Publicar: ${resumen%, }; firmado con ${FIRMA#"${FIRMA%????????}"}"
git --no-pager log --oneline -1
if [ "${SIN_PUSH:-0}" != 1 ]; then
    printf '¿Subir a GitHub? [s/N] '
    read -r r
    [ "$r" = s ] && git push
fi
