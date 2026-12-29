# Contexto del agente — terminal-config

Setup de terminal del owner en un solo repo: tema oh-my-posh + Nerd Font + `.bashrc` + instaladores por shell
(PowerShell, WSL/Linux, Git Bash). Fusión de los viejos `oh-my-posh-theme` y `bashrc-config`
(`bash/` conserva el historial de este último vía `git subtree`).

**Stack:** JSON (oh-my-posh), PowerShell, Bash
**Dueño:** personal

> Del flujo de la plantilla (`guarnold-hub/base-proyectos/`) están instalados el bloque común y las skills; el resto (`SPEC.md`, `plans/`) todavía no. Este archivo y `README.md` son el contexto del repo.

## Antes de empezar

Leer `.agents/memory/learnings.md`: aprendizajes de sesiones anteriores de este repo (único lugar; no se duplican acá).

<!-- flujo-comun:inicio -->
## Flujo de trabajo común

Este bloque es idéntico en todos los repos del owner: se copia literal desde la plantilla del hub y `tools/verificar-agentes.mjs` lo compara. Lo propio de cada proyecto va fuera de él.

### Git

- Los commits van en `dev`, con staging explícito (`git add <archivo>`, nunca `git add -A` ni `git add .`) y solo cuando la tarea está completa y verificada.
- `main` es producción: entra solo por PR desde `dev`, con todos los tests en verde, y el merge lo autoriza el owner para ese PR puntual. Nunca un commit ni un push directo a `main`, ni un merge con algo en rojo, salteado o sin correr. Si una protección traba, se arregla la causa: no se afloja.
- Con la tarea completa y verificada, el agente commitea y pushea a `dev` (o a la rama de trabajo que corresponda) sin esperar que se lo pidan; nunca a `main`.
- El PR se abre solo cuando el owner pide el merge y lo siguiente es mergearlo: no se abre «para ir adelantando».
- Un push a `dev` no corre nada en GitHub Actions: los minutos son limitados y ningún workflow se dispara con un push a una rama que no sea `main`. El CI corre en el PR a `main`, y cada push con el PR abierto lo repite entero. Por eso todo se prueba en la PC antes de abrirlo, y las correcciones se juntan en un solo push.
- Antes de commitear se verifica en qué rama está el checkout, y antes de afirmar que un repo está al día o atrasado se hace `git fetch`.
- Nunca `--no-verify` para esquivar un hook.

### Supabase

- **Producción** se lee por el MCP de solo lectura y un agente nunca escribe en ella: los cambios llegan por el despliegue (CI al mergear a `main`).
- **Desarrollo y tests** corren contra la base local, en el Docker del server, con `supa <cmd>` (mismos argumentos que `supabase`; usarlo no requiere permiso).
- Nunca `supabase start`, `npx supabase <cmd>`, `docker exec` local ni Docker Desktop. En CI sí se usa `supabase`: ahí Docker es el del runner.
- Si el repo todavía no tiene el MCP configurado, no se toca prod y las migraciones quedan como archivo.

### Tareas

- Las tareas viven en GuarNote, por el MCP `guarnote`, con el `project_id` del repo en cada llamada (sección «Tareas → GuarNote»). Las carga la sesión principal; un subagente devuelve los pendientes en su informe.
- Si el MCP falla, se anota en `.borrador-guarnote.md`, se sigue trabajando y se avisa al owner.

### Estilo de trabajo

- Se termina el trabajo sin pedir permiso para lo básico: nada de «¿sigo?».
- Las decisiones reales se le preguntan al owner como opción múltiple en el chat, con la opción recomendada primero.
- Se cuestiona el pedido antes de ejecutarlo cuando hay un problema, una contradicción con lo ya decidido o una alternativa claramente mejor.
- Plan primero para todo cambio no trivial: toca la base, permisos, varios archivos o cambia comportamiento.
- Se reportan salidas reales de lo ejecutado, nunca «debería andar».

### Listo

Una tarea está lista cuando compila, el lint pasa (donde esté configurado) y los tests pasan (donde existan), los tres ejecutados de verdad. Si algo falla, se reporta la salida real.

### Diseño

Cada app tiene su propio diseño, definido en `docs/diseno.md` del repo. No se impone uno común ni se toca la estética sin que el owner lo pida.
<!-- flujo-comun:fin -->

