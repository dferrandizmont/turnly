# Contrato del widget (Dart → Swift / Android)

Este documento es el contrato entre la app Flutter y las extensiones nativas del widget. La parte Dart está hecha y
probada (`app/lib/features/widget/`, `app/test/features/widget/`); el Swift de WidgetKit se escribe en el Mac a partir
de aquí (hito 5, desde `ios/MochilaWidget` de Mochila). Origen del requisito: `turnos-spec.md` §4 «Widgets» y §6 «El
widget que nunca se queda en el día de ayer»; prueba de aceptación: `docs/plan-publicacion.md` «Prueba de 7 días».

**Regla de oro:** el Swift no calcula nada de turnos. No resuelve rotaciones, no formatea horas, no traduce textos, no
elige colores. Solo lee el JSON, escoge la entrada del día y la pinta. Todo texto llega ya localizado y todo color ya
resuelto, igual que en la app.

## 1. Dónde vive

| Dato | Valor |
|---|---|
| App Group (iOS) | `group.es.cuadrante.app` (constante Dart `kWidgetAppGroupId`) |
| Clave | `cuadrante.widget.snapshot` (`kWidgetSnapshotKey`) |
| Almacén | `UserDefaults(suiteName: "group.es.cuadrante.app")`, valor `String` con el JSON |
| `kind` del widget (iOS) | `CuadranteWidget` (`kWidgetIosKind`): un solo `kind` con las seis familias |
| Versión del JSON | Android: `v = 3` (`kWidgetSnapshotVersion`); iOS: `v = 3` también (13-nov-2026); lectores Dart, Android y Swift compatibles con v1, v2 y v3 |
| Escribe | solo la app (`WidgetPublisher.publish`, luego recarga las líneas de tiempo) |
| Lee | solo la extensión; nunca escribe |

Si la clave no existe, no se puede decodificar o la versión no está soportada, la extensión se comporta como en la sección 6 («caducado»);
nunca inventa datos. Una versión futura del JSON la escribe una app nueva; una extensión vieja la tratará como
caducada, lo cual es correcto (la app nueva traerá también la extensión nueva).

> **Icono del turno (0.6.0, A8): el widget no lo lleva.** Añadir un `icon` por estilo cambiaría el conjunto de claves
> del esquema base, que aquí es fijo y exacto («todas sus claves están siempre presentes», con `contentHash` y pruebas de
> tamaño y de claves) y que el Swift del Mac decodifica con esa forma; cambiar ese esquema sin subir `v` no está permitido.
> Esto se distingue de las extensiones opcionales en la raíz, como `descriptions`: los lectores antiguos ignoran
> esas extensiones y los nuevos admiten su ausencia, sin cambiar los objetos del esquema base ni exigir otra versión.
> La v3 añade las horas extra como textos por fecha, sin añadir iconos ni cambiar el horario base.
> Dart, Android y Swift están actualizados (13-nov-2026): iOS publica v3 como Android; la selección temporal
> de v2 (`syncWidget`, `WidgetSnapshot.asV2`) se retiró. **Falta comprobar el lector Swift en el iPhone**
> (`docs/mac-ios.md` §4.1).

## 2. Esquema JSON v3 (con lectura de v1 y v2)

La v3 conserva todos los objetos base de v2 y añade `dayExtras` y `stripTotals` en la raíz.
Los lectores Dart y Android aceptan v1, v2 y v3; recodificar una v1/v2 conserva su JSON y hash sin añadir campos v3.
Una versión desconocida se trata como caducada. El planificador republica al abrir una versión anterior.

Historial: la v2 conserva sin cambios todas las claves y los 60 días de la v1 y añade `noShift` y `displayDays` en la raíz.
No añade campos por día a las familias anteriores. Las extensiones opcionales de la raíz —`descriptions`
(accesibilidad, 26-oct), `nextOff` (próximo libre, C1) y `notes` (texto de las notas, UW, 2-nov)— se comparten por
fecha, se añaden sin subir `v` y los lectores antiguos las ignoran, así que un snapshot anterior sigue siendo válido y
los nuevos admiten su ausencia. Dart y Android leen ambas versiones; una versión desconocida
da el aviso de caducado. El planificador republica una v1 al abrir la app porque su versión ya no es la actual.
El lector Swift acepta 1, 2 y 3 (`WidgetSnapshot.swift`, `widgetSnapshotVersions`); la comprobación de v3 en el iPhone sigue pendiente en `docs/mac-ios.md` §4.1.
Un lector antiguo que solo admita v1 muestra el aviso hasta actualizarse; nunca interpreta la v2 como otro día.

Convenciones: claves en `camelCase`; **todas las claves del esquema base están siempre presentes** y las que pueden no tener valor
llevan `null` (no se omiten). Las fechas civiles son `yyyy-MM-dd` sin hora ni zona. Los colores son enteros ARGB
`0xAARRGGBB` sin signo (caben en `UInt32`; decodificar como `UInt32` o `Int`). El orden de las claves es fijo y la
salida es determinista.

### Raíz

| Clave | Tipo | Significado |
|---|---|---|
| `v` | int | Versión del esquema (3; también se leen 1 y 2) |
| `generatedAt` | string | Instante de generación, ISO 8601 en UTC (`2026-10-19T08:30:00.000Z`). Informativo |
| `contentHash` | string | SHA-256 hex del contenido (todo menos `generatedAt` y él mismo). Lo usa la app para saber si hay que republicar; el Swift lo ignora |
| `timeZone` | string | Id IANA (`Europe/Madrid`) de la zona cuyas medianoches abren cada día de la línea de tiempo |
| `locale` | string | Idioma de los textos (`es`) |
| `calendarId` | string, opcional | Calendario que enseña la copia (el principal al generarla). Los enlaces de los toques lo llevan en `?calendar=` |
| `firstDate` | string | Primera fecha (= «hoy» de la app al generar) |
| `lastDate` | string | Última fecha (`firstDate` + 59 días) |
| `staleTitle`, `staleBody` | string | Textos para cuando la línea de tiempo se acaba (sección 6) |
| `weekdayHeaders` | [string] ×7 | Cabeceras de columna de la cuadrícula del mes, en el orden de sus columnas: lunes primero (`L M X J V S D`) o domingo primero (`D L M X J V S`) según «Primer día de la semana» de Ajustes |
| `styles` | [Style] | Tabla de colores compartida por tira y cuadrícula (las bandas apuntan aquí por índice) |
| `months` | [Month] | Cuadrículas de mes (1 a 3), compartidas por los días de ese mes |
| `days` | [Day] ×60 | **Exactamente 60 fechas consecutivas** desde `firstDate`. `days[i].date = firstDate + i` |
| `noShift` | string | Desde v2: texto localizado del día sin turno (`Sin turno`) |
| `displayDays` | [DisplayDay] | Desde v2: días auxiliares consecutivos desde el lunes de la semana de `firstDate` hasta `lastDate + 27`, ambos incluidos (87–93 días con la línea de tiempo de 60) |
| `dayExtras` | {fecha: [string]} | Desde v3: etiquetas de extras y salida anticipada, separadas del horario base |
| `stripTotals` | {fecha: {minutes: int, label: string}} | Desde v3: total de los siete días que empiezan en cada entrada |

### Campos de v3: horas extra y total de siete días (12-nov-2026)

Ambas claves están **siempre presentes en v3** (objetos vacíos cuando no hay datos); no existen en v1/v2.
Van incluidas en `contentHash`. Las claves de `Day`, `Small`, `Medium`, turnos y bandas no cambian.

```json
"dayExtras": {
  "2026-11-03": ["+2 h extra", "Salí 1 h antes"],
  "2026-11-04": ["+2 h Otro trabajo"]
},
"stripTotals": {
  "2026-11-03": {"minutes": 2160, "label": "7 días: 36 h"}
}
```

- `dayExtras`: fecha ISO → lista ordenada de etiquetas localizadas. Cubre todas las fechas resueltas
  (línea de tiempo, tiras, meses y rango auxiliar). Sin entrada = sin ajustes. Los minutos antiguos van primero;
  después, los bloques agrupados por tipo con su **duración pagada**, descontando el descanso; al final,
  «Salí … antes» con los minutos **aplicados** del Resumen. La salida nunca recorta bloques.
  «Horas extra» sin renombrar usa «+2 h extra»; los demás tipos llevan su nombre localizado o personalizado.
  No viajan notas de bloques ni tarifas: el widget no las necesita. **El horario base conserva sus horas.**
