#!/usr/bin/env bash
# Instala (o desinstala) el tema oh-my-posh de este repo en bash: WSL, Linux, Git Bash.
#
#   ./install.sh                 instalar
#   ./install.sh --uninstall     sacar el bloque de ~/.bashrc
#   ./install.sh --bashrc FILE   tocar FILE en vez de ~/.bashrc (para probar)
#   ./install.sh --skip-omp      no descargar oh-my-posh si falta
#
# Idempotente: correrlo de nuevo actualiza la ruta (necesario si se mueve o renombra el repo).
# Deja en ~/.bashrc un bloque puntero que carga shell/omp.sh de ESTE repo, y antes de
# modificar el archivo hace un backup al lado (<archivo>.bak-<fecha>).

set -euo pipefail

# Version de oh-my-posh que se descarga en Linux/WSL. Es la misma que corre en Windows con este
# tema; subirla de a una vez en las dos plataformas (README -> "Versiones").
OMP_VERSION="${OMP_VERSION:-31.4.0}"

BEGIN_MARK='#region guarnold-oh-my-posh'
END_MARK='#endregion guarnold-oh-my-posh'

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC="$HOME/.bashrc"
UNINSTALL=0
SKIP_OMP=0

while [ $# -gt 0 ]; do
  case "$1" in
    --uninstall) UNINSTALL=1 ;;
    --skip-omp)  SKIP_OMP=1 ;;
    --bashrc)    shift; BASHRC="${1:?--bashrc necesita un archivo}" ;;
    -h|--help)   sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)           echo "argumento desconocido: $1" >&2; exit 2 ;;
  esac
  shift
done

step() { echo "  $*"; }

IS_WINDOWS=0
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=1 ;; esac

# --- Bloque gestionado ---------------------------------------------------------------------
managed_block() {
  printf '%s (gestionado por oh-my-posh-theme/install.sh - no editar a mano)\n' "$BEGIN_MARK"
  printf "[ -f '%s/shell/omp.sh' ] && . '%s/shell/omp.sh'\n" "$REPO" "$REPO"
  printf '%s\n' "$END_MARK"
}

# Contenido de $1 sin el bloque gestionado ni lineas viejas de init a mano.
strip_omp() {
  sed -e "/^$BEGIN_MARK/,/^$END_MARK/d" -e '/oh-my-posh init bash/d' "$1"
}

update_bashrc() {
  local file="$1" tmp
  # ~/.bashrc symlink a otro repo (p. ej. bashrc-config): escribir ahi ensuciaria ese repo.
  if [ -L "$file" ]; then
    echo "ERROR: $file es un symlink ($(readlink "$file")). No lo modifico: ese archivo ya trae su propia carga" >&2
    echo "       del tema, o usa --bashrc <archivo> para elegir otro destino." >&2
    exit 1
  fi
  tmp="$(mktemp)"
  if [ -f "$file" ]; then strip_omp "$file" > "$tmp"; fi
  if [ "$UNINSTALL" -eq 0 ]; then
    [ -s "$tmp" ] && [ -n "$(tail -c1 "$tmp")" ] && echo >> "$tmp"   # asegurar salto de linea final
    managed_block >> "$tmp"
  fi
  if [ -f "$file" ] && cmp -s "$file" "$tmp"; then
    step "sin cambios: $file"
  else
    if [ -f "$file" ]; then
      local bak="$file.bak-$(date +%Y%m%d-%H%M%S)"
      cp -p "$file" "$bak"
      step "backup: $bak"
    fi
    cat "$tmp" > "$file"
    step "$([ "$UNINSTALL" -eq 1 ] && echo 'bloque quitado' || echo 'bloque escrito'): $file"
  fi
  rm -f "$tmp"
}

echo "oh-my-posh-theme: $([ "$UNINSTALL" -eq 1 ] && echo desinstalando || echo instalando)"

if [ "$UNINSTALL" -eq 1 ]; then
  update_bashrc "$BASHRC"
  echo "Listo. Abri una terminal nueva."
  exit 0
fi

# --- Prerrequisitos ------------------------------------------------------------------------
for f in "$REPO/shell/omp.sh" "$REPO/theme/guarnold-oh-my-posh.omp.json"; do
  [ -f "$f" ] || { echo "ERROR: falta $f. Repo incompleto?" >&2; exit 1; }
done

if command -v oh-my-posh >/dev/null 2>&1 || [ -x "$HOME/.local/bin/oh-my-posh" ]; then
  step "oh-my-posh: ok"
elif [ "$SKIP_OMP" -eq 1 ]; then
  step "oh-my-posh: falta (--skip-omp)"
elif [ "$IS_WINDOWS" -eq 1 ]; then
  echo "AVISO: oh-my-posh no esta en el PATH de Git Bash. Instalarlo desde PowerShell:" >&2
  echo "       winget install JanDeDobbeleer.OhMyPosh -s winget   (o correr install.ps1)" >&2
else
  case "$(uname -m)" in
    x86_64)        arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "ERROR: arquitectura $(uname -m) sin binario conocido; instalar a mano." >&2; exit 1 ;;
  esac
  base="https://github.com/JanDeDobbeleer/oh-my-posh/releases/download/v${OMP_VERSION}"
  url="$base/posh-linux-${arch}"
  step "descargando oh-my-posh v${OMP_VERSION} (${arch}) a ~/.local/bin ..."
  mkdir -p "$HOME/.local/bin"
  tmp_bin="$HOME/.local/bin/oh-my-posh.tmp"
  if curl -fsSL "$url" -o "$tmp_bin" \
     && expected="$(curl -fsSL "$base/checksums.txt" | awk -v f="posh-linux-${arch}" '$2 == f || $2 == "*" f {print $1}')" \
     && [ -n "$expected" ] && [ "$(sha256sum "$tmp_bin" | cut -d' ' -f1)" = "$expected" ]; then
    chmod +x "$tmp_bin"
    mv "$tmp_bin" "$HOME/.local/bin/oh-my-posh"
    step "checksum sha256 verificado"
  else
    # Sin red (en WSL bridged pasa si falla el DNS) no abortamos: el bloque igual se escribe y
    # omp.sh avisa "oh-my-posh no esta instalado" hasta que el binario exista.
    rm -f "$tmp_bin"
    echo "AVISO: no pude descargar o verificar $url" >&2
    echo "       Bajalo por otro medio a ~/.local/bin/oh-my-posh (chmod +x) y no hace falta repetir esto." >&2
  fi
fi

# --- ~/.bashrc -----------------------------------------------------------------------------
update_bashrc "$BASHRC"

# Git Bash abre shells de login, que leen ~/.bash_profile o ~/.profile pero NO ~/.bashrc.
# Si no existe ninguno, crear uno que cargue ~/.bashrc (en Ubuntu/WSL ~/.profile ya lo hace).
if [ "$BASHRC" = "$HOME/.bashrc" ] && [ ! -e "$HOME/.bash_profile" ] && [ ! -e "$HOME/.profile" ]; then
  printf '# Cargar ~/.bashrc en shells de login (Git Bash)\n[ -f ~/.bashrc ] && . ~/.bashrc\n' > "$HOME/.bash_profile"
  step "creado ~/.bash_profile (carga ~/.bashrc en shells de login)"
fi

cat <<EOF

Listo. Abri una terminal nueva (o: source $BASHRC).
La fuente se configura en Windows Terminal, no aca: 'FiraCode Nerd Font Mono'.
Si algo se ve raro: README.md -> "Solucion de problemas".
EOF
