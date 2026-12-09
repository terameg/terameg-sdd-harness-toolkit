# Marco de trabajo de desarrollo con IA

> Guía para todo el equipo de desarrollo y para quien se integre después.
> Aplica a todos los proyectos de la organización. Solo el admin la modifica.
> Repo: `terameg-sdd-harness-toolkit`

## 1. Principios

1. **La IA impulsa el trabajo, pero no decide por nosotros.** Se le delega la generación de código. Las decisiones de negocio y las técnicas son del desarrollador.
2. **Probar, no afirmar.** Nada está terminado sin tests en verde y sin prueba manual del desarrollador.
3. **Un test nunca se modifica para que pase.** Si falla, se entiende por qué antes de tocar nada.
4. **Tests que prueban el producto, no la herramienta.** Se priorizan los que usan datos reales del flujo (peticiones, base de datos, permisos). No se escriben tests que solo prueban el mock o texto estático.
5. **El harness define qué se entrega y sus límites, no cómo piensa la IA.** Se dan contratos y criterios de "terminado", no instrucciones paso a paso de qué leer.

## 2. Quién decide qué

| Situación | Decide | Rol de la IA |
|---|---|---|
| Procesos o flujos internos de la empresa | Desarrollador | Puede ejecutarlos, pero confirma cada acción antes de tomarla. |
| Arquitectura, librerías, modelo de datos | Desarrollador | Propone cuando convenga; el desarrollador confirma. |
| Hueco en la spec que no es de código (regla de negocio, alcance, comportamiento) | Desarrollador | Se detiene y pregunta. |
| Problema de código (cómo implementar algo ya definido) | IA | Lo resuelve sola. |
| Carril de trabajo | Desarrollador | Lo propone a partir de la descripción del prompt. |
| Contenido de la spec | Desarrollador | La redacta a partir de una entrevista; el mismo desarrollador la aprueba. |
| Qué tests se escriben | Desarrollador | Recomienda; el desarrollador elige. |
| Cambiar un test que falla | Desarrollador | Propone el cambio con su justificación. |
| Push y PR | Desarrollador | Solo los hace cuando el desarrollador lo pide. |
| Cerrar la feature | Desarrollador | Pide autorización. |

## 3. Flujo de trabajo

### 3.1 Cómo se activa

El flujo se activa siempre con un prompt que empieza con `harness:` seguido de la descripción del trabajo. Con esa descripción, la IA propone un carril y el desarrollador lo confirma.

### 3.2 Carriles

El carril es el tipo de commit de conventional commits, el mismo que valida commitlint y que define la versión con release-it.

| Carril | Cuándo | Etapas |
|---|---|---|
| `feat` | Funcionalidad nueva | Flujo completo (3.3) |
| `fix` | Corregir un bug | Entrevista corta (cómo reproducirlo y qué se esperaba), spec corta, aprobación, **test que reproduce el bug**, implementación, revisión, prueba manual |
| `refactor` / `perf` | Sin cambio de comportamiento | Spec corta, aprobación, implementación, revisión. **Los tests existentes deben seguir en verde sin modificarse.** |
| `test` | Solo agregar o mejorar tests | Escenarios del desarrollador, recomendación, implementación, revisión |
| `ci` / `build` | Pipelines y deploy | Spec y aprobación obligatorias, implementación, revisión |
| `docs` / `style` / `chore` | Documentación, formato, mantenimiento | Sin spec ni tests nuevos; solo `./init.sh` en verde |

### 3.3 Flujo completo (`feat`)

| # | Etapa | Qué hace la IA | Qué hace el desarrollador |
|---|---|---|---|
| 1 | Verificación del entorno | Corre `./init.sh`; si falla, se detiene | — |
| 2 | Carril | Propone el carril | Confirma |
| 3 | Entrevista | Pregunta lo que sea ambiguo del negocio | Responde y **escribe sus escenarios de prueba mínimos en lenguaje natural** |
| 4 | Investigación | Revisa el código relacionado | — |
| 5 | Spec | Redacta la spec | — |
| 6 | **Aprobación de la spec** | Espera; no toca código | Aprueba la spec |
| 7 | Recomendación de tests | Escribe una recomendación general en su propio archivo | — |
| 8 | **Aprobación de tests** | Espera | Elige qué tests recomendados se agregan |
| 9 | Plan de pruebas | Convierte los escenarios aprobados en un plan de tests | — |
| 10 | Implementación | Escribe el código y los tests | — |
| 11 | Revisión | Verifica build, tests, spec **y la política de tests** | — |
| 12 | Prueba manual | — | Prueba el módulo y avisa |
| 13 | Commit | El orquestador commitea al final, con formato conventional commit | — |
| 14 | Push y PR | Solo si el desarrollador lo pide; el PR va hacia `dev` con el checklist | Lo pide |
| 15 | Cierre | Pide autorización | Autoriza |

## 4. Política de tests

Aplica **dentro y fuera del harness**. Cuando se trabaja sin `harness:`, los tests se documentan como mínimo en `docs/test_<slug>.md`, para mantener la integridad de las tareas.

### 4.1 Escenarios del desarrollador

- En la entrevista, el desarrollador describe en lenguaje natural los escenarios mínimos que sabe que pueden ocurrir. Ejemplo: *"si el cliente no tiene facturas, la lista viene vacía"*.
- La IA escribe el código de esos tests. El desarrollador no tiene que programarlos.

