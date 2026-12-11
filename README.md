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
F50C D8C4 81ED C209 C642  AA71 E75A 1013 A20B D338
R7DE Repositorio (GitHub), ed25519, solo firma, vence 2029-12-10
```

Para comprobarla: `gpg --show-keys /usr/share/keyrings/r7de-archive-keyring.gpg`.

## Actualizar el repositorio

Desde el código de r7de, con la clave privada en el llavero:

```sh
scripts/build-deb.sh && SYSROOT=... scripts/build-deb-arm64.sh
CLAVE=r7de-archive-keyring.asc URL=https://alvezjuliodaniel.github.io/r7de-apt scripts/build-meta.sh
REPO=/tmp/repo FIRMA=F50CD8C481EDC209C642AA71E75A1013A20BD338 scripts/repo-publicar.sh <los .deb>
```

Después copiar `dists/`, `pool/` y `r7de-archive-keyring.*` de `/tmp/repo` a
este repositorio (sin `conf/` ni `db/`), reemplazar el enlace
`dists/stable` por una copia de `dists/trixie` y hacer commit.

Licencia del software: MIT (ver r7de).