- `stripTotals`: una entrada por cada fecha de `days`; `minutes` es `summarizeRange(schedule, fecha, fecha + 6)`
  `.goalCountedMinutes`: turnos + extras que cuentan para este trabajo − salida aplicada. «Otro trabajo» y
  cualquier tipo con `countsForGoal = false` se ven en su fecha, pero no suman aquí. El último día también tiene
  siete días reales del motor, aunque sus seis siguientes queden fuera de la vigencia. Horas nocturnas, turnos
  partidos, descansos pagados y cruces de mes siguen las reglas del Resumen. La etiqueta siempre dice
  **«7 días: …»** (no es una semana natural fija); se recalcula para cada entrada de medianoche.
- Las frases completas de `descriptions.days` y `descriptions.absences` incluyen los ajustes, conservando
  la anonimización de ausencias existente. Android usa estas lecturas en todas las familias.
- Android muestra las etiquetas en el pequeño, agenda y celdas de tira/mes/dos/cuatro semanas. En espacios
  estrechos envuelve o abrevia **entre palabras completas**, con una elipsis separada; nunca «Da…». El texto
  accesible conserva todas las etiquetas. Las cuadrículas reservan primero fecha, códigos, horarios visibles,
  barras y márgenes; si no queda altura
  para una línea completa de ajustes, estos siguen en la lectura accesible. En el pequeño mínimo se priorizan los ajustes frente a la línea de mañana
  (esta sigue en la lectura accesible); la altura restante, medida con la tipografía y escala utilizadas,
  limita los ajustes a líneas completas. La agenda reserva altura para los ajustes antes de elegir sus filas.
  La cabecera de la tira muestra el total y desaparece al leer v1/v2 (no se inventa un cero).
- Swift/WidgetKit (hecho el 13-nov-2026, **pendiente de comprobar en el iPhone**): `WidgetSnapshot.swift` acepta v1, v2
  y v3 y lee `dayExtras` y `stripTotals` de forma tolerante (ausentes o dañados = sin ajustes ni total; nunca se
  inventa un cero). No calcula minutos ni traduce; pinta estos mismos textos. **Pequeño:** los ajustes bajo la hora,
  con la misma prioridad que en Android (la línea de mañana cae antes que los ajustes, luego se compacta el código y la
  hora, y al final se recortan líneas completas). **Mediano:** «7 días: …» sobre la tira (`stripTotals[primer día
  visible].label`) y los ajustes en cada celda mientras quepan líneas completas. **Grande:** sin texto de
  ajustes en la cuadrícula (la celda no tiene altura para ello; siguen en la lectura accesible). **Límite de
  WidgetKit:** cada línea de tiempo (60 entradas) se archiva con sus vistas y el sistema rechaza más de ~10 MB
  (`too large timeline archive`, QA 1.1.0: 47,9 MB el grande y 10,57 MB el mediano, ambos con `GeometryReader` por celda);
  por eso las vistas **no usan `GeometryReader` ni `ViewThatFits`**: el constructor de entradas recibe el tamaño del widget del
  proveedor y la disposición sale de aritmética fija (`WidgetLayout`). Las palabras no se parten: las
  etiquetas se empaquetan en líneas de palabras completas que nunca superan el ancho; una palabra que no cabe sola no
  se dibuja y la línea anterior acaba en « …» (como `wholeWordLines` de Android). Las **pantallas de bloqueo**
  conservan `lock.*` sin cambios (no llevan ajustes, como Android no tiene equivalente); su lectura accesible ya
  incluye los ajustes porque sale de `descriptions`. La lectura accesible no se duplica: solo si falta
  `descriptions` se añaden las etiquetas a mano. **Lectura de las celdas (1.2.2):** cada celda de la tira y del mes es un `Link` (un botón para VoiceOver): la frase de `descriptions.days` va en la etiqueta del propio enlace (`linkSpoken`) y su contenido visual se oculta a VoiceOver (`linkContent`), para que cada celda sea **un** botón con el nombre y las horas del turno y no tres cosas sueltas («vie, 13, M»). **La etiqueta sigue a la redacción de privacidad**: una celda sensible (ausencia o fecha sin clasificar) lee, mientras `redactionReasons` contiene `.privacy` (dispositivo bloqueado, StandBy), `spokenRedacted` (la frase anonimizada de `descriptions.absences`, o solo «vie 13» si falta), nunca la de `descriptions.days` que nombra la ausencia; igual el pequeño (sin la línea de mañana si es una ausencia). Privacidad: las celdas de una fecha con ausencia (o desconocida con
  bandas o ajustes) siguen `privacySensitive`, y el total de la tira se oculta si cualquiera de sus días lo es, o si tiene bandas o ajustes y su fecha no está
  entre las clasificadas por el snapshot (falla cerrado, igual que las celdas). Ver
  `docs/mac-ios.md` §4.1.

### Extensión opcional `descriptions` (v2, compatible con snapshots anteriores)

Objeto opcional en la raíz: `{ "today": "hoy", "days": { "2026-10-19": "lunes, 19 de octubre de 2026. Noche de 22:00 a 06:00" }, "absences": {}, "tomorrow": { "2026-10-19": "Mañana: Tarde de 14:00 a 22:00" } }`.

- `today`: estado localizado que el lector antepone, separado por punto, **solo** al día que ha elegido como hoy al renderizar. No queda fijado al día de generación.
- `days`: mapa de fecha ISO a descripción completa ya localizada: fecha con día de la semana, día, mes y año; nombres y horas de **todos** los turnos (incluidos ambos tramos); «Sin turno» si está vacío; festivo con nombre y presencia de nota si corresponde. Cubre los 60 días, sus tiras, los 42 días de cada mes y los días auxiliares. La deduplicación evita repetir la frase en las 420 celdas de las tiras.
- `tomorrow` (1.2.2, opcional): mapa de fecha ISO a la línea hablada del **día siguiente** a esa fecha: «Mañana: Tarde de 14:00 a 22:00», «Mañana: Sin turno», varios turnos unidos con «. ». Una entrada por cada día de la línea de tiempo (≈ 3 KB con los 60 días). La línea visible `small.tomorrow` / `lock.rectangular[1]` lleva códigos («Mañana: T 14–22»), que no dicen nada en voz alta: el pequeño y la pantalla de bloqueo leen esta (iOS, 1.1.0 QA F8). Sin la clave (snapshots anteriores) el lector cae a la línea visible. Los lectores antiguos la ignoran y Dart no la añade al recodificar si falta. En el archivo de la línea de tiempo de WidgetKit no crece nada que importe: cada entrada ya llevaba su `spoken` y solo cambia el texto.
- `absences`: descripciones alternativas solo para fechas con ausencias, usadas por los widgets de días auxiliares (agenda, dos semanas y cuatro semanas). Mantienen la anonimización de `displayDays`: «Ausencia», sin nombre/código personalizado, horas ni nota. El contenido de las notas no está en estos mapas: viaja aparte, solo para el widget de cuatro semanas, en la extensión `notes` (sección siguiente).

Dart incluye la extensión en `contentHash`; si falta al decodificar, no la añade al recodificar ni al calcular el hash. Android admite v1/v2 sin ella con la lectura anterior y la usa en todas las familias cuando está presente. El texto de «hoy» llega del snapshot, no de los recursos del idioma del dispositivo. `widget_root` se reinicia a descripción nula antes de cada render y cada estado añade la suya cuando corresponde; recuperar datos válidos borra así la descripción obsoleta de caducado.

### Extensión opcional `nextOff` (v2, compatible con snapshots anteriores)

Objeto opcional en la raíz (C1, próximo libre): mapa de fecha ISO a `{ "date": "2026-10-22", "label": "Libras el jueves 22" }`,
con **una entrada por cada día de la línea de tiempo** para el que se conoce un próximo libre, visto desde ese día
(así el widget, que cambia de día solo a medianoche, enseña el texto de «hoy» sin recalcular):

```json
"nextOff": { "2026-10-19": { "date": "2026-10-22", "label": "Libras el jueves 22" },
             "2026-10-21": { "date": "2026-10-22", "label": "Mañana libras" },
             "2026-10-22": { "date": "2026-10-22", "label": "Hoy libras; vuelves el lunes 26" } }
```

