# Repositorio apt de R7DE

Paquetes .deb de [R7DE](https://github.com/alvezjuliodaniel/r7de) para
Debian 13 (trixie), amd64. Este repositorio guarda solo el árbol
que lee apt (`dists/`, `pool/`) y la clave pública; el código está en r7de.

| Paquete | Qué instala |
|---|---|
| `r7de-full` | todo: escritorio, aplicaciones y recomendados |
| `r7de` | escritorio (barra, menú Inicio, escritorio, panel de control) |
| `r7de-apps` | Bloc de notas, Calculadora, Paint, Recortes, Editor del Registro, Instalador, Programas y características y otras |
| `r7-cmd` | Símbolo del sistema (terminal de R7DE, reemplaza a foot) |
| `r7-mediaplayer` | Reproductor multimedia con Biblioteca y En reproducción (lo instala r7de-apps) |
| `r7-winrun` | abre programas de Windows (.exe, .msi) con Wine, uno por prefijo (r7de-apps lo recomienda) |
| `r7-herramientas` | Optimizador, Crear USB de arranque, Restaurar sistema y Copias de seguridad (lo instala r7de-apps) |
| `r7-software` | Centro de software para instalar programas (lo instala r7de-apps) |
| `r7de-comp` | compositor propio r7-comp (sesión experimental) |
| `r7de-greeter` | pantalla de inicio de sesión sobre greetd |
| `r7de-archive-keyring` | clave de este repositorio y el origen de apt |

R7DE Office (`r7de-office`) y el visor de PDF `r7-pdf` ya no están acá:
tienen su propio repositorio apt, r7de-office-apt. `r7de-apps` sólo los
sugiere; sin r7-pdf, los PDF se abren con Evince, Okular o qpdfview si están
instalados.

## Instalar

```sh
curl -fsSLO https://alvezjuliodaniel.github.io/r7de-apt/r7de-archive-keyring.deb
sudo apt install ./r7de-archive-keyring.deb
sudo apt update
sudo apt install r7de-full
```

`r7de-archive-keyring` deja la clave en
`/usr/share/keyrings/r7de-archive-keyring.gpg` y el origen en
`/etc/apt/sources.list.d/r7de.sources` (suite `trixie`, alias `stable`).

## Clave de firma

```
0BB7 776F 518D FE85 B1DC  E062 100F 982D 492C 82E0
R7DE Repositorio, ed25519, solo firma, vence 2029-12-17
```

Para comprobarla: `gpg --show-keys /usr/share/keyrings/r7de-archive-keyring.gpg`.

Desde el 2026-12-18 (r7de-apps 0.1.64-2) el repositorio se firma con esta
clave nueva (r7de-archive-keyring versión 14). Si tenías instalada una versión anterior del paquete de la clave,
`apt update` va a rechazar el repositorio: vuelva a instalarlo bajando el .deb
como en «Instalar».

Versiones: `0.1.N`, donde N es la etapa del plan que trae los cambios.

## Actualizar el repositorio

Se arma desde el código de r7de con reprepro y se publica con commit y push
a `main` (GitHub Pages sirve la raíz). Pasos completos en
`docs/desarrollo.md` (secciones 7 y 8) y piezas en `docs/repositorio.md`,
los dos en r7de. En corto, con la clave privada en `GNUPGHOME` y su huella
en `FIRMA`:

```sh
cd r7de
rm -rf target/debian && NATIVE=1 scripts/build-deb.sh
KEYVERSION=15 CLAVE=$GNUPGHOME/r7de-archive-keyring.asc \
    URL=https://alvezjuliodaniel.github.io/r7de-apt scripts/build-meta.sh
rm -rf /tmp/repo-r7de && REPO=/tmp/repo-r7de scripts/repo-publicar.sh target/debian/*.deb
cd ../r7de-apt
rm -rf dists pool && cp -a /tmp/repo-r7de/dists /tmp/repo-r7de/pool ./
rm -rf dists/stable && cp -r dists/trixie dists/stable   # Pages no sigue enlaces
cp /tmp/repo-r7de/r7de-archive-keyring.asc /tmp/repo-r7de/r7de-archive-keyring.deb ./
git add -A && git commit -m "R7DE 0.1.N" && git push
```

Sin `conf/` ni `db/` de reprepro. La parte privada de la clave actual
(`0BB7…82E0`) no está guardada: la próxima publicación va con una clave
nueva (`scripts/repo-clave.sh` de r7de) y `KEYVERSION=15`; después hay que
poner acá la huella nueva y las máquinas reinstalan el keyring.

Licencia del software: MIT (ver r7de).
