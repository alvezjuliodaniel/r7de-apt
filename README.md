# Repositorio apt de R7DE

Paquetes .deb de [R7DE](https://github.com/alvezjuliodaniel/r7de) para
Debian 13 (trixie), amd64. Este repositorio guarda solo el árbol
que lee apt (`dists/`, `pool/`) y la clave pública; el código está en r7de.

| Paquete | Qué instala |
|---|---|
| `r7de-full` | todo: escritorio, aplicaciones y recomendados |
| `r7de` | escritorio (barra, menú Inicio, escritorio, panel de control) |
| `r7de-apps` | Bloc de notas, WordPad, Calculadora, Paint, Recortes, Editor del Registro, Instalador, Programas y características y otras |
| `r7-cmd` | Símbolo del sistema (terminal de R7DE, reemplaza a foot) |
| `r7-mediaplayer` | Reproductor multimedia con Biblioteca y En reproducción (lo instala r7de-apps) |
| `r7-winrun` | abre programas de Windows (.exe, .msi) con Wine, uno por prefijo (r7de-apps lo recomienda) |
| `r7-herramientas` | Optimizador, Crear USB de arranque, Restaurar sistema y Copias de seguridad (lo instala r7de-apps) |
| `r7-software` | Centro de software para instalar programas (lo instala r7de-apps) |
| `r7nm-applet`, `r7vol-applet`, `r7energia-applet`, `r7actividades-applet` | íconos de red, volumen, energía y Centro de actividades de la bandeja (los instala r7de) |
| `r7-bt`, `r7-lector` | Bluetooth y lector de PDF propio (los instala r7de-apps) |
| `r7-notas`, `r7-charmap`, `r7-osk` | Notas rápidas, Mapa de caracteres y Teclado en pantalla (los instala r7de-apps) |
| `r7-wordpad` | WordPad: procesador de textos con cinta, RTF/DOCX/ODT (lo instala r7de-apps) |
| `r7de-comp` | compositor propio r7-comp (predeterminado de la sesión «R7DE»; «R7DE (labwc)» queda como alternativa) |
| `r7de-greeter` | pantalla de inicio de sesión sobre greetd |
| `r7de-archive-keyring` | clave de este repositorio y el origen de apt |

R7DE Office (`r7de-office`) y el visor de PDF `r7-pdf` ya no están acá:
tienen su propio repositorio apt, r7de-office-apt. `r7de-apps` sólo los
sugiere; desde 0.1.65 los PDF se abren con `r7-lector`.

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

## Debian 14 (forky) — rama forky

En esta rama el repositorio publica también la suite `forky`, en el mismo
`pool/`. Los paquetes de forky salen de la rama `forky` de r7de y llevan
`+forky` en la versión (`0.1.84+forky-1`), así que no chocan con los de
trixie y, al pasar un equipo de trixie a forky, apt los toma como más
nuevos. `scripts/publicar-entrante.sh` reparte cada .deb de `entrante/` por
su versión y arma `dists/trixie` (con su alias `stable`) y `dists/forky`.

En forky, el keyring es `r7de-archive-keyring-forky.deb` (versión `N+forky`,
con `Suites: forky`):

```sh
curl -fsSLO https://alvezjuliodaniel.github.io/r7de-apt/r7de-archive-keyring-forky.deb
sudo apt install ./r7de-archive-keyring-forky.deb
sudo apt update && sudo apt install r7de-full
```

## Clave de firma

```
3F98 0D18 3824 87D5 4C14  2D3A 450A 32F6 4B75 68FC
R7DE Repositorio, ed25519, vence 2029-12-20 (keyring 19, clave fija de Julio)
```

Hasta la primera publicación con `scripts/publicar-entrante.sh` los índices
siguen firmados con la anterior (`EE0D…1441`, keyring 18). Al pasar a la 19
cada máquina reinstala el keyring una vez; después la clave no cambia.

Para comprobarla: `gpg --show-keys /usr/share/keyrings/r7de-archive-keyring.gpg`.

Desde el 2026-12-21 (r7-lector 0.1.74-3 con PDFium) el repositorio se firma con esta
clave nueva (r7de-archive-keyring versión 18). Si tenías instalada una versión anterior del paquete de la clave,
`apt update` va a rechazar el repositorio: vuelva a instalarlo bajando el .deb
como en «Instalar».

Versiones: `0.1.N`, donde N es la etapa del plan que trae los cambios.

## Actualizar el repositorio

Desde ahora la clave privada vive solo en la máquina de Julio. Los paquetes
nuevos llegan a `entrante/` (apt no la mira) y se publican con:

```sh
export GNUPGHOME=~/.r7de-gnupg
scripts/publicar-entrante.sh
```

Eso los pasa a `pool/`, regenera y firma los índices y hace push.

### Flujo anterior

Se arma desde el código de r7de con reprepro y se publica con commit y push
a `main` (GitHub Pages sirve la raíz). Pasos completos en
`docs/desarrollo.md` (secciones 7 y 8) y piezas en `docs/repositorio.md`,
los dos en r7de. En corto, con la clave privada en `GNUPGHOME` y su huella
en `FIRMA`:

```sh
cd r7de
rm -rf target/debian && NATIVE=1 scripts/build-deb.sh
KEYVERSION=18 CLAVE=$GNUPGHOME/r7de-archive-keyring.asc \
    URL=https://alvezjuliodaniel.github.io/r7de-apt scripts/build-meta.sh
rm -rf /tmp/repo-r7de && REPO=/tmp/repo-r7de scripts/repo-publicar.sh target/debian/*.deb
cd ../r7de-apt
rm -rf dists pool && cp -a /tmp/repo-r7de/dists /tmp/repo-r7de/pool ./
rm -rf dists/stable && cp -r dists/trixie dists/stable   # Pages no sigue enlaces
cp /tmp/repo-r7de/r7de-archive-keyring.asc /tmp/repo-r7de/r7de-archive-keyring.deb ./
git add -A && git commit -m "R7DE 0.1.N" && git push
```

Sin `conf/` ni `db/` de reprepro. La privada de `3F98…68FC` vive solo en la
máquina de Julio (`~/.r7de-gnupg`, con respaldo); la de `EE0D…1441` no está
guardada.

Licencia del software: MIT (ver r7de).