- `date`: fecha civil del próximo día libre (hoy incluido) visto desde la clave; `label`: frase ya localizada, la
  misma de la tarjeta de hoy («Libras el jueves 22», «Mañana libras», «Hoy libras», «Hoy libras; vuelves el lunes 26»).
- Una fecha sin entrada significa «no se sabe» (calendario vacío o sin nada anotado más allá): el lector no enseña nada.
  Si ningún día tiene entrada, la clave `nextOff` **no aparece**.
- Libre = descanso o ausencia anotados; un hueco entre días anotados también cuenta (regla en
  `docs/motor-de-turnos.md`, «Clasificación de días y días libres»). **No lleva el tipo de ausencia**: una baja se
  dice «libras» igual que unas vacaciones, para no sacar nada de salud del móvil.
- Compatibilidad hacia atrás: sin subir `v` (sigue en 2), igual que `descriptions`. Los lectores antiguos ignoran la
  clave (Android lee con `org.json` por clave; el Swift debe ignorar claves desconocidas) y los nuevos admiten su
  ausencia. Dart la incluye en `contentHash` cuando existe; si falta al decodificar no la añade al recodificar. No
  añade claves a los objetos del esquema base (`Day`, `Small`…).
- Tamaño: unos 70 bytes por día, ≈ 4 KB con los 60 días.
- Implementación: `WidgetNextOff` y `WidgetSnapshot.nextOff` (`widget_snapshot.dart`), construido en
  `widget_snapshot_builder.dart` con `computeOffOutlookWith` y los textos de `WidgetStrings.nextOffLabel`. Pendiente
  del lado nativo (otro encargo): leer `nextOff[hoy]` y enseñar `label` donde quepa (pequeño y agenda).

### Extensión opcional `notes` (v2, compatible con snapshots anteriores)

Objeto opcional en la raíz (UW, 2-nov): mapa de fecha ISO al **texto de la nota** ya compuesto, la primera línea
recortada, tal como la enseña la celda del mes (`_firstNoteLine` de `calendar/presentation/day_cell.dart`). Lo usa el
widget de cuatro semanas (`CuadranteFourWeeksWidgetProvider`) para poner esa línea bajo el turno de la celda.

```json
"notes": { "2026-10-21": "Cambio de turno", "2026-10-28": "Formación" }
```

- Cubre **todo el rango auxiliar** (`displayDays`): desde el lunes de la semana de `firstDate` hasta `lastDate + 27`.
- **Nunca viaja el texto de un día de salud:** la fecha de un día con un turno de categoría `absence` no aparece en el
  mapa aunque tenga nota. El widget tampoco inventa un texto a partir de `hasNote`: si falta, marca la nota con el
  clip. Es la misma regla que la anonimización de `displayDays` y `descriptions.absences`.
- Una fecha sin entrada significa «sin nota que enseñar»: el lector no pinta la línea y, en su lugar, el clip cuando
  el día tiene `hasNote`. Si ninguna fecha tiene nota, la clave `notes` **no aparece**.
- Compatibilidad hacia atrás: sin subir `v` (sigue en 2), igual que `descriptions` y `nextOff`. Los lectores antiguos
  ignoran la clave (Android lee con `org.json` por clave; el Swift debe ignorar claves desconocidas) y los nuevos
  admiten su ausencia. Dart la incluye en `contentHash` cuando existe; si falta al decodificar no la añade al
  recodificar. **No** añade claves a los objetos del esquema base (`Day`, `DisplayDay`…): el texto de la nota no está
  dentro del día, vive en este mapa de la raíz.
- Tamaño: unos 40 bytes por nota; con notas cada 3 días apenas se nota (la medición de la sección 2 lo incluye).
- Implementación: `WidgetSnapshot.notes` (`widget_snapshot.dart`), construido en `widget_snapshot_builder.dart` con
  el primer renglón de `day.note` y sin ausencias. Lado nativo: `DisplayDay.note` (`WidgetModel.kt`) se rellena desde
  este mapa —nunca en una ausencia— y `WidgetRenderer.Painter.fourWeeks` pinta la línea o, si no la hay, el clip
  `widget_note`.

### DisplayDay (v2, agenda y dos semanas)

`date`, `weekdayShort`, `dayOfMonth`, `dateLabel`, `isHoliday`, `hasNote` y `shifts` tienen la misma forma que en
`Day`; cada turno usa `Shift` con sus ocho colores y horas ya formateadas. No hay campos `small`, `medium`, `large`
ni `lock`, ni un texto de nota propio: el de la celda de cuatro semanas llega aparte, en el mapa `notes` de la raíz
(sección anterior). Los datos salen de `Schedule`, también antes de hoy y después del último día válido.
**Estos días auxiliares no amplían la vigencia:** primero se busca hoy en `days`, igual que en los widgets anteriores.
No se muestra ningún turno cuando hoy queda fuera de esa lista.

Todas las ausencias se anonimizan en estos días: `code` y `name` son el texto localizado «Ausencia», las dos horas
son `null`, los colores son los neutros de `ShiftSwatch` para `ShiftPalette.rest` y se suprime `hasNote` del día.
Así tampoco un nombre o código personalizado revela una ausencia de salud. El detalle sigue dentro de la app.
La v1 no tenía esta representación: los nuevos widgets solo reutilizan sus `days` si contienen todo el rango
necesario y ningún turno de categoría `absence`; si falta algo muestran el aviso hasta que la app publique v2.

### Day

| Clave | Tipo | Significado |
|---|---|---|
| `date` | string | Fecha civil del día |
| `weekday` | int | 1 = lunes … 7 = domingo |
| `weekdayShort` | string | `lun` |
| `dayOfMonth` | int | 19 |
| `dateLabel` | string | `lun 19` |
| `isHoliday` | bool | Festivo |
| `holidayName` | string? | Nombre del festivo, `null` si no lo es |
| `hasNote` | bool | El día tiene una nota (no vacía). El texto **no** viaja dentro del día: para el widget de cuatro semanas va aparte, en la extensión `notes` de la raíz (solo la primera línea y nunca en días de salud) |
| `shifts` | [Shift] | Turnos del día en orden de visualización; `[]` si no hay turno |
| `small` | Small | Todo lo del widget pequeño |
| `medium` | Medium | La tira de 7 días que empieza en este día |
| `large` | Large | Puntero a la cuadrícula del mes de este día |
| `lock` | Lock | Textos de pantalla de bloqueo |

### Shift (dentro de `Day.shifts`; colores propios)

| Clave | Tipo | Significado |
|---|---|---|
| `code` | string | 1–3 caracteres (`N`, `LD`) |
| `name` | string | `Noche` |
| `timeLabel` | string? | `22:00–06:00` (24 h, raya `–`), `null` si el turno no tiene horario. **Reloj de 12 h** (Ajustes › Formato de hora): la forma compacta con letra, `10p–6a`, `7:30a–3:30p` (`a` = AM, `p` = PM; «10:00 PM–6:00 AM» no cabe en la línea del widget). **Turno partido (A12):** los dos tramos en la forma compacta, `09–13 · 17–21` (dos rangos completos no caben en la línea del widget) |
| `compactTime` | string? | `22–06`; con minutos solo si no son `:00` (`07:30–15`), `null` sin horario. En 12 h: `10p–6a`, `7:30a–3p`. Turno partido: `09–13 · 17–21` (los dos tramos unidos por ` · `) |
| `category` | string | `work`, `rest` o `absence` |
| `barLight`, `tintLight`, `inkLight`, `discLight` | int | Colores del turno en modo claro: barra inferior, fondo de la celda (tinte), código y texto en el tono del turno (tinta) y fondo del distintivo (disco) |
| `barDark`, `tintDark`, `inkDark`, `discDark` | int | Los mismos cuatro en modo oscuro |

### Style (en `styles`; una por color de turno distinto)

Los mismos ocho campos de color que `Shift` (`barLight`, `tintLight`, `inkLight`, `discLight`, `barDark`, `tintDark`,
`inkDark`, `discDark`) y la variante **de otro mes** (`dim*`) para los días de los meses vecinos en la cuadrícula:
`dimBarLight`, `dimTintLight`, `dimInkLight`, `dimDiscLight`, `dimBarDark`, `dimTintDark`, `dimInkDark`, `dimDiscDark`.
Los 16 campos son siempre enteros (no hay bordes ni `null`). En la variante de otro mes el tinte y el disco son el
`surfaceMuted` del tema, la tinta es el `textMuted` y la barra ya viene mezclada al 45 % sobre ese fondo (opaca).

