# Agent Context — oh-my-posh-theme

Custom oh-my-posh terminal prompt theme plus the Nerd Font it needs.

**Stack:** JSON (oh-my-posh)
**Owner:** Personal

> ⚠️ Full methodology ⊥ installed here yet. Template: `guarnold-hub/base-proyectos/`.
> Until then, this file + `README.md` are the whole context of this repo.

## Hard rules (non-negotiable)

- **🚫 ⊥ `git push`. EVER.** Agent commits; the user pushes.
- Branches: `main` = stable/prod · `dev` = daily work (default). ⊥ commit straight to `main`.
- **Done = all 3, actually run (⊥ assumed):** build clean · lint clean (where configured) · tests green (where they exist).
  Fails → report the real output. ⊥ `--no-verify` to dodge a hook.
- Non-trivial change → plan first. Touches DB, permissions, several files, or changes behavior → always.
- Verification agents (gap/contradiction hunting) are token-expensive → **ASK THE USER FIRST**.

## Context

- Lives in `D:/Repositorios_GitHub/tools/oh-my-posh-theme` — a container of 22 independent repos.
  The `AGENTS.md` at that root explains the whole setup.
- Owner's generic rules: `D:/Repositorios_GitHub/guarnold-hub/.claude/memory/` → start at `MEMORY.md`.
  Path ⊥ exists (other machine / external dev) → skip it, this file stands alone.
- What this project does → `README.md` here.
- Tasks, pendings, day-to-day state → **GuarNote** (the owner's own app). ⊥ invent TODOs in markdown.

## Layout & how it wires

```
guarnold-oh-my-posh.omp.json   theme (config v3)
shell/omp.ps1 · shell/omp.sh   init per shell; theme path computed from own location (⊥ hardcoded)
install.ps1 · install.sh       idempotent; write a managed block into $PROFILE / ~/.bashrc
```

- Profile holds only a pointer block `#region guarnold-oh-my-posh … #endregion`. Logic lives in `shell/`.
- Repo moved/renamed → user re-runs the installer (profile keeps an absolute path). ⊥ edit profiles by hand.
- Installers back up the target before touching it (`<file>.bak-<date>`) and have a dry run (`-WhatIf`) /
  `--bashrc FILE` / `-ProfilePath FILE` to test on a copy. **Test on a copy first, then the real one.**
- `install.sh` ⊥ writes through a symlinked `~/.bashrc` (would dirty the repo it points to).
- Keep `install.ps1`, `shell/*` ASCII-only (Windows PowerShell 5.1 reads BOM-less UTF-8 as ANSI).
- `.sh` must stay LF (`.gitattributes`); CRLF → `: command not found` in WSL.
- omp version pinned in `install.sh` (`OMP_VERSION`) to match Windows. Bump both together.
- Verify = `bash -n install.sh shell/omp.sh`, run both installers on a copy, render with
  `oh-my-posh print primary --config guarnold-oh-my-posh.omp.json`. No linter/test suite configured.

## Learnings

Learning specific to THIS repo → document it HERE, versioned with the code.
Useful in ANY project → belongs in the hub, ⊥ here.