Detalle de la forma de trabajo, en el hub (repo hermano `guarnold-hub`; si no está en esta máquina, alcanzan las reglas de este archivo): `guarnold-hub/base-proyectos/docs/reglas-de-trabajo.md`, `guarnold-hub/base-proyectos/docs/guides/tareas-en-guarnote.md`, `guarnold-hub/base-proyectos/docs/principles/trabajo-con-varios-agentes.md` y `guarnold-hub/docs/docker-en-el-server.md`.

## Reglas duras

- **Agentes de verificación** (buscar huecos o contradicciones): una revisión normal se lanza sin preguntar; preguntar al owner solo antes de un barrido grande o caro (muchos agentes, Ultracode, workflow grande).

## Idioma

Todo lo propio del repo, en español.

## Contexto

- Vive en `D:/Repositorios_GitHub/tools/terminal-config`, dentro de un contenedor de repos independientes; el `AGENTS.md` de esa raíz explica el conjunto.
- Reglas genéricas del owner: `guarnold-hub/.claude/memory/MEMORY.md` (índice; se abre solo el tema que la tarea necesita). Si el hub no está en esta máquina, este archivo alcanza solo.
- Qué hace el proyecto: `README.md`.

## Estructura y cómo se conecta

```
theme/guarnold-oh-my-posh.omp.json   tema (config v3)
fonts/ · docs/preview.png            Nerd Font · imagen del README
shell/omp.ps1 · shell/omp.sh         init por shell; la ruta del tema se calcula desde su ubicación (no está hardcodeada)
bash/.bashrc                         bashrc completo (aliases + carga ../shell/omp.sh con readlink -f)
install.ps1 · install.sh             idempotentes; escriben un bloque administrado en $PROFILE / ~/.bashrc
```

- El profile solo guarda un bloque puntero `#region guarnold-oh-my-posh … #endregion`. La lógica vive en `shell/`.
- Si el repo se mueve o renombra, se vuelve a correr el instalador (el profile guarda una ruta absoluta). No se editan los profiles a mano.
- Los instaladores hacen backup del destino antes de tocarlo (`<archivo>.bak-<fecha>`) y tienen simulacro (`-WhatIf`) /
  `--bashrc ARCHIVO` / `-ProfilePath ARCHIVO` para probar sobre una copia. **Probar primero en una copia, después en el real.**
- `install.sh` no escribe a través de un `~/.bashrc` que sea symlink (ensuciaría el repo al que apunta).
- `install.ps1` y `shell/*` solo en ASCII (Windows PowerShell 5.1 lee UTF-8 sin BOM como ANSI).
- `.sh` y `.bashrc` se quedan en LF (`.gitattributes`); CRLF rompe bash en WSL («carriage return: command not found»).
- La versión de omp está fijada en `install.sh` (`OMP_VERSION`) para coincidir con Windows. Se suben las dos juntas
  (actualizar el MSIX de Windows = `winget uninstall` + `install`; ver README → Versiones).
- JSON y scripts se editan con la herramienta Edit, no con heredocs de python/bash (se comen las barras invertidas y meten bytes CR).
- Verificar = `bash -n install.sh shell/omp.sh bash/.bashrc`, correr ambos instaladores sobre una copia y renderizar con
  `oh-my-posh print primary --config theme/guarnold-oh-my-posh.omp.json [--terminal-width N]`.
  No hay linter ni tests configurados.
- El PR a `main` (`.github/workflows/pr-main.yml`) corre gitleaks, `bash -n`, el parser de PowerShell sobre los `.ps1`, el JSON del tema e `install.sh` sobre un HOME temporal; `install.ps1` y el renderizado se prueban en la PC. Un push a `dev` no corre nada.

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

Formato, estados y flujo completos: `guarnold-hub/base-proyectos/docs/guides/tareas-en-guarnote.md` (solo en el hub).

## Memoria

- **Inicio**: leer `.agents/memory/learnings.md`. **Cierre**: guardar por cuenta propia lo que cumple la regla (cierto solo en este repo; no datos de la máquina ni parches de configuración, que van en la configuración) como una línea `- [AAAA-MM-DD] contexto: aprendizaje`, y avisar en una línea qué se guardó. No se pregunta.
- Qué no va a `learnings.md`: datos de la máquina o de una herramienta (alias, variables de entorno, PATH, un puerto ocupado por otra sesión) ni parches para un script roto que viene de la plantilla. Eso vale para todos los repos: se arregla en la herramienta, o se anota como comentario en la tarea de GuarNote que lo arregla. Acá va solo lo que es cierto de este repo.
- Lo útil en cualquier proyecto va al hub.