### Band (en tiras y cuadrículas)

`{ "code": "N", "style": 0 }`: código del turno e índice en `styles`. Un día con varios turnos tiene una banda por
turno, apiladas de arriba abajo en ese orden (como la celda de la app). `bands: []` = día sin turno.

### Small

| Clave | Significado |
|---|---|
| `big` | Texto grande: `N`, `M+T` si hay varios turnos, o `Sin turno` si `isEmpty` |
| `isEmpty` | `true` en un día sin turno (el Swift reduce la fuente de `big`) |
| `detail` | Bajo el código: `22:00–06:00`; con varios turnos, tiempos compactos unidos con ` + ` (`06–14 + 14–22`); el nombre del turno si no tiene horario (`Vacaciones`); `null` si no hay turno |
| `tomorrow` | Línea inferior: `Mañana: T 14–22`, `Mañana: M 06–14 + T 14–22`, `Mañana: Sin turno`. El día siguiente se calcula siempre con el motor, también para el día 60 (el día 61 existe como dato aunque no como entrada) |

Los colores del pequeño salen de `Day.shifts` (primer turno: `tint` de fondo, `ink` en el código, `disc` en el
distintivo y `bar` en la barra inferior; si hay varios, bandas apiladas en orden).

### Medium

`{ "cells": [StripCell ×7] }`. `cells[0]` es el propio día (`isToday = true`) y las siguientes son los 6 días
siguientes, **aunque pasen del día 60** (son datos reales del motor).

StripCell: `date`, `weekdayShort`, `dayOfMonth`, `isToday`, `isHoliday`, `hasNote`, `bands`.

### Large + Month

`Day.large = { "month": i, "todayCell": c }`: usa `months[i]` y marca la celda `c` (0–41) como hoy.

Month: `key` (`2026-10`), `title` (`Octubre 2026`), `cells` (**siempre 42**, de 6 filas × 7 columnas; la primera es el
primer día de la semana del usuario, lunes por defecto o domingo, en o antes del día 1; `weekdayHeaders` sigue el mismo
orden. El primer día de la semana es `weekStart` de `buildWidgetSnapshot` y viene de Ajustes; cambiarlo cambia el
`contentHash` y la app republica). Cada celda: `date`, `dayOfMonth`, `inMonth`, `isHoliday`, `hasNote`,
`bands`. Las celdas con `inMonth = false` (días de los meses vecinos) se pintan con los colores `dim*` de su estilo.
La cuadrícula incluye días anteriores a hoy y posteriores al día 60 con datos reales.

### Lock

| Clave | Significado |
|---|---|
| `inline` | `N · 22:00` (códigos y hora de inicio del primer turno), `N` si no tiene horario, `Sin turno` si no hay |
| `circular` | `N`; con varios turnos, el primer código y un `+` (`M+`); `–` si no hay turno |
| `rectangular` | Exactamente 2 líneas: `["N · 22:00–06:00", "Mañana: T 14–22"]` (varios turnos: `M+T · 06–14 + 14–22`; sin turno: `Sin turno`) |

### Ejemplo v1 (sigue admitido; un día; `...` marca lo recortado)

```json
{
  "v": 1,
  "generatedAt": "2026-10-19T08:30:00.000Z",
  "contentHash": "0ab5e7a2cc0aa8486b86e4ec36d79811ae21a8464729da81450eec35bc58f328",
  "timeZone": "Europe/Madrid",
  "locale": "es",
  "firstDate": "2026-10-19",
  "lastDate": "2026-12-17",
  "staleTitle": "Turnly",
  "staleBody": "Abre Turnly para seguir al día",
  "weekdayHeaders": ["L", "M", "X", "J", "V", "S", "D"],
  "styles": [
    {
      "barLight": 4283125713, "tintLight": 4293783034, "inkLight": 4283125713, "discLight": 4292861943,
      "barDark": 4284178389, "tintDark": 4280098100, "inkDark": 4287138785, "discDark": 4280558926,
      "dimBarLight": 4288980451, "dimTintLight": 4293717233, "dimInkLight": 4284111460, "dimDiscLight": 4293717233,
      "dimBarDark": 4281414506, "dimTintDark": 4279176979, "dimInkDark": 4287532697, "dimDiscDark": 4279176979
    }
  ],
  "months": [
    {
      "key": "2026-10", "title": "Octubre 2026",
      "cells": [
        { "date": "2026-09-28", "dayOfMonth": 28, "inMonth": false,
          "isHoliday": false, "hasNote": false, "bands": [] }
      ]
    }
  ],
  "days": [
    {
      "date": "2026-10-19", "weekday": 1, "weekdayShort": "lun", "dayOfMonth": 19,
      "dateLabel": "lun 19", "isHoliday": false, "holidayName": null, "hasNote": false,
      "shifts": [
        { "code": "N", "name": "Noche", "timeLabel": "22:00–06:00", "compactTime": "22–06",
          "category": "work",
          "barLight": 4283125713, "tintLight": 4293783034, "inkLight": 4283125713, "discLight": 4292861943,
          "barDark": 4284178389, "tintDark": 4280098100, "inkDark": 4287138785, "discDark": 4280558926 }
      ],
      "small": { "big": "N", "isEmpty": false, "detail": "22:00–06:00", "tomorrow": "Mañana: T 14–22" },
      "medium": {
        "cells": [
          { "date": "2026-10-19", "weekdayShort": "lun", "dayOfMonth": 19, "isToday": true,
            "isHoliday": false, "hasNote": false, "bands": [ { "code": "N", "style": 0 } ] }
        ]
      },
      "large": { "month": 0, "todayCell": 21 },
      "lock": {
        "inline": "N · 22:00",
        "circular": "N",
        "rectangular": ["N · 22:00–06:00", "Mañana: T 14–22"]
      }
    }
  ]
}
```

(En el archivo real `styles` tiene un estilo por color usado, `months` hasta 3 cuadrículas de 42 celdas, `medium.cells`
siete celdas y `days` sesenta días.)

**Tamaño medido** (60 días, JSON compacto, rotación de 4 turnos con los 16 campos de color por estilo y 8 por turno):
**116.396 bytes (~114 KB)** en v1; 126.403 bytes con un día doble con nota cada 3 días. V2 añade los días auxiliares
(hasta `lastDate + 27`, que dan servicio también al widget de cuatro semanas) y la extensión `notes`: **161.982 bytes**
con la rotación simple y **178.708 bytes** con los días dobles y notas cada 3 días (medido el 2-nov).
V3 añade los totales de siete días: **165.253 bytes** simple y **181.979 bytes** con días dobles/notas
(medido el 12-nov); hay además una prueba de tamaño con bloques y salida anticipada en los 60 días.
Los días auxiliares y las notas están incluidos en la prueba de tamaño y en `contentHash`. Límite del contrato: **200 KB** (`kWidgetSnapshotMaxBytes`,
comprobado con `assert` al codificar y con una prueba).

## 3. Colores

Son **los mismos que los de la app** (`docs/diseno.md`, «Color de cada turno»): salen de `ShiftSwatch.forColor`
(`lib/core/theme/shift_swatch.dart`), una vez en claro y otra en oscuro, derivados del único color que el usuario
guarda por turno:

| Campo | Qué es |
|---|---|
| `bar` | Barra inferior (en oscuro, el color guardado aclarado si su luminancia es < 0,15) |
| `tint` | Fondo suave de la celda: mezcla del color sobre la superficie del tema (10 % claro, 14 % oscuro) |
| `disc` | Fondo del distintivo: mezcla al 18 % (claro) o 28 % (oscuro) |
| `ink` | Código y textos en el tono del turno: contraste ≥ 4,5:1 sobre `tint` **y** sobre `disc` (prueba incluida) |

«Libre» es especial: `tint` = superficie del tema, `bar` = `borderStrong`, `ink` = `textMuted`, `disc` = `surfaceRaised`.
El fondo del widget es la superficie del tema del sistema (`#FFFFFF` claro, `#15151B` oscuro). El Swift:

