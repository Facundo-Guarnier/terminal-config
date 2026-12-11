# Agent Context — terminal-config

Owner's terminal setup in one repo: oh-my-posh theme + Nerd Font + `.bashrc` + per-shell installers
(PowerShell, WSL/Linux, Git Bash). Merged from the old `oh-my-posh-theme` and `bashrc-config` repos
(`bash/` keeps the latter's history via `git subtree`).

**Stack:** JSON (oh-my-posh), PowerShell, Bash
**Owner:** Personal

> ⚠️ Full methodology ⊥ installed here yet. Template: `guarnold-hub/base-proyectos/`.
> Until then, this file + `README.md` are the whole context of this repo.

## Hard rules (non-negotiable)

- **⊥ `git push` to `main`.** To `dev` only if the owner asks. The owner pushes on their own: ⊥ remind them; `git fetch` before claiming ahead/behind.
- El PR de `dev` a `main` se abre solo cuando el owner pide el merge y lo siguiente es mergearlo. Un PR abierto corre GitHub Actions en cada push a `dev` y los minutos son limitados: un PR que queda esperando los gasta sin motivo. No se abre «para ir adelantando» ni «para que quede listo».
- Branches: `main` = stable/prod · `dev` = daily work (default). ⊥ commit straight to `main`.
- **Done = all 3, actually run (⊥ assumed):** build clean · lint clean (where configured) · tests green (where they exist).
  Fails → report the real output. ⊥ `--no-verify` to dodge a hook.
- Non-trivial change → plan first. Touches DB, permissions, several files, or changes behavior → always.
- Verification agents (gap/contradiction hunting) are token-expensive → normal review: just run it. **Ask the owner only before a big or costly sweep** (many agents, Ultracode, a large workflow).
- Autonomy: finish until it's right; ⊥ "shall I continue?", ⊥ asking permission for the basics; ask only real decisions.

## Context

- Lives in `D:/Repositorios_GitHub/tools/terminal-config` — a container of independent repos.
  The `AGENTS.md` at that root explains the whole setup.
- Owner's generic rules: `D:/Repositorios_GitHub/guarnold-hub/.claude/memory/` → start at `MEMORY.md`.
  Path ⊥ exists (other machine / external dev) → skip it, this file stands alone.
- What this project does → `README.md` here.

## Layout & how it wires

```
theme/guarnold-oh-my-posh.omp.json   theme (config v3)
fonts/ · docs/preview.png            Nerd Font · README image
shell/omp.ps1 · shell/omp.sh         init per shell; theme path computed from own location (⊥ hardcoded)
bash/.bashrc                         full bashrc (aliases + loads ../shell/omp.sh via readlink -f)
install.ps1 · install.sh             idempotent; write a managed block into $PROFILE / ~/.bashrc
```

- Profile holds only a pointer block `#region guarnold-oh-my-posh … #endregion`. Logic lives in `shell/`.
- Repo moved/renamed → user re-runs the installer (profile keeps an absolute path). ⊥ edit profiles by hand.
- Installers back up the target before touching it (`<file>.bak-<date>`) and have a dry run (`-WhatIf`) /
  `--bashrc FILE` / `-ProfilePath FILE` to test on a copy. **Test on a copy first, then the real one.**
- `install.sh` ⊥ writes through a symlinked `~/.bashrc` (would dirty the repo it points to).
- Keep `install.ps1`, `shell/*` ASCII-only (Windows PowerShell 5.1 reads BOM-less UTF-8 as ANSI).
- `.sh` and `.bashrc` must stay LF (`.gitattributes`); CRLF breaks bash ("carriage return: command not found") in WSL.
- omp version pinned in `install.sh` (`OMP_VERSION`) to match Windows. Bump both together
  (Windows MSIX upgrade = `winget uninstall` + `install`; see README → Versiones).
- Edit JSON/scripts with the Edit tool, ⊥ python/bash heredocs (they eat backslashes and inject CR bytes).
- Verify = `bash -n install.sh shell/omp.sh bash/.bashrc`, run both installers on a copy, render with
  `oh-my-posh print primary --config theme/guarnold-oh-my-posh.omp.json [--terminal-width N]`.
  No linter/test suite configured.

## Tareas → GuarNote

Proyecto en GuarNote: «Terminal Config»
`project_id`: `f9952e72-df1a-4de4-bc50-5c0b645a46b8`

Las tareas, los pendientes y su estado viven en GuarNote y se leen y escriben con su MCP (`mcp__guarnote__*`). No se crean `TODO.md` de pendientes ni archivos en `.agents/tasks/` (los que haya son historial de solo lectura).

Cómo se usa:
1. El `project_id` de arriba se pasa en **cada** llamada (`list_tasks`, `get_task`, `create_task`, `update_task`, `add_task_comment`). El token cubre toda la cuenta: sin `project_id` la llamada falla. Si el id no sirve, `list_projects` y buscar el título exacto.
2. Los estados son `planning`, `todo`, `doing`, `qa`, `done` y `canceled`. `in_progress`, `partial` y `blocked` no son estados: son el prefijo del comentario que se agrega en cada transición.
3. El número lo asigna la base. `#2026-0123` es `task_number: 123`.

Quién carga: la sesión principal. Un subagente no carga tareas por su cuenta: devuelve los pendientes en su informe. Solo lo hace si el pedido se lo indica y trae el `project_id`.

Si el MCP no responde: anotar en `.borrador-guarnote.md` (excluido en `.git/info/exclude`), seguir trabajando y avisar al owner. Cuando vuelve, se cargan las tareas y se borra el archivo.

Al cerrar un trabajo, los pendientes importantes se cargan con `create_task` sin preguntar y se avisan los números.

Formato, estados y flujo completos: `docs/guides/tareas-en-guarnote.md` (si el repo no la tiene, está en `base-proyectos/docs/guides/` del hub).

## Memoria

Qué no va a `learnings.md`: datos de la máquina o de una herramienta (alias, variables de entorno, PATH, un puerto ocupado por otra sesión) ni parches para un script roto que viene de la plantilla. Eso vale para todos los repos: se arregla en la herramienta, o se anota como comentario en la tarea de GuarNote que lo arregla. Acá va solo lo que es cierto de este repo.

## Learnings

Learning specific to THIS repo → document it HERE, versioned with the code.
Useful in ANY project → belongs in the hub, ⊥ here.
