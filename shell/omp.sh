# Init de oh-my-posh para bash (WSL, Linux, Git Bash). Se carga con `source` desde ~/.bashrc:
#     source '/ruta/a/oh-my-posh-theme/shell/omp.sh'
# El instalador (install.sh) deja esa linea; la ruta del tema se calcula desde ESTE archivo,
# asi que mover o renombrar el repo solo obliga a volver a correr install.sh.

# Solo shells interactivos: un script o `bash -c` no necesita prompt.
case $- in *i*) ;; *) return 0 ;; esac

_omp_theme="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/theme/guarnold-oh-my-posh.omp.json"

_omp_bin="$(command -v oh-my-posh 2>/dev/null)"
[ -z "$_omp_bin" ] && [ -x "$HOME/.local/bin/oh-my-posh" ] && _omp_bin="$HOME/.local/bin/oh-my-posh"

if [ -z "$_omp_bin" ]; then
  echo "oh-my-posh no esta instalado: correr install.sh del repo (o winget en Git Bash)" >&2
elif [ ! -f "$_omp_theme" ]; then
  echo "oh-my-posh: no existe el tema '$_omp_theme'. Volve a correr install.sh del repo." >&2
else
  eval "$("$_omp_bin" init bash --config "$_omp_theme")"
fi

unset _omp_theme _omp_bin