- Elige el grupo con `@Environment(\.colorScheme)`: `.light` → `*Light`, `.dark` → `*Dark`.
- Convierte `UInt32` ARGB a `Color(.sRGB, red:, green:, blue:, opacity:)` sin tocar nada (sin atenuar, sin aclarar,
  sin recalcular contrastes).
- Pinta la celda con `tint`, el código con `ink`, el distintivo con `disc` y una barra inferior con `bar`
  (6 pt en las celdas; 5 pt en el widget pequeño).
- Para las celdas con `inMonth = false` usa el grupo `dim*` del mismo estilo.
- **Nunca solo color:** siempre se pinta el código del turno; con espacio, también la hora.
- En los modos de renderizado acentuado/vibrante de iOS 18 (`widgetRenderingMode != .fullColor`) el sistema tiñe el
  contenido: usar solo el código y la forma, sin depender del relleno. Los widgets de pantalla de bloqueo son siempre
  texto monocromo (`lock.*`), no llevan colores.

## 4. Familias y qué lee cada una

| Familia (WidgetKit) | Lee | Contenido |
|---|---|---|
| `systemSmall` | `day.small`, `day.shifts`, `day.dateLabel`, `day.isHoliday/holidayName` | `big` sobre el color del turno, `detail` debajo, `tomorrow` abajo. Fecha (`dateLabel`) y marca de festivo como detalle |
| `systemMedium` | `day.medium.cells` | Tira de 7 días con código y color por celda (`bands` → `styles`), hoy resaltado (`isToday`), punto de festivo, marca de nota |
| `systemLarge` | `snapshot.months[day.large.month]`, `weekdayHeaders`, `day.large.todayCell` | Título del mes, cabeceras, 6×7 celdas con código y color, `inMonth = false` atenuado, hoy con anillo |
| `accessoryInline` | `day.lock.inline` | Una línea de texto |
| `accessoryCircular` | `day.lock.circular` | Texto corto centrado |
| `accessoryRectangular` | `day.lock.rectangular[0]`, `[1]` | Dos líneas |

Celda de varios turnos (tira y cuadrícula): bandas apiladas en el orden de `bands`, cada una con su código y color,
como `DayCell` en la app. Día sin turno: celda vacía de superficie, sin barra, solo el número del día.

## 5. Cuándo republica la app (lado Dart)

Disparadores (`WidgetSyncTrigger`) y comprobación (`WidgetSyncPlanner`): la app construye una instantánea nueva, la
compara con la publicada y solo escribe si hace falta.
`syncWidget` compara y publica el mismo v3 en iOS y Android. Un v2 que dejó una compilación anterior en un iPhone se
republica solo como v3 por el cambio de versión.

| Disparador | Espera | Siempre recarga líneas de tiempo |
|---|---|---|
| `appStart` (arranque en frío) | no | sí |
| `appResumed` (vuelve a primer plano) | no | sí |
| `scheduleChanged` (cualquier edición de turnos/patrones/excepciones/notas) | 2 s tras la última edición | no (solo si cambia algo) |
| `holidaysChanged` | 2 s | no |
| `dayChanged` (temporizador a la medianoche local con la app abierta) | no | sí |
| `timeZoneChanged` | no | sí |
| `localeChanged` | no | no |

`needsRefresh` es verdadero (`WidgetRefreshReason`) cuando: no hay nada publicado o no se lee (`neverPublished`); la
primera fecha publicada no es hoy, ya sea porque pasó el día o porque el reloj retrocedió (`dateRolled`); la zona
horaria publicada no es la actual (`timeZoneChanged`); la versión publicada no es la actual (`versionChanged`); o el
`contentHash` de la instantánea recién calculada difiere del publicado (`contentChanged`). Una edición fuera de los
60 días (y de las cuadrículas de mes) no cambia el hash.

Publicar = guardar el JSON en la clave del App Group y pedir `WidgetCenter.shared.reloadAllTimelines()`
(`WidgetPublisher`: `HomeWidgetPublisher` sobre `home_widget`, que en Android guarda en `HomeWidgetPreferences` y
envía la actualización a los seis proveedores; `FakeWidgetPublisher` en pruebas y en hosts sin widgets). Quien lo
dispara en la app es `WidgetHost` (montado en `app.dart`): arranque, vuelta a primer plano, cambios de turnos,
festivos, preferencias o calendario principal (con la espera de la tabla), medianoche local con la app abierta, y
cambio de fecha o de zona detectado por una mirada al reloj cada minuto. Siempre se publica el calendario
**principal** (`readPrimarySchedule`), no el que esté en pantalla.

## 6. Política del `TimelineProvider` (Swift, en el Mac)

El pseudocódigo describe el lector v3 (Swift adaptado el 13-nov-2026; falta la comprobación en el iPhone,
`docs/mac-ios.md` §4.1). `syncWidget` ya escribe v3 en iOS.

**Una entrada por día, a las 00:00. Datos: 60 días; entradas: una ventana por familia.** El widget cambia de día
solo, sin depender de que se abra la app. WidgetKit rechaza una línea de tiempo cuyo archivo pasa de ~10 MiB
(`too large timeline archive`) y el archivo crece con las celdas de las vistas (QA 1.1.0: con la vista que cargaba el snapshot entero en cada entrada, el grande falló con 21 entradas,
15 551 336 B en el iPhone XR con datos reales, unos 740 KB por entrada, y con 61 entradas llegó a 47,9 MB; el
mediano falló con 61 y funcionó con 31). **Regla: una entrada lleva solo la porción precalculada que su familia
dibuja**, nunca el snapshot decodificado, sus mapas de fechas ni los conjuntos con que se clasifican: son modelos
pequeños (`SmallModel`, `MediumModel`, `LargeModel`, `LockModel` en `WidgetSnapshot.swift`) con primitivos y textos
cortos (códigos, colores ARGB, etiquetas ya empaquetadas en líneas, `sensitive`, frase accesible), que construye
`EntryBuilder` durante una sola llamada del proveedor. Las vistas solo reciben esos modelos. Presupuesto por entrada
(modelo codificado, medido con los fixtures de Android): pequeño ≈ 0,6 KB, bloqueo ≈ 0,4 KB, mediano ≈ 1,7 KB, grande
≈ 8 KB (las 42 frases accesibles son lo mayor). Ventanas por familia (`CuadranteProvider.maxEntries`): pequeño y
pantalla de bloqueo, **todas** las entradas (hasta 60 + la de caducidad); mediano, **31**; grande, **8**. El
archivo de WidgetKit incluye además el árbol de vistas renderizado de cada entrada: por eso tampoco se usan
`GeometryReader` ni `ViewThatFits` y el grande se mantiene corto; el tamaño real se comprueba en el iPhone (log de
`chronod`). Si la ventana no llega al último día, la política es `.after` la fecha de la entrada que queda
**2 días** antes del final de la ventana: el proveedor reconstruye la siguiente ventana desde el JSON que ya tiene
(sus 60 días de datos), sin abrir la app. El margen de 2 días hace que un refresco tardío del sistema siga mostrando
el día correcto; si el sistema no concede el refresco, el widget se queda en el último día de la ventana hasta que se
conceda (o se abra la app, que lo recarga siempre). Pasado el último día del JSON, sigue el aviso de caducado igual
que antes. Las compilaciones DEBUG escriben en el log (`subsystem es.cuadrante.app`, categoría `widget`) los bytes de
los modelos de cada línea de tiempo y la hora de generación del snapshot leído (nunca textos del usuario ni totales).

```
getTimeline(in:completion:)
  snapshot = decode(UserDefaults(suiteName: "group.es.cuadrante.app").string(forKey: "cuadrante.widget.snapshot"))
  si falta, no decodifica o v no es 1 ni 2 ni 3:
      entries = [ .stale(date: now) ]            // textos locales de la extensión
      policy  = .after(now + 1 h)
  si no:
      cal = Calendar(identifier: .gregorian) con timeZone = TimeZone(identifier: snapshot.timeZone) ?? .current
      todayISO = yyyy-MM-dd de `now` en cal
      i = índice de days con date == todayISO
      si no existe (antes de firstDate o después de lastDate):
          entries = [ .stale(date: now) ]; policy = .after(now + 1 h)
      si existe:
          limite = 60 (pequeño, bloqueo) | 31 (mediano) | 8 (grande)
          entries = [ .day(days[i], date: now) ]                                  // el día actual, ya
                  + [ .day(days[k], date: cal.startOfDay(de days[k].date)) para k en i+1 ... 59,
                      hasta tener `limite` entradas ]
          si quedan días sin cubrir (ventana cortada):
              policy = .after(fecha de entries[n - 3])                            // la siguiente ventana, sin la app
          si no:
              entries += [ .stale(date: cal.startOfDay(de lastDate + 1 día)) ]    // entrada final de caducidad
              policy  = .after(fecha de la entrada .stale)
```

