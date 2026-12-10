Turnly: migración de financiación BMC — FASE 1

## Ficheros de FASE 1 ya migrados

- `README.md`: badge BMC con el formato y texto inglés de la plantilla.
- `README.es.md`, `README.ca.md`, `README.gl.md` y `README.eu.md`: badges BMC con los textos del idioma definidos en `i18n.json`; se conserva el texto existente de galego y euskara.
- `.github/FUNDING.yml`: enlace de financiación BMC.
- `web/templates/base/layout.html.j2`: enlace BMC; conserva el icono `coffee`.

Los badges mantienen la posición y el orden previos. Se conservan el resto de badges, los textos de gratuidad, ausencia de anuncios y seguimiento, y los iconos existentes. No se añadieron donaciones a otras páginas.

## Coincidencias restantes de la auditoría

La búsqueda literal con Git no se pudo ejecutar: Git informa que no encuentra la metadata del worktree. La búsqueda directa equivalente encontró cuatro coincidencias, todas clasificadas como **TEST NEGATIVO**: el patrón atraviesa el límite de palabras en frases vascas y no hace referencia a la plataforma ni al perfil antiguo.

- `app/lib/l10n/app_eu.arb:1947` — TEST NEGATIVO.
- `app/lib/l10n/app_eu.arb:2712` — TEST NEGATIVO.
- `app/lib/l10n/app_localizations_eu.dart:3231` — TEST NEGATIVO.
- `app/lib/l10n/app_localizations_eu.dart:4693` — TEST NEGATIVO.

No quedan coincidencias de marca antigua en los archivos de FASE 1. No hubo coincidencias clasificables como FASE 2, LEGAL/HISTÓRICO o TERCERO.

## Gemelo

No se inspeccionaron otros repositorios, de acuerdo con el alcance de este worktree. Por tanto, no se puede determinar qué archivos difieren del gemelo.

## Comprobaciones

- Referencia de badge y textos por idioma (`template.md`, `i18n.json`): revisados; la plantilla ya contiene BMC.
- `python C:/Users/dferr/wt-bmc-agents/skills/readme-app/scripts/check_readme.py .`: **OK**. Aviso: README.md tiene 1941 palabras; el validador recomienda 450–650.
- Búsqueda directa del patrón en el repo: cuatro falsos positivos indicados arriba.
- Revisión explícita de enlaces antiguos en READMEs, docs, financiación y web: sin resultados.
- URL nueva: verificada como `https://buymeacoffee.com/danielmf.dev` en los cinco badges, `FUNDING.yml` y el enlace de la web.
- `git diff --check` y `git diff --stat`: bloqueados porque Git no encuentra la ruta de metadata del worktree.
- No se ejecutaron tests ni builds: no se modificó código de la app.

## Dudas y limitaciones

La metadata Git inaccesible impide verificar el diff y confirmar el estado exacto de los cambios frente a la base del worktree. No se confirmó la comparación con el gemelo.
