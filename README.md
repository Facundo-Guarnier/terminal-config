# oh-my-posh-theme

Mi tema personalizado para [oh-my-posh](https://ohmyposh.dev/), con la fuente Nerd Font que necesita y
scripts que lo dejan funcionando en PowerShell, WSL/Linux y Git Bash con un solo comando.

<div align="center">
 <img src="ejemplo2.png" alt="Ejemplo del prompt" style="border-radius: 15px;">
</div>

## Qué incluye

| Archivo | Para qué sirve |
|---|---|
| `guarnold-oh-my-posh.omp.json` | El tema (formato de configuración v3). |
| `FiraCodeNerdFontMono-Regular.ttf` | La fuente. Sin una Nerd Font los íconos se ven como cuadrados. |
| `shell/omp.ps1` | Arranque de oh-my-posh para PowerShell. Calcula la ruta del tema desde su propia ubicación. |
| `shell/omp.sh` | Lo mismo para bash (WSL, Linux, Git Bash). |
| `install.ps1` | Instalador para Windows / PowerShell. |
| `install.sh` | Instalador para bash. |

## Instalación rápida

Clonar el repo en cualquier lado y correr el instalador de cada shell que uses. Son idempotentes: se
pueden correr cuantas veces haga falta.

**PowerShell (Windows)**

```powershell
.\install.ps1                  # PowerShell 7
.\install.ps1 -WindowsPowerShell   # además, Windows PowerShell 5.1 (por defecto no se toca)
.\install.ps1 -WhatIf          # muestra qué haría sin hacerlo
```

Instala `oh-my-posh` (winget) y `Terminal-Icons` si faltan, instala la fuente si no está, y deja un bloque
en tu `$PROFILE`. Antes de modificar el profile guarda un backup al lado (`...ps1.bak-<fecha>`).

**WSL / Linux / Git Bash**

```bash
./install.sh
```

En Linux/WSL descarga el binario de oh-my-posh a `~/.local/bin` si falta. En Git Bash no lo instala (usa el
de Windows). Deja un bloque en `~/.bashrc` (backup incluido) y, si hace falta, crea `~/.bash_profile` para que
Git Bash cargue el `.bashrc`.

**Un paso manual que no se puede automatizar:** en Windows Terminal, *Configuración → Valores
predeterminados → Apariencia → Tipo de fuente* → `FiraCode Nerd Font Mono`. La fuente la dibuja Windows
Terminal, así que alcanza con eso para PowerShell, WSL y Git Bash a la vez (no se instala nada de fuentes
dentro de WSL). Después, cerrar y abrir la terminal.

**Desinstalar:** `.\install.ps1 -Uninstall` / `./install.sh --uninstall`.

## Cómo funciona

```
$PROFILE  ──►  shell/omp.ps1  ──►  guarnold-oh-my-posh.omp.json
~/.bashrc ──►  shell/omp.sh   ──►  guarnold-oh-my-posh.omp.json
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

- Probado con **oh-my-posh 24.8.0** (Windows, instalado con winget, y el mismo binario en WSL).
  `install.sh` descarga esa versión fija (variable `OMP_VERSION`, se puede sobrescribir) para que
  Windows y Linux rendericen igual. El tema es formato v3.
- Existen versiones más nuevas de oh-my-posh. Subir de versión conviene hacerlo en las dos plataformas a la
  vez y verificando el tema con `oh-my-posh print primary --config guarnold-oh-my-posh.omp.json`.
- PowerShell 7.x; Windows PowerShell 5.1 funciona con `-WindowsPowerShell`.

## Solución de problemas

**El prompt dice `CONFIG ERROR` o sale un prompt por defecto.**
El profile apunta a un tema que ya no existe, casi siempre porque se renombró o movió el repo (pasó cuando
`Tema-oh-my-posh` pasó a `oh-my-posh-theme`). Correr `install.ps1` / `install.sh` de nuevo. Para verificar:
`oh-my-posh print primary --config <ruta>\guarnold-oh-my-posh.omp.json`.

**Cuadrados o signos `?` en lugar de íconos.**
La terminal no está usando la Nerd Font. Revisar el paso manual de arriba. En VS Code, la fuente del
terminal integrado es independiente: `terminal.integrated.fontFamily` → `FiraCode Nerd Font Mono`.

**`oh-my-posh no está instalado` al abrir la terminal.**
Windows: `winget install JanDeDobbeleer.OhMyPosh -s winget`. WSL/Linux: correr `./install.sh`.
Si `install.sh` avisa que no pudo descargar, bajar el binario `posh-linux-amd64` de la
[release](https://github.com/JanDeDobbeleer/oh-my-posh/releases) de esa versión, copiarlo a
`~/.local/bin/oh-my-posh` y darle `chmod +x`.

**En WSL la descarga falla con `Could not resolve host`.**
No es del tema: la distro no tiene red. Con WSL en modo *bridged* es un problema conocido (DNS o switch de
Hyper-V); está documentado en el hub, nota `entorno_wsl_bridged.md`. Mientras tanto, usar el paso manual de
arriba para el binario.

**El `.bashrc` es un symlink y `install.sh` se niega a tocarlo.**
Es a propósito: escribir a través del symlink modificaría el repo al que apunta. Ese archivo (p. ej. el de
`bashrc-config`) tiene que traer su propia carga del tema, o usá `--bashrc <archivo>`.

**Git Bash no muestra el tema.**
Windows Terminal puede tener un perfil que arranca bash con `--init-file ...`, que **saltea `~/.bashrc`**.
Usar el perfil "Git Bash" que Windows Terminal genera solo (sin esa opción).

**Abrir la terminal tarda más de 1 segundo.**
Medido en esta máquina (PowerShell 7, mediana de 5 corridas): pwsh pelado ≈ 240 ms; el profile completo ≈
1,5 s. Reparto aproximado del exceso: init de oh-my-posh ≈ 390 ms, `Terminal-Icons` ≈ 470 ms, módulo
`Microsoft.WinGet.CommandNotFound` ≈ 455 ms, perfil de Chocolatey ≈ 280 ms. Los tres últimos son
módulos que se cargan al inicio; si el arranque molesta, ahí hay ganancia (comentar el que no uses).

## Editar el tema

El tema es JSON: los **bloques** son las áreas donde aparecen los segmentos (alineados a izquierda o
derecha, o en una línea nueva), y los **segmentos** son la información (usuario, ruta, rama de git, hora,
RAM...). Documentación de referencia: <https://ohmyposh.dev/docs/configuration/overview>. Para probar un
cambio sin abrir otra terminal:

```powershell
oh-my-posh print primary --shell pwsh --config .\guarnold-oh-my-posh.omp.json
```

El archivo viejo `guarnold-oh-my-posh.omp.json.bak` (formato v2) se eliminó: está en el historial de git.

## Nombres

La carpeta local es `oh-my-posh-theme`, pero el repo en GitHub todavía se llama `Tema-oh-my-posh` (el
remoto `origin` apunta al nombre anterior `oh-my-posh`, que GitHub redirige). Ver `NOMENCLATURA.md` en
`guarnold-hub`.