Reglas:

1. **Cada entrada lleva su `WidgetDay` dentro.** La vista pinta lo que trae la entrada; **jamás** vuelve a leer
   `Date()` para escoger el día. Así un widget nunca muestra los datos de otro día.
2. Las entradas se ordenan por fecha ascendente; la primera tiene fecha `now` (no la medianoche pasada).
3. `startOfDay` se calcula con el calendario de `timeZone`, no sumando 86.400 s: los días de cambio de hora duran 23
   o 25 h, y se cubren con fechas civiles. Las pruebas Dart fijan que 2026-10-25 y 2027-03-28 no saltan ni duplican día.
4. Total: hasta 61 entradas (60 días + la de caducidad) en pequeño y bloqueo; 31 en el mediano y 8 en el grande,
   por el límite del archivo de WidgetKit (arriba). Los cambios de día en el límite de una ventana caen en la
   medianoche de su entrada, como en cualquier otra; la ventana siguiente empieza en el día de hoy del reloj.
5. La extensión **no escribe** en el contenedor y no calcula turnos.
6. Tras `reloadAllTimelines()` (la app lo pide al abrir, al reanudar, tras ediciones y en cambios de día o zona), el
   proveedor reconstruye las entradas desde el JSON nuevo.

### Qué muestra cuando se acaba (caducado)

La entrada `.stale` aparece cuando `now` pasa de la medianoche siguiente al día 60, o desde el primer momento si no
hay JSON válido o `now` queda fuera de `firstDate…lastDate` (reloj atrasado, JSON viejo). Muestra **solo**
`staleTitle` y `staleBody` (`Turnly` / `Abre Turnly para seguir al día`) en todas las familias; en pantalla de
bloqueo, una línea corta (`staleBody`; circular: icono o `–`). **Nunca** muestra turnos, colores de turno ni nada de
otro día: es un aviso honesto, no un dato a medias. El mes grande tampoco: sin cuadrículas en caducado. Cuando el
usuario abre la app, esta republica y las líneas de tiempo vuelven a la normalidad.

## 7. Pruebas

### Automáticas (Dart, ya en verde)

`flutter test test/features/widget` (corren con `TZ=Europe/Madrid` en CI): 60 días exactos desde hoy y consecutivos;
cruce de mes y de año; fines de semana de cambio de hora; varios turnos, día vacío, festivo y nota; colores iguales a
`ShiftSwatch.forColor` (claro, oscuro, de otro mes, «Libre» neutro y contraste de la tinta); ida y vuelta JSON y salida estable; `needsRefresh`
(día siguiente, zona, versión, edición); tamaño < 200 KB; y una simulación del protocolo: cada uno de los 60 días
encuentra su entrada y el día 61 no encuentra ninguna. Turno partido (`widget_snapshot_split_test.dart`): los dos tramos salen
en `timeLabel`/`compactTime`, en `small.detail`, en la línea de mañana y en la rectangular de bloqueo (`P · 09–13 · 17–21`),
con minutos solo si no son `:00`, y el `contentHash` cambia si cambia el segundo tramo. **Reloj de 12 h** (`widget_snapshot_hour12_test.dart`):
las horas del snapshot ya vienen escritas en la forma compacta con letra (`timeLabel`, `compactTime`, `small.detail`, la línea de
mañana, `N · 10p` en la línea de bloqueo); la app vuelve a publicar al cambiar el formato de hora (`docs/formatos.md`). **No hay cambio de versión del
contrato**: son los mismos campos de texto; el Swift y el Kotlin no calculan horas, solo enseñan el texto (en el Mac,
comprobar que `09–13 · 17–21` no se corta en el widget pequeño y en el de bloqueo rectangular).

### Prueba de 7 días (Mac, `docs/plan-publicacion.md` «Prueba de 7 días del widget»)

1. Pintar 3 semanas con turnos distintos cada día, añadir las seis familias, cerrar la app (quitarla de multitarea)
   y **no abrirla en 7 días**.
2. Antes de empezar, sacar la «respuesta» esperada del propio JSON del contenedor (en simulador:
   `xcrun simctl get_app_container booted <bundle id> groups` y leer la clave `cuadrante.widget.snapshot` del
   `.plist`; en dispositivo, desde un botón de depuración que vuelque el JSON): para cada fecha, `days[i].small.big`,
   `lock.*` y la celda de hoy. Anotarlo en `docs/qa/widget-7-dias.md`.
3. Cada día: captura poco después de las 00:00 y a las 08:00 de las seis familias; comparar con la respuesta.
4. Perturbaciones: día 2 reinicio; día 3 bajo consumo; día 4 cambio de zona (Madrid → Canarias → Madrid); día 5 modo
   avión a medianoche; día 6 cambio manual de fecha y vuelta.
5. **Caducidad:** en un dispositivo de pruebas, adelantar la fecha **61 días** respecto a `firstDate` (y también 60 días
   y 1 minuto): las seis familias muestran el aviso honesto y ningún turno. Volver a la fecha real: vuelven los datos
   (con `reloadAllTimelines`) o sigue el aviso hasta abrir la app; en ningún caso aparece un día equivocado.
6. Criterio: 7 de 7 días con el día correcto en todas las familias y dispositivos (iOS 17, 18, 26).

## 8. Preguntas abiertas para el lado Swift

1. **Zona horaria.** Este contrato fija las medianoches en la zona `timeZone` del JSON (la que tenía el móvil al
   publicar). Si el móvil cambia de zona con la app cerrada (Madrid → Canarias), el widget cambia de día a las 00:00
   de Madrid (01:00 en Canarias), mientras que la app usa el reloj del móvil. Alternativa B: usar siempre
   `TimeZone.current` al generar las entradas (coincide con la app) y confiar en que iOS recargue la línea de tiempo
   al cambiar la zona. La prueba del día 4 decide cuál es mejor en un iPhone real; el contrato se cambia con una línea
   (qué calendario se usa en el pseudocódigo) y sin tocar el JSON.
2. ¿`UserDefaults` aguanta bien ~110–125 KB leídos en cada `getTimeline`? Se espera que sí; si da problemas, mover el
   JSON a un archivo del contenedor (`containerURL(forSecurityApplicationGroupIdentifier:)`) con el mismo contenido.
3. Modos acentuado/vibrante de iOS 18: ¿cómo se ven los códigos sobre fondos de color teñidos? Decidir con capturas.
4. Etiquetas de accesibilidad: las frases completas ya llegan en la extensión opcional `descriptions` (sección 2). El futuro lector Swift debe usarlas y conservar compatibilidad cuando falten.
5. Android: hecho, ver la sección 9 (mismo JSON en `SharedPreferences` vía `home_widget`, `RemoteViews`, alarma de
   medianoche y WorkManager; el contrato de contenido es idéntico y solo cambia la política de refresco).

## 9. Android

Mismo JSON, mismas reglas de oro (la parte nativa no calcula turnos, ni formatea horas, ni traduce, ni elige colores)
y mismo aviso de caducado. Código en `app/android/app/src/main/kotlin/es/cuadrante/app/widget/`.

### Qué hay

