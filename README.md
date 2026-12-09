# terameg-sdd-harness-toolkit

Harness de desarrollo con IA (SDD: Spec-Driven Development) común para todos
los proyectos de la organización.

## Qué hay aquí

| Archivo / carpeta | Para quién | Contenido |
|---|---|---|
| [`MARCO-DE-TRABAJO.md`](MARCO-DE-TRABAJO.md) | Equipo (español) | Cómo trabajamos con IA, quién decide qué, carriles, política de tests y cierre |
| [`INSTALL.md`](INSTALL.md) | Claude (inglés) | Pasos para instalar o actualizar el harness en un proyecto |
| [`agents/`](agents) | Claude (inglés) | Subagentes: researcher, spec-writer, test-advisor, tester, implementer, reviewer |
| [`templates/`](templates) | Claude (inglés) | Archivos que se copian al proyecto: `CLAUDE.md`, docs, `init.sh`, hooks, plantilla de PR, Husky y commitlint |

## Instalar en un proyecto

Dentro del proyecto, pídele a Claude:

> Instala el harness de https://github.com/terameg/terameg-sdd-harness-toolkit siguiendo su INSTALL.md

Claude adapta las plantillas al proyecto, te muestra los cambios y espera tu
aprobación antes de hacer commit. Para actualizar, el mismo procedimiento.

## Usar

Empieza el prompt con `harness:` y describe el trabajo. Claude propone un
carril (`feat`, `fix`, `refactor`…) y sigue las etapas del
[marco de trabajo](MARCO-DE-TRABAJO.md).

## Mantenimiento

Solo el admin modifica este repo.
