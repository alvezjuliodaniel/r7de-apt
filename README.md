# Repositorio apt de R7DE

Paquetes .deb de [R7DE](https://github.com/alvezjuliodaniel/r7de) para
Debian 13 (trixie), amd64 y arm64. Este repositorio guarda solo el árbol
que lee apt (`dists/`, `pool/`) y la clave pública; el código está en r7de.

| Paquete | Qué instala |
|---|---|
| `r7de-full` | todo: escritorio, aplicaciones y recomendados |
| `r7de` | escritorio (barra, menú Inicio, escritorio, panel de control) |
| `r7de-apps` | Bloc de notas, Explorador, Calculadora, Paint, Recortes y otras |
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
7E0F 1CA9 293F 3904 799E  D7A7 FD86 DA7B 8824 35EA
R7DE Repositorio, ed25519, solo firma, vence 2029-12-11
```

Para comprobarla: `gpg --show-keys /usr/share/keyrings/r7de-archive-keyring.gpg`.

Desde la 0.1.22 el repositorio se firma con esta clave nueva (la de la
0.1.0, F50C…D338, se perdió). Si ya tenías instalado `r7de-archive-keyring`
versión 1, `apt update` va a rechazar el repositorio: volvé a instalarlo
bajando el .deb como en «Instalar».

Versiones: `0.1.N`, donde N es la etapa del plan que trae los cambios.

## Actualizar el repositorio

Desde el código de r7de, con la clave privada en el llavero:

```sh
scripts/build-deb.sh && SYSROOT=... scripts/build-deb-arm64.sh
KEYVERSION=2 CLAVE=r7de-archive-keyring.asc URL=https://alvezjuliodaniel.github.io/r7de-apt scripts/build-meta.sh
REPO=/tmp/repo FIRMA=7E0F1CA9293F3904799ED7A7FD86DA7B882435EA scripts/repo-publicar.sh <los .deb>
```

Después copiar `dists/`, `pool/` y `r7de-archive-keyring.*` de `/tmp/repo` a
este repositorio (sin `conf/` ni `db/`), reemplazar el enlace
`dists/stable` por una copia de `dists/trixie` y hacer commit.

Licencia del software: MIT (ver r7de).