| Pieza | Función |
|---|---|
| `CuadranteSmallWidgetProvider` (2×2) | `big` sobre el `tint` del turno, `detail`, `tomorrow` y la barra `bar` (una por turno). Muestra la **hora de inicio** en vez de «Esta noche · empieza en…» (esa cuenta atrás no se puede mantener exacta sin la app). |
| `CuadranteMediumWidgetProvider` (4×2) | `day.medium.cells`: siete celdas con código, `tint`, barras y hoy con anillo; festivo con el número en rojo. |
| `WidgetDayLogic` | La lógica de día pura (sin clases de Android, con pruebas JVM): elige la entrada de hoy, calcula la próxima medianoche y, para el widget del mes, escoge la cuadrícula y la celda de hoy (`monthIndex`, `todayCell`). |
| `CuadranteLargeWidgetProvider` (4×4) | `snapshot.months[day.large.month]`, `weekdayHeaders` y `day.large.todayCell`: título del mes («Octubre 2026»), cabeceras, 6×7 celdas con el número del día, el código de hasta **2 turnos** (lado a lado), el tinte del primer turno, una barra inferior por turno (hasta 2) y hoy con anillo; los días de otros meses con los colores `dim*` del estilo. Redimensionable hasta ~3×3 celdas. |
| `CuadranteAgendaWidgetProvider` (4×2, redimensionable) | «Próximos días»: hoy y los siguientes, hasta 14 días; filas completas según el espacio y tamaño de texto del lanzador. Fecha, ficha de color, código, horario e indicador de nota; tocar una fila abre ese día. |
| `CuadranteTwoWeeksWidgetProvider` (4×2) | «Dos semanas»: 2 filas de 7 días desde el lunes de la semana actual, incluso con domingo como inicio del mes en Ajustes. Día, color, código y hora compacta cuando cabe; cada celda abre su día. |
| `CuadranteFourWeeksWidgetProvider` (4×4) | «Cuatro semanas»: 4 filas de 7 días desde el lunes de la semana actual (28 días, igual de lunes aunque el mes empiece en domingo). Cabecera con el próximo libre de hoy cuando se conoce (extensión `nextOff`), número del día, el código y la barra de cada turno (hasta **2**, con `+N`), y debajo la **primera línea de la nota** o el clip cuando la nota no viaja; hoy con anillo y festivo en rojo. Cada celda abre su día. |
| `WidgetModelBuilder` | Lee el JSON y devuelve lo que se pinta (o el aviso). Nunca lanza: JSON ausente, roto, versión distinta de 1, 2 y 3 o un día incompleto dan el aviso. |
| `WidgetRenderer` | `RemoteViews` (los seis widgets). Colores del JSON; en Android 12+ con `setColorInt(claro, oscuro)`, así que el cambio de tema no necesita redibujar; antes se elige por `uiMode` al dibujar. **Todo dibujo fija la visibilidad del
aviso «Abre Turnly» y del contenido** (`WidgetRenderPlan`): el lanzador reaplica el `RemoteViews` sobre las vistas que ya
tiene si el layout es el mismo, y lo que dejó el dibujo anterior (aviso visible, contenido oculto) se queda si el nuevo no lo
cambia (H-T12-2). Fondo y textos neutros de `res/values(-night)/widget_colors.xml` (tokens de `docs/diseno.md`). |
| `WidgetScheduler` | Alarma de la próxima medianoche (+2 s) y tarea periódica de WorkManager (6 h). |
| `WidgetRefreshReceiver` | Redibuja todo y rearma la alarma. |
| `WidgetRefreshWorker` | Lo mismo desde WorkManager. |

**iOS: las URLs llevan `?homeWidget`.** El plugin `home_widget` solo entrega a Dart (por `widgetClicked` e
`initiallyLaunchedFromHomeWidget`, el mismo camino que en Android) las URLs de iOS que traen el parámetro `homeWidget`
(`isWidgetUrl` en su `HomeWidgetPlugin.swift`): el Swift del widget usa
`cuadrante://widget/day/<yyyy-MM-dd>?homeWidget`, `cuadrante://widget/month/<yyyy-MM>?homeWidget` y
`cuadrante://widget?homeWidget` (aviso de caducado). `widgetLinkTarget` ignora el parámetro (prueba en
`widget_links_test.dart`). El esquema `cuadrante` y `FlutterDeepLinkingEnabled = false` ya están en el `Info.plist` de
`Runner`, así que Flutter no pasa estas URLs a go_router. Sin el parámetro el toque abriría la app pero no el día.

Los enlaces `cuadrante://` no llevan datos y no disparan acciones: cualquier app puede abrirlos. Nunca añadas una acción con efectos a estos enlaces.

Los nuevos widgets usan `cuadrante://widget/day/<yyyy-MM-dd>?homeWidget`, y el aviso
`cuadrante://widget?homeWidget`, por el mismo canal de `home_widget`.

### Agenda, dos semanas y cuatro semanas (Android, 25-oct / UW, 2-nov)

Los tres se añaden desde el selector de widgets del lanzador y desde Ajustes › Añadir widget. Tienen descripción y
vista previa propias y textos en es, ca, gl, eu y en. Usan los mismos fondos, tintes, tipografía e indicadores de hoy
de los widgets anteriores, con tema claro/oscuro. Las filas y las celdas se añaden con `RemoteViews.addView`, sin
colecciones ni servicios adicionales. El plan de filas se calcula por instancia al actualizar y redimensionar;
una instancia más alta puede enseñar más días que otra del mismo proveedor.
En días con varios turnos, la agenda añade fichas con código y hora y las dos semanas y las cuatro semanas apilan
hasta dos bandas.
Si el primer día de agenda o una celda no admiten todos los turnos completos, el último código lleva `+N` con el
número restante; el texto de accesibilidad conserva todos los turnos saneados y sus horas. Las fechas estrechas
se ajustan al ancho; los rangos de hora de dos semanas se muestran enteros o se ocultan cuando no caben.

El de **cuatro semanas** (UW, 2-nov) es un 4×4 con diseño fijo (`widget_four_weeks.xml`: cabecera opcional del próximo
libre, 7 cabeceras y 4 filas) que el renderizador rellena con 28 celdas `widget_four_weeks_cell`. Cada celda lleva el
número del día, el turno (código, tinte del primero y una barra por turno, hasta 2 con `+N` como en dos semanas) y, si
la fecha tiene nota que viaja, su primera línea (una línea, recortada con puntos suspensivos); si la nota no viaja pero
el día tiene `hasNote`, en su lugar va el clip. La cabecera dice el próximo libre de hoy (extensión `nextOff`); sin
ninguno, no se enseña. Hoy lleva anillo y el festivo el número en rojo. Es redimensionable hasta unas 3×3 celdas, como
el del mes: las cuatro filas y las siete columnas se reparten el espacio que dé el lanzador. Cubre los 28 días desde
el lunes de la semana actual, con un toque por celda que abre su día.
No hay un interruptor en Ajustes para la nota del widget: se enseña siempre la primera línea (ver la duda en el informe).

Los seis proveedores están en `WidgetRenderer.providers`: alarma de medianoche, WorkManager, cambios de reloj,
zona, reinicio y republicación Dart actualizan todos juntos. No hay un segundo planificador. El anillo y la agenda
se desplazan al cambiar hoy; el lunes las cuadrículas de dos y cuatro semanas avanzan siete días. Se mantienen las
limitaciones de puntualidad de Android sin permiso de alarmas exactas descritas más abajo.

Pruebas Dart: rango auxiliar completo a lo largo de los 60 días, cambio de año, horas partidas, notas sin contenido,
ausencias neutras, hash, ida y vuelta v2 y lectura/recodificación de `widget_snapshot_v1.json` sin cambios. Para el
widget de cuatro semanas (`widget_four_weeks_test.dart`): 28 días desde el lunes, la extensión `notes` (primera línea,
fuera en días de salud) y `nextOff`. Los JSON de prueba (`widget_snapshot.json`,
`widget_snapshot_month_change.json` y `widget_snapshot_four_weeks.json`) los escribe el constructor de Dart y
`widget_android_fixture_test.dart` falla si dejan de coincidir.
Pruebas JVM: selección de rangos, lunes incluso con el mes en domingo, medianoche, privacidad, vigencia, filas que
caben y visibilidad al pasar de caducado a contenido; y `WidgetFourWeeksTest` (28 días lunes primero, cabecera del
próximo libre, primera línea de la nota, ausencias que no filtran el texto, payload manipulado y vigencia).
Quedan para dispositivo: medidas del lanzador, legibilidad,
redimensionado, toques en frío/caliente y el protocolo de siete días, ahora con los seis widgets.