### 4.2 Recomendación de la IA

- Se hace después de aprobar la spec, en su propio archivo: `docs/test-recommendation_<slug>.md`. El desarrollador la aprueba aparte.
- La IA investiga **solo con el código y la spec**.
- Entrega **una respuesta general**, no una por una, con:
  - los escenarios que faltan;
  - el tipo de test que recomienda para cada uno (unitario, integración, e2e…), según el proyecto y la feature.
- Son **propuestas**: el desarrollador elige cuáles se agregan.
- Para analizar mejor, la IA puede pedir al desarrollador que pegue resultados reales (respuestas del API, resultados de consultas).
- **Datos reales o sensibles:** la IA nunca los usa ni los pide sin consultar antes al desarrollador.

### 4.3 Qué priorizar y qué evitar

| ✅ Priorizar | ❌ Evitar |
|---|---|
| Permisos por rol | Tests que solo prueban el mock |
| Flujos completos con datos del API | Verificar que existe un elemento con texto estático |
| Datos que vienen de peticiones o de la base de datos | |

Los tests de poco valor que ya existen no se tocan; solo se dejan de crear.

### 4.4 Escenarios descubiertos después del MVP

Si el desarrollador encuentra casos nuevos mientras prueba, los describe y la IA:

- **amplía la spec** si el caso pertenece a la misma feature;
- **le avisa que merece su propia feature** si no es específico de ella, y la registra como feature nueva.

### 4.5 Prueba manual y checklist

- Antes de subir los cambios, el desarrollador prueba el módulo manualmente.
- El checklist vive en la **plantilla de PR de GitHub**.
- Lo marca el desarrollador, o la IA cuando el desarrollador le confirma que ya probó.

## 5. Cuando algo falla

| Tipo de falla | Qué pasa |
|---|---|
| **Test existente que se rompe** | La IA **se detiene siempre**, en cualquier momento, y explica por qué falló y cómo solucionarlo. El desarrollador decide. |
| **Test nuevo**, mientras el Implementer trabaja | Es parte de implementar: la IA ajusta **su código**, nunca el test. |
| **Test nuevo**, después de que el Implementer reporta que terminó | La IA **se detiene** y explica. El desarrollador decide. |
| Test que parece estar mal | La IA puede proponer el cambio con justificación; **solo se aplica con aprobación**. |
| Test intermitente (flaky) | Primero se analiza la causa; no se reintenta a ciegas. |
| Build, lint, validación de esquema o criterio no cumplido | Ciclo automático Reviewer → Implementer, **máximo 3 reintentos**. |

## 6. Git: ramas, commits y PR

- **Flujo de ramas:**
  - `dev`: aquí se mergean los cambios de los desarrolladores.
  - `main`: el servidor de pruebas, con un GitHub Action al hacer push.
  - `prod`: el servidor de producción.
- **Ramas de trabajo:** `<tipo>/<nombre>`, por ejemplo `feat/estado-resultados` o `fix/nombres-workflow`.
- **Commits:** formato conventional commits, validado con Husky y commitlint (`@commitlint/config-conventional`). Ejemplo: `feat(contabilidad): …`. El tipo define la versión en release-it.
- **Quién commitea:** solo el orquestador, al final de la feature. Los subagentes nunca.
- **Push y PR:** solo cuando el desarrollador lo pide. El PR va hacia `dev`.
- **Revisión:** otro miembro del equipo revisa el PR.
- **Tickets:** se enlazan cuando existan.

## 7. Cierre de una feature

1. Los tests están en verde.
2. El desarrollador dice explícitamente que se puede cerrar la sesión. La IA nunca cierra sola.
3. Si el checklist de prueba manual no está marcado, la IA pide autorización explícita antes de cerrar.

## 8. Cómo está diseñado el harness

Estas reglas son para quien mantenga el harness:

- **CLAUDE.md corto.** Solo reglas que aplican siempre. El detalle va en `docs/` y la IA lo lee cuando lo necesita.
- **Los contratos se aplican con mecanismos, no con texto.** Hooks y reglas `deny` en lugar de párrafos que la IA "debe recordar". Ejemplos: no editar código sin spec aprobada; migraciones solo con `--create-only`.
- **Sin dieta de información.** La IA puede leer el código que necesite. Si encuentra un hueco en la spec, investiga y lo reporta.
- **Sin compactación forzada.** No hay regla de compactar al 50%; la gestión de contexto la hace la herramienta.

## 9. Adoptar el marco en un proyecto

1. El desarrollador le pasa a Claude la liga del repo `terameg-sdd-harness-toolkit`.
2. Claude copia las plantillas y las adapta al proyecto: stack, comandos de verificación, Husky y commitlint, plantilla de PR, reglas propias.
3. El desarrollador revisa y aprueba el resultado.
4. Las reglas propias del proyecto (integraciones, versionado de endpoints, etc.) se quedan en el repo del proyecto.
5. **Actualizaciones:** son manuales, con el mismo procedimiento.

**Idiomas:**

- Este documento está en español.
- Los agentes y plantillas están en inglés, y esto solo aplica a proyectos nuevos.
- Los proyectos existentes se migran gradualmente.

## 10. Mantenimiento

- El admin es el único que modifica este marco.
- Es una **guía**: no se audita en los PR. Las reglas de los agentes sí se aplican en cada sesión.
