# terminal-config

Mi configuración de terminal en un solo repo: el tema de [oh-my-posh](https://ohmyposh.dev/), la Nerd Font
que necesita, el `.bashrc` con mis alias, y scripts que lo dejan funcionando en PowerShell, WSL/Linux y
Git Bash con un solo comando.

> Este repo reemplaza a dos que iban siempre juntos: `oh-my-posh-theme` (antes `Tema-oh-my-posh`) y
> `bashrc-config` (antes `Mi-bashrc`). El historial de ambos está acá.

<div align="center">
 <img src="docs/preview.png" alt="Ejemplo del prompt" style="border-radius: 15px;">
</div>

## Qué incluye

| Ruta | Para qué sirve |
|---|---|
| `theme/guarnold-oh-my-posh.omp.json` | El tema (configuración v3). |
| `fonts/FiraCodeNerdFontMono-Regular.ttf` | La fuente. Sin una Nerd Font los íconos se ven como cuadrados. |
| `shell/omp.ps1` | Arranque de oh-my-posh para PowerShell. Calcula la ruta del tema desde su propia ubicación. |
| `shell/omp.sh` | Lo mismo para bash (WSL, Linux, Git Bash). |
| `bash/.bashrc` | `.bashrc` completo: carga el tema + alias (kubectl, git, navegación). |
| `install.ps1` / `install.sh` | Instaladores para PowerShell / bash. |

## Cómo se ve el prompt

`╭─ <SO shell> <usuario> <repo> <rama> <estado git> <ruta corta>` … `<RAM usada/total GB> <hora>`
y en la línea de abajo `╰─ $`. Decisiones de diseño, pensadas para terminales chicas:

- **Repo + rama** en el segmento de git (`terminal-config  main ↑1 ~2`), y la ruta solo muestra los
  últimos 2 niveles (el repo ya está a la vista).
- **RAM solo en GB** (`27/31GB`), sin porcentaje.
- **Tiempo de ejecución solo si el comando tardó más de 500 ms**; la hora sin segundos.
- Los segmentos vacíos (venv de Python fuera de un entorno, git fuera de un repo) no ocupan lugar.
- Con un repo muy sucio el segmento de git se alarga (`~7 ~3 -5`); es la parte que más crece. Si hace falta
  más compacto: sacar `{{ .Staging.String }}` o el nombre del shell (`{{ .Shell }}`) en el tema.

## Instalación rápida

Clonar el repo en cualquier lado y correr el instalador de cada shell que uses. Son idempotentes: se
pueden correr cuantas veces haga falta.

**PowerShell (Windows)**

```powershell
.\install.ps1                      # PowerShell 7
.\install.ps1 -WindowsPowerShell   # además, Windows PowerShell 5.1 (por defecto no se toca)
.\install.ps1 -WhatIf              # muestra qué haría sin hacerlo
```

Instala `oh-my-posh` (winget) y `Terminal-Icons` si faltan, instala la fuente si no está, y deja un bloque
en tu `$PROFILE`. Antes de modificar el profile guarda un backup al lado (`...ps1.bak-<fecha>`).

**WSL / Linux / Git Bash**

```bash
./install.sh
```

En Linux/WSL descarga el binario de oh-my-posh a `~/.local/bin` (verifica el sha256 contra el publicado en la
release) si falta. En Git Bash no lo instala (usa el de Windows). Deja un bloque en `~/.bashrc` (backup
incluido) y, si hace falta, crea `~/.bash_profile` para que Git Bash cargue el `.bashrc`.

**Alternativa para bash: usar el `.bashrc` del repo completo** (con los alias) en vez de agregar un bloque
a tu `~/.bashrc`:

```bash
cp ~/.bashrc ~/.bashrc.bak
ln -sf "$(pwd)/bash/.bashrc" ~/.bashrc
```

Funciona aunque esté enlazado: encuentra `shell/omp.sh` resolviendo el symlink. Con esta opción **no** hay que
correr `install.sh` (de hecho se niega a escribir a través de un symlink).

**Un paso manual que no se puede automatizar:** en Windows Terminal, *Configuración → Valores
predeterminados → Apariencia → Tipo de fuente* → `FiraCode Nerd Font Mono`. La fuente la dibuja Windows
Terminal, así que alcanza con eso para PowerShell, WSL y Git Bash a la vez (no se instala nada de fuentes
dentro de WSL). Después, cerrar y abrir la terminal.

**Desinstalar:** `.\install.ps1 -Uninstall` / `./install.sh --uninstall`.

## Cómo funciona

```
$PROFILE  ──►  shell/omp.ps1  ──►  theme/guarnold-oh-my-posh.omp.json
~/.bashrc ──►  shell/omp.sh   ──►  theme/guarnold-oh-my-posh.omp.json
 (1 línea)      (la lógica)          (la ruta se calcula desde omp.*)
```

Cada profile solo tiene un **bloque puntero** de tres líneas, delimitado por `#region guarnold-oh-my-posh`
y `#endregion guarnold-oh-my-posh`. La lógica (buscar el ejecutable, validar que exista el tema, cargar los
extras) vive en el repo y se versiona con él. El instalador reemplaza ese bloque entero cada vez, y también
elimina el bloque viejo escrito a mano (`#-- Oh-my-posh`), así que no quedan restos duplicados.

> **Si movés o renombrás el repo, volvé a correr el instalador.** El profile guarda la ruta absoluta al
> `omp.ps1` / `omp.sh`; el instalador la actualiza. Mientras no lo hagas, la terminal abre igual y muestra un
> aviso con la causa, en vez de romperse en silencio.

Los extras que carga `omp.ps1` junto al prompt: el módulo `Terminal-Icons` (íconos en `ls`) y
`PSReadLine` con predicciones en lista (`ListView`). Fallan en silencio si no están.

## Versiones

- Probado con **oh-my-posh 31.4.0** (Windows, instalado con winget como paquete MSIX, y el mismo binario
  en WSL). `install.sh` descarga esa versión fija (variable `OMP_VERSION`, se puede sobrescribir) para que
  Windows y Linux rendericen igual. El tema es formato v3; la 31.4.0 lo lee sin migrar.
- **Para subir de versión:** en Windows, `winget upgrade` falla si cambió el tipo de instalador
  (`Se encontró una versión más reciente, pero la tecnología de instalación es diferente`): hay que
  `winget uninstall --id JanDeDobbeleer.OhMyPosh` y después `winget install --id JanDeDobbeleer.OhMyPosh -s winget`.
  Después actualizar `OMP_VERSION` en `install.sh`, correrlo, y verificar el tema con
  `oh-my-posh print primary --config theme/guarnold-oh-my-posh.omp.json`.
- PowerShell 7.x; Windows PowerShell 5.1 funciona con `-WindowsPowerShell`.

## Solución de problemas

**El prompt dice `CONFIG ERROR` o sale un prompt por defecto.**
El profile apunta a un tema que ya no existe, casi siempre porque se renombró o movió el repo. Correr
`install.ps1` / `install.sh` de nuevo. Para verificar:
`oh-my-posh print primary --config <ruta>\theme\guarnold-oh-my-posh.omp.json`.

**Cuadrados o signos `?` en lugar de íconos.**
La terminal no está usando la Nerd Font. Revisar el paso manual de arriba. En VS Code, la fuente del
terminal integrado es independiente: `terminal.integrated.fontFamily` → `FiraCode Nerd Font Mono`.

**`oh-my-posh no está instalado` al abrir la terminal.**
Windows: `winget install JanDeDobbeleer.OhMyPosh -s winget`. WSL/Linux: correr `./install.sh`.
Si `install.sh` avisa que no pudo descargar, bajar el binario `posh-linux-amd64` de la
[release](https://github.com/JanDeDobbeleer/oh-my-posh/releases) de esa versión, verificar su sha256 contra
`checksums.txt`, copiarlo a `~/.local/bin/oh-my-posh` y darle `chmod +x`.

**En WSL la descarga falla con `Could not resolve host`.**
No es de este repo: la distro no tiene red (con WSL en modo *bridged* es un problema conocido de DNS o del
switch de Hyper-V; está documentado en el hub, nota `entorno_wsl_bridged.md`). Usar el paso manual de arriba
para el binario.

**`install.sh` se niega a tocar `~/.bashrc` porque es un symlink.**
Es a propósito: escribir a través del symlink modificaría el archivo del repo al que apunta. Si el symlink
apunta a `bash/.bashrc` ya trae la carga del tema; si no, usar `--bashrc <archivo>`.

**Git Bash no muestra el tema.**
Windows Terminal puede tener un perfil que arranca bash con `--init-file ...`, que **saltea `~/.bashrc`**.
Usar el perfil "Git Bash" que Windows Terminal genera solo (sin esa opción).

**Abrir la terminal tarda más de 1 segundo.**
Medido en esta máquina (PowerShell 7, mediana de 5 corridas): pwsh pelado ≈ 240 ms; el profile completo ≈
1,5 s. De ese exceso, oh-my-posh pesa ≈ 150 ms con el proceso ya caliente (arranque del exe ≈ 55 ms +
generar el script ≈ 70 ms; cachear el script **no ayuda**, se midió: da lo mismo). El resto son módulos
que se cargan al inicio y que no son de este repo: `Terminal-Icons` ≈ 430 ms, `Microsoft.WinGet.CommandNotFound`
≈ 460 ms, perfil de Chocolatey ≈ 290 ms. Si el arranque molesta, ahí hay ganancia (comentar el que no uses).
Renderizar el prompt en sí cuesta ≈ 65 ms (el segmento de git, ≈ 50 ms, es el más caro).

## Editar el tema

El tema es JSON: los **bloques** son las áreas donde aparecen los segmentos (alineados a izquierda o
derecha, o en una línea nueva), y los **segmentos** son la información (usuario, ruta, rama de git, hora,
RAM...). Documentación de referencia: <https://ohmyposh.dev/docs/configuration/overview>. Para probar un
cambio sin abrir otra terminal:

```powershell
oh-my-posh print primary --shell pwsh --config .\theme\guarnold-oh-my-posh.omp.json
oh-my-posh print primary --shell pwsh --config .\theme\guarnold-oh-my-posh.omp.json --terminal-width 60
```

(La segunda simula una terminal angosta.) El archivo viejo `.omp.json.bak` (formato v2) se eliminó: está en
el historial de git.

## Historial y nombres

Este repo se llamó antes `Tema-oh-my-posh` / `oh-my-posh-theme` y absorbió a `Mi-bashrc` / `bashrc-config`
(con `git subtree`, el historial de ese repo quedó bajo `bash/`). Los links viejos de GitHub del primero
redirigen solos.