Un toque abre la app en ese día: `cuadrante://widget/day/<yyyy-MM-dd>` (la celda de la tira y la del mes llevan su propio
día; el aviso de caducado abre la app sin día). La cabecera del widget del mes abre ese mes: `cuadrante://widget/month/<yyyy-MM>`
(la app muestra el mes en el calendario, sin hoja de día). `WidgetHost` lo recibe por `home_widget` y abre el detalle del día
(`widget_links.dart`). El enlace de un día o un mes nombra el calendario que enseña el widget
(`?calendar=<calendarId>`, o `&calendar=` tras `?homeWidget`; en Kotlin, `WidgetLinks.forCalendar`): antes de abrir, la
app cambia a él si estaba en otro (y se queda en él), aunque el principal haya cambiado desde que se dibujó. Si ese
calendario ya no existe o está archivado, no se abre ningún día. Un enlace sin `calendar` (widgets dibujados por una
versión anterior, y los de iOS) va al **principal**. Antes de cambiar de calendario se guarda lo que estuviera a medias
en el detalle del día abierto, en el calendario que se deja. Un enlace que no es nuestro se ignora; durante el primer uso no se interrumpe. Un día o un mes
a más de 50 años de hoy (`0000`, `9999`...; `maxLinkYearsFromToday`, con «hoy» de `clockProvider`) también se ignora: la app
se abre en hoy. Igual para `?mes=` de `/resumen` y `/comparar` (`parseMonthParam`).

### Widget del mes (4×4): por qué una cuadrícula fija y no una colección

El mes se pinta con un diseño fijo (`widget_month.xml`: título, 7 cabeceras y 6 filas) al que el renderizador le añade las
42 celdas con `addView`, igual que la tira del mediano. Se descartó `GridView` con `RemoteViewsService`: (1) cada
redibujado es un único `updateAppWidget` con todo dentro, así que a medianoche, con la app cerrada, es la misma operación
simple que en los otros dos widgets; una colección necesita un servicio y un `notifyAppWidgetViewDataChanged` que
también tendrían que leer el reloj y que pueden llegar tarde o no llegar, dejando ayer o el mes anterior en pantalla;
(2) los datos ya están en el JSON, sin fábricas ni adaptadores que mantener; (3) son solo 42 celdas (unos 13 `View` cada
una, profundidad 8, muy por debajo de los límites de `RemoteViews`).

El mes y la celda de hoy salen del reloj en cada dibujado (`WidgetDayLogic.monthIndex` y `todayCell`): el puntero del día
(`Day.large`) se usa si es correcto y, si no, se busca por clave `yyyy-MM` y por fecha; si el mes de hoy no está en
`months`, o la cuadrícula no tiene 42 celdas, sale el aviso «abre la app» y nunca un mes equivocado. A medianoche el
anillo de hoy se mueve y, el día 1, aparece el mes nuevo de `months` (las cuadrículas de los meses que tocan los 60 días
ya vienen en la instantánea). El aviso de caducado es el mismo que el de los otros widgets.

### Cómo se garantiza que no se queda en ayer

1. **Cada dibujado lee el reloj.** `WidgetModelBuilder.build` toma la fecha local del dispositivo *en ese momento*
   (`ZoneId.systemDefault()`), busca esa fecha en `days[].date` y pinta esa entrada; nunca «el primer día» ni un día
   recordado de otro dibujado. Si la fecha no está (antes de `firstDate`, después de `lastDate`, o falta en la lista),
   pinta `staleTitle` / `staleBody` y ningún turno. Por eso **cualquier** disparador, aunque llegue tarde, enseña el día
   correcto.
2. **Alarma de medianoche.** Tras cada dibujado se arma una alarma `RTC_WAKEUP` para la medianoche local siguiente
   más 2 s (el comienzo del día sale de las reglas de la zona, no de sumar 24 h: los días de 23 y 25 h y las zonas sin
   medianoche en el cambio de hora están cubiertos por pruebas). Exacta (`setExactAndAllowWhileIdle`) si el usuario
   concede «Alarmas y recordatorios» (`SCHEDULE_EXACT_ALARM`, ya declarado para las alarmas de turno); si no,
   `setAndAllowWhileIdle`, y el sistema la puede retrasar hasta una hora (`dumpsys alarm` muestra `window=+1h`; una
   ventana más estrecha con `setWindow` la ignora). Ver `docs/preguntas.md`, pregunta 14.
3. **Avisos del sistema**, en el manifiesto: `TIME_SET`, `TIMEZONE_CHANGED`, `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED` y
   `SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` redibujan y rearman la alarma (que se pierde al reiniciar). Se
   declara también `DATE_CHANGED`, pero **no llega** a receptores del manifiesto en Android 16 (medido en el
   emulador: el sistema solo lo entrega a receptores registrados con el proceso vivo); no se cuenta con él.
4. **WorkManager** cada 6 h (`WidgetRefreshWorker`) y `updatePeriodMillis` de 30 min: redes de seguridad por si la
   alarma se perdió (un gestor de batería agresivo, una parada forzada que luego se deshace).
5. **La app**, al abrir, al volver a primer plano y a medianoche si está abierta, republica y pide la actualización
   (la tabla de la sección 5).

Una parada forzada desde Ajustes borra las alarmas y las tareas hasta que se abre la app o llega un aviso del
sistema: es una limitación de Android, igual que para todos los widgets.

**Zona horaria (pregunta 1 de la sección 8):** Android usa la zona *actual* del dispositivo (alternativa B). Con un
cambio de zona, `TIMEZONE_CHANGED` redibuja y el widget coincide con el reloj y con la app; `timeZone` del JSON solo
dice para qué zona se generó.

### Pruebas

- Kotlin (`./gradlew :app:testDebugUnitTest`, en `app/android`): `WidgetDayLogicTest` (medianoche, el último segundo
  del día, los 60 días hora a hora, días de 23 y 25 h, zona sin medianoche, cambio de zona, caducado antes y después;
  elección de mes y de celda de hoy), `WidgetModelBuilderTest`, que lee `src/test/resources/widget_snapshot.json`, y
  `WidgetMonthTest` (widget del mes: 42 celdas, hoy, cambio de mes el día 1, semana en domingo, colores `dim*`, hasta 2
  turnos por celda, aviso, punteros dañados), que añade `widget_snapshot_month_change.json` (cinco días a caballo del 1
  de noviembre con semana en domingo), y `WidgetFourWeeksTest` (cuatro semanas: 28 días lunes primero, cabecera del
  próximo libre, primera línea de la nota, ausencias que no filtran texto, payload manipulado y vigencia), que añade
  `widget_snapshot_four_weeks.json` (35 días de línea de tiempo y 62 auxiliares, con dos notas y un próximo libre). Esos JSON los escribe el constructor de Dart y
  `test/features/widget/widget_android_fixture_test.dart` falla si dejan de coincidir
  (`UPDATE_WIDGET_FIXTURE=1 flutter test test/features/widget/widget_android_fixture_test.dart` los regenera).
- Dart: `widget_publisher_test` (capa `home_widget` simulada), `widget_sync_service_test` y `widget_host_test`
  (arranque, vuelta, cambios con espera, medianoche, fecha cambiada a mano, zona, calendario principal, toques).
- Emulador: `tool/qa/widget_android.sh` (W01–W06, `docs/qa.md`).

### Prueba de 7 días en Android (manual, antes de publicar)

Dispositivos: Android 13, 14, 15 y 16 (al menos uno Samsung y uno Xiaomi o similar, con su ahorro de batería).

1. Instala la build, añade los seis widgets (Ajustes › Añadir widget), concede «Alarmas y recordatorios» y **sácala de
   recientes**. No abras la app en 7 días. Anota antes, de `HomeWidgetPreferences` (build de depuración, `run-as`) o de
   un botón de depuración, la etiqueta esperada de cada fecha.
2. Cada día: captura a las 00:05 y a las 08:00; deben decir el día de ese momento. Un día a las 00:00:30 también.
3. Perturbaciones: día 2 reinicio; día 3 ahorro de batería y modo ahorro extremo; día 4 cambio de zona (Madrid →
   Canarias → Madrid); día 5 modo avión a medianoche; día 6 cambio manual de fecha y vuelta; día 7 «optimización de
   batería» de la app activada.
4. **Caducidad:** adelanta la fecha 61 días (y 60 días y un minuto) respecto de `firstDate`: aviso honesto en los seis
   widgets, ningún turno. En los de mes y cuatro semanas, además, el día 1 de un mes que cae en esos 60 días el título y
   la cuadrícula cambian solos. Vuelve a la fecha real: reaparecen los días.
5. Criterio: 7 de 7 días con el día correcto (y el mes correcto en los 4×4) en los seis widgets en todos los dispositivos. Un widget que tarde más de 1
   minuto en cambiar sin el permiso de alarmas exactas se anota (límite conocido); con el permiso es un fallo.
