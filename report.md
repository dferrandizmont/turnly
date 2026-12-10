Migración Ko-fi a Buy Me a Coffee — FASE 1

## Ficheros cambiados

- `README.md`: badge BMC con el texto de plantilla en inglés.
- `README.es.md`: badge BMC con el texto localizado existente.
- `README.ca.md`: badge BMC con el texto localizado existente.
- `README.eu.md`: badge BMC con el texto localizado existente.
- `README.gl.md`: badge BMC con el texto localizado existente.
- `web/templates/base/layout.html.j2`: destino del enlace de apoyo actualizado; conserva el icono `coffee`.
- `.github/FUNDING.yml`: añadido el enlace personalizado de financiación BMC.

Los badges conservan su posición y orden respecto a los otros badges. Se usó el formato y el texto literal por idioma de `template.md` e `i18n.json`. Se mantienen los textos de gratuidad, anuncios, cuenta, conexión y código abierto.

## Coincidencias restantes

La búsqueda solicitada con `git grep` no pudo ejecutarse porque `.git` apunta a un directorio de worktrees no disponible. La búsqueda equivalente con `rg` encontró solo estas cuatro coincidencias, todas en código de la app y sin cambios (FASE 2):

- `app/lib/l10n/app_eu.arb:1947`
- `app/lib/l10n/app_eu.arb:2712`
- `app/lib/l10n/app_localizations_eu.dart:3231`
- `app/lib/l10n/app_localizations_eu.dart:4693`

No quedan coincidencias en README, docs, financiación ni web. No aparecieron coincidencias que clasificar como LEGAL/HISTÓRICO o TERCERO.

## Gemelo

No se comparó con un gemelo: la metadata Git del worktree no está disponible y no se inspeccionaron otros repositorios. No puedo confirmar qué archivos difieren.

## Comprobaciones

- Validador README (`python .../check_readme.py <repo>`): **OK**. Aviso: README.md tiene 1941 palabras; el validador recomienda 450–650.
- Búsqueda `rg` del patrón solicitado: solo las cuatro coincidencias FASE 2 indicadas arriba.
- Revisión de enlaces antiguos en FASE 1: sin resultados.
- URL BMC: verificada como `https://buymeacoffee.com/danielmf.dev` en los cinco badges, `FUNDING.yml` y el enlace web.
- `git diff --check` y `git diff --stat`: no ejecutables correctamente; ambos fallaron porque Git no encuentra la ruta de metadata del worktree.

## Dudas y limitaciones

No hay instrucciones `AGENTS.md` ni `CLAUDE.md` en la raíz o en el árbol del repo. La metadata de Git inaccesible impide comprobar el diff y comparar con el gemelo. No se ejecutaron tests ni builds, ya que el cambio es de documentación y web.
