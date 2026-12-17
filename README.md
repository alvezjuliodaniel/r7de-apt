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
| `r7de-office` | R7DE Office: Writer, Calc e Impress con cinta, sobre el motor de LibreOffice (lo instala r7de-apps) |
| `r7-pdf` | Visor de PDF con pestañas (lo instala r7de-apps) |
| `r7-mediaplayer` | Reproductor multimedia con Biblioteca y En reproducción (lo instala r7de-apps) |
| `r7-winrun` | abre programas de Windows (.exe, .msi) con Wine, uno por prefijo (r7de-apps lo recomienda) |
| `r7-herramientas` | Optimizador, Crear USB de arranque, Restaurar sistema y Copias de seguridad (lo instala r7de-apps) |
| `r7-software` | Centro de software para instalar programas (lo instala r7de-apps) |
| `r7de-comp` | compositor propio r7-comp (sesión experimental) |
| `r7de-greeter` | pantalla de inicio de sesión sobre greetd |
| `r7de-archive-keyring` | clave de este repositorio y el origen de apt |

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
1EB8 AADB FDC3 7C34 680A  36A9 3D28 B015 5F14 ADDA
R7DE Repositorio, ed25519, solo firma, vence 2029-12-17
```

Para comprobarla: `gpg --show-keys /usr/share/keyrings/r7de-archive-keyring.gpg`.

Desde la 0.1.63 (y en la 0.1.64) el repositorio se firma con esta clave nueva (r7de-archive-keyring
versión 13). Si tenías instalada una versión anterior del paquete de la clave,
`apt update` va a rechazar el repositorio: vuelva a instalarlo bajando el .deb
como en «Instalar».

Versiones: `0.1.N`, donde N es la etapa del plan que trae los cambios.

## Actualizar el repositorio

Desde el código de r7de, con la clave privada en el llavero:

```sh
NATIVE=1 scripts/build-deb.sh
KEYVERSION=13 CLAVE=r7de-archive-keyring.asc URL=https://alvezjuliodaniel.github.io/r7de-apt scripts/build-meta.sh
REPO=/tmp/repo FIRMA=1EB8AADBFDC37C34680A36A93D28B0155F14ADDA scripts/repo-publicar.sh <los .deb>
```

Después copiar `dists/`, `pool/` y `r7de-archive-keyring.*` de `/tmp/repo` a
este repositorio (sin `conf/` ni `db/`), reemplazar el enlace
`dists/stable` por una copia de `dists/trixie` y hacer commit.

Licencia del software: MIT (ver r7de).
