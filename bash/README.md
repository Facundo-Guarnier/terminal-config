# bashrc-config

Mi `.bashrc`: alias, atajos y configuración del prompt para bash en Linux/WSL.

## Contenido

- `.bashrc` — alias (kubectl, git, navegación) y arranque del prompt.

## Uso

```bash
# Respaldar el actual y enlazar este
cp ~/.bashrc ~/.bashrc.bak
ln -sf "$(pwd)/.bashrc" ~/.bashrc
source ~/.bashrc
```

## Dependencias

Usa [oh-my-posh](https://ohmyposh.dev/) con el tema del repo
[`oh-my-posh-theme`](../oh-my-posh-theme) (fuente `FiraCodeNerdFontMono` + `guarnold-oh-my-posh.omp.json`).

El `.bashrc` ya no lleva rutas fijas al tema: busca `shell/omp.sh` de ese repo en este orden y carga el
primero que exista:

1. `$OMP_THEME_DIR` (para ponerlo en cualquier lado),
2. `~/Repositorios_GitHub/tools/oh-my-posh-theme`,
3. `/mnt/d/Repositorios_GitHub/tools/oh-my-posh-theme` (WSL con el disco D: montado),
4. `/d/Repositorios_GitHub/tools/oh-my-posh-theme` (Git Bash).

Si no lo encuentra, el prompt queda por defecto y el resto de los alias funciona igual.

> Alternativa sin symlink: si preferís mantener tu `~/.bashrc` y solo agregar el tema, corré
> `./install.sh` del repo `oh-my-posh-theme`. Con este `.bashrc` enlazado por symlink no hace falta, y de
> hecho `install.sh` se niega a escribir a través de un symlink.
