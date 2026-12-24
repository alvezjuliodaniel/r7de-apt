# Repositorio apt de R7DE

Paquetes .deb de [R7DE](https://github.com/alvezjuliodaniel/r7de) para
Debian 13 (trixie), Debian 14 (forky, en desarrollo) y Ubuntu 26.04 LTS
(resolute), amd64, cada uno en su suite. Este repositorio guarda solo el árbol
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
| `r7-admin` | Visor de eventos, Servicios, Monitor de recursos, Información del sistema, Programador de tareas y otras herramientas administrativas (lo instala r7de-apps) |
| `r7-ayuda` | Ayuda y soporte técnico (lo instala r7de-apps) |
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

## Instalar en Debian 13

```sh
curl -fsSLO https://alvezjuliodaniel.github.io/r7de-apt/r7de-archive-keyring.deb
sudo apt install ./r7de-archive-keyring.deb
sudo apt update
sudo apt install r7de-full
```

`r7de-archive-keyring` deja la clave en
`/usr/share/keyrings/r7de-archive-keyring.gpg` y el origen en
`/etc/apt/sources.list.d/r7de.sources` (suite `trixie`, alias `stable`).

## Instalar en Debian 14 (forky)

Forky usa la suite `forky`, separada de `trixie`. Los paquetes salen de la
rama `forky` de r7de (armados en Debian forky, edición Tierra Roja) y llevan
`+forky` en la versión: al pasar un equipo de trixie a forky, apt los toma
como más nuevos.

```sh
curl -fsSLO https://alvezjuliodaniel.github.io/r7de-apt/r7de-archive-keyring-forky.deb
sudo apt install ./r7de-archive-keyring-forky.deb
sudo apt update && sudo apt install r7de-full
```

## Instalar en Ubuntu 26.04 LTS

Ubuntu usa la suite `resolute`, separada de `trixie`. Los paquetes salen de
la rama `ubuntu-26.04` de r7de (armados en Ubuntu 26.04) y llevan `+ubuntu26.04` en la versión. En Ubuntu hace falta
el componente `universe` (labwc, greetd, swayidle y otros):

```sh
sudo add-apt-repository universe
curl -fsSLO https://alvezjuliodaniel.github.io/r7de-apt/r7de-archive-keyring-ubuntu26.04.deb
sudo apt install ./r7de-archive-keyring-ubuntu26.04.deb
sudo apt update && sudo apt install r7de-full
```

## Clave de firma

```
3F98 0D18 3824 87D5 4C14  2D3A 450A 32F6 4B75 68FC
R7DE Repositorio, ed25519, vence 2029-12-20 (keyring 19, clave fija de Julio)
```

Desde 0.1.77 los índices se firman con esta clave (keyring 19); la última
publicación es 0.1.85. La clave ya no cambia.

Para comprobarla: `gpg --show-keys /usr/share/keyrings/r7de-archive-keyring.gpg`.

Desde el 2026-12-21 (r7-lector 0.1.74-3 con PDFium) el repositorio se firma con esta
clave nueva (r7de-archive-keyring versión 18). Si tenías instalada una versión anterior del paquete de la clave,
`apt update` va a rechazar el repositorio: vuelva a instalarlo bajando el .deb
como en «Instalar».

Versiones: `0.1.N`, donde N es la etapa del plan que trae los cambios.

## Actualizar el repositorio

Desde ahora la clave privada vive solo en la máquina de Julio. Los paquetes
nuevos llegan a `entrante/` (apt no la mira) y se publican con lo que sigue
(cada .deb va a la suite que dice su versión; con `SUITES=resolute`,
`SUITES=forky` o `SUITES=trixie` se rearma y firma solo el índice de esa suite):

```sh
export GNUPGHOME=~/.r7de-gnupg
scripts/publicar-entrante.sh
```

Eso los pasa a `pool/`, regenera y firma los índices y hace push
(pregunta antes). `SIN_PUSH=1` arma y firma sin subir. Los .deb los deja en
`entrante/` `scripts/subir-entrante.sh` de r7de, después de
`NATIVE=1 scripts/build-deb.sh`. La guía completa, con el estado y los
pendientes, es `docs/desarrollo.md` de r7de (secciones 5, 7 y 8).

## Ramas

| Rama | Qué cambia en `publicar-entrante.sh` |
|---|---|
| `main` | suites `trixie` (alias `stable`), `resolute` y `forky`, amd64: es lo que sirve Pages |
| `forky` | suma la suite `forky` en el mismo `pool/` (paquetes `N+forky-1`) y `r7de-archive-keyring-forky.deb` |
| `arm64` | suma `binary-arm64` a la suite `trixie` |
| `ubuntu-26.04` | suma la suite `resolute` (Ubuntu 26.04 LTS) en el mismo `pool/` (paquetes `N+ubuntu26.04-1`) y `r7de-archive-keyring-ubuntu26.04.deb` |

Pages sirve `main`: las ramas solo tienen el script y el README. Para
publicar arm64, primero se lleva el script a `main` (merge de la
rama). Con el `pool/` de hoy, el script de cualquiera de las ramas deja
`dists/trixie` igual que ahora.

Sin `conf/` ni `db/` de reprepro. La privada de `3F98…68FC` vive solo en la
máquina de Julio (`~/.r7de-gnupg`, con respaldo); la de `EE0D…1441` no está
guardada.

Licencia del software: MIT (ver r7de).
