**English** · [Español](README.es.md) · [Català](README.ca.md) · [Galego](README.gl.md) · [Euskara](README.eu.md)

<p align="center">
  <img src="docs/readme/en/header.png" alt="Turnly — Your shifts at a glance. Free, no ads, offline." width="1024">
</p>

# Turnly

Formerly called Cuadrante.

[![Code: MIT](https://img.shields.io/badge/Code-MIT-4B4FD1)](LICENSE)
[![Content: CC BY-SA 4.0](https://img.shields.io/badge/Content-CC_BY--SA_4.0-4B4FD1)](LICENSE-CONTENT.en.md)
[![Version](https://img.shields.io/github/v/release/dferrandizmont/turnly?include_prereleases&label=version&color=4B4FD1)](https://github.com/dferrandizmont/turnly/releases)
[![Downloads](https://img.shields.io/github/downloads/dferrandizmont/turnly/total?label=downloads&color=4B4FD1)](https://github.com/dferrandizmont/turnly/releases)
[![Buy Me a Coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/danielmf.dev)

A shift calendar for people who work shifts in Spain: healthcare, police,
firefighters, industry, hospitality or any other sector. Set up mornings,
afternoons, nights, on-call shifts and days off, and see your next shift at a
glance. Five languages: Spanish, Catalan, Galician, Basque and English.

**Free · No ads · No account · Works offline · Open source**

Every feature is included: no Pro tier and no in-app purchases.

## Download

<p>
  <a href="https://play.google.com/store/apps/details?id=es.turnly.app"><img src="https://img.shields.io/badge/Google_Play-Download-414141?logo=googleplay&amp;style=for-the-badge" alt="Get it on Google Play"></a>
  <a href="https://github.com/dferrandizmont/turnly/releases"><img src="https://img.shields.io/badge/Available_on-GitHub-181717?logo=github&amp;style=for-the-badge" alt="Available on GitHub"></a>
  <a href="https://apps.apple.com/es/app/turnly-cuadrante-de-turnos/id6832554552"><img src="https://img.shields.io/badge/App_Store-Download-0D96F6?logo=appstore&amp;style=for-the-badge" alt="Available on the App Store"></a>
</p>

Android is on Google Play; iPhone and iPad are on the App Store. Light and dark themes.

**Did you use the previous Android app?** Turnly is now a new app (`es.turnly.app`) and it does not update the old one (`es.cuadrante.app`); both can be installed side by side. In the old app go to Settings › Backup and tap “Save a backup outside Turnly”, then use “Import file” in the new one. Set up widgets and alarms again and uninstall the old app.

<details>
<summary>Install from Google Play</summary>

Turnly is on Google Play for everyone:

1. Open [Turnly on Google Play](https://play.google.com/store/apps/details?id=es.turnly.app) on your phone or computer.
2. Install the app. It updates itself.

Feedback to turnly@mainshai.com.

</details>

<details>
<summary>Install the APK from GitHub</summary>

Or download the APK of the [latest release](https://github.com/dferrandizmont/turnly/releases) and install it by hand (allow installs from unknown sources). Since 0.8.3 it is signed with the same key as the Google Play version, so within the same package (`es.turnly.app`) you can move between Google Play and the APK without uninstalling and without losing anything; Android only refuses to go back to an older version. To move from `es.cuadrante.app` to `es.turnly.app`, follow the export and import steps above. The versions published before 0.12.1 belong to the previous app (`es.cuadrante.app`); see the note above to move your data.

</details>

## Screenshots

<p>
  <a href="docs/readme/en/01-mes.png"><img src="docs/readme/en/01-mes.png" width="19%" alt="Painted month and next shift card"></a>
  <a href="docs/readme/en/02-lista.png"><img src="docs/readme/en/02-lista.png" width="19%" alt="The same month in List view, with shift codes and full times"></a>
  <a href="docs/readme/en/03-pintar.png"><img src="docs/readme/en/03-pintar.png" width="19%" alt="Paint mode with the shift palette"></a>
  <a href="docs/readme/en/04-rotaciones.png"><img src="docs/readme/en/04-rotaciones.png" width="19%" alt="Rotation wizard: the day of the cycle you start on, before applying"></a>
  <a href="docs/readme/en/05-horas.png"><img src="docs/readme/en/05-horas.png" width="19%" alt="Monthly summary of worked, night and public holiday hours"></a>
</p>

<details>
<summary>More screenshots</summary>

<p>
  <a href="docs/readme/en/06-festivos.png"><img src="docs/readme/en/06-festivos.png" width="19%" alt="Public holidays by country, region and town"></a>
  <a href="docs/readme/en/07-mes-oscuro.png"><img src="docs/readme/en/07-mes-oscuro.png" width="19%" alt="The same month in the dark theme"></a>
  <a href="docs/readme/en/08-vacaciones.png"><img src="docs/readme/en/08-vacaciones.png" width="19%" alt="Vacation and leave balances, with the days left and the ones carried over"></a>
  <a href="docs/readme/en/09-cambios.png"><img src="docs/readme/en/09-cambios.png" width="19%" alt="Swap book with each colleague's balance and the shifts of every change"></a>
  <a href="docs/readme/en/10-primer-uso.png"><img src="docs/readme/en/10-primer-uso.png" width="19%" alt="First screen of the first run, with three ways in: import, use a rotation or paint by hand"></a>
  <a href="docs/readme/en/11-widgets.png"><img src="docs/readme/en/11-widgets.png" width="19%" alt="The «Add widget» gallery with your real shifts: small, agenda, medium and more"></a>
</p>

</details>

Tap a screenshot to enlarge it. Real screens with made-up data, generated by
[Flutter tests](app/test/store/).

## Features

- **Month, rotation, agenda and summary.** A bottom bar (Month · Rotation ·
  Agenda · Summary) and a foldable Today card with your next shift, next day off
  and work streak. Every shift shows its colour, code and times, in a grid or a
  list, with an annual view and daily notes. A strip under the month shows its
  shifts, hours against your goal and next day off; tap it for that month's summary.
- **Paint shifts and rotations.** Tap or drag across days, double shifts, copy,
  paste, undo and redo. A rotation wizard with a preview covers rotating shifts,
  24/72, 4×4, 6×4, 5×2, 2-2-3, “2 and 2”, “3 and 1” and your own patterns.
  Choose the work shift for the two new rotations. Shift types, colours, icons
  and times are editable.
- **Public holidays by country.** Spain with its regions and municipalities, plus
  21 more countries (Portugal, Brazil, Latin America, Europe, the United States
  and Canada), all offline, and your own holidays. What is covered and where
  each date comes from: [HOLIDAYS.md](HOLIDAYS.md).
- **Alarms, widgets and Do Not Disturb.** An alarm per shift type, note reminders
  and Android widgets, including a four-week one. They show overtime and early
  leave; the seven-day widget totals its hours. On Android, “Silence the phone
  on my shifts” mutes it while you work. Timing depends on system permissions and
  restrictions. iPhone has widgets too, on the home and lock screens.
- **Backup, reports and the phone calendar.** Automatic local backups and, on
  Android, a daily copy to a folder you choose (Drive, Dropbox, OneDrive or the
  phone), with a restore preview and “Test restore”. PDF and CSV reports of a
  month or any dates, “Keep up to date” to follow your shifts in the phone
  calendar, and import from LRHSoft, `.ics`, CSV and the phone calendar.
- **Hours, money and leave.** Worked, night and public holiday hours, early leave
  and overtime by blocks, with types and rates; choose whether each type counts
  toward your hours goal. Summary and PDF reports show your longest run of days
  worked in a row. Night and holiday allowances per hour; estimated gross and net pay
  with the withholding you set. Vacation and leave balances per year and type,
  with the days carried over and the days left.

<details>
<summary>More features</summary>

- **Rotation from the day.** Start, end or resume your rotation from the details
  for a selected day, with an explanation of what changes and the option to undo it.
- **Swap book.** Log a shift you gave to or received from a colleague, see their
  balance (“They owe me 2 shifts”, “I owe them 1 shift”), the state and shifts of
  every change, and apply it to the calendar with one undo.
- **Attachments and tasks.** Under a day's “More options”, “Attachments” keeps its
  photos, drawings and files, and “Tasks” is its checklist, each with one undo.
- **Compare calendars and phone appointments.** Up to six calendars side by side,
  and your phone's appointments next to your shifts; Turnly only reads them.
- **Appearance.** Accent colours, ready-made palettes, a calendar background
  picture, the first line of a note in the month cell, a click when you paint and
  a bigger shift code.
- **Multiple calendars.** As many as you want, each with its own rotations and days.
- **Accessibility.** Language picker, screen-reader support, larger text and shifts
  that never rely on colour alone.

</details>

## Privacy

Shifts and settings are stored on your phone. No server of ours, analytics,
tracking or crash-report uploads. It asks for **calendar** access to import or
export, and **notification and alarm** permissions for reminders.

<details>
<summary>Permissions and backups</summary>

It does not request location, contacts, camera or microphone access.

Google or Apple system backups can include your data, including absences.
Exporting to a synced calendar or sharing a backup sends data to the destination
you choose. The `.turnly` backup file is not encrypted.

</details>

[Website](https://turnly.mainshai.com/en/) · [Privacy policy](https://turnly.mainshai.com/en/privacy/) ·
[Technical details](docs/privacy.en.md) · Support: **turnly@mainshai.com**.

## What's new

- **1.4.2 (1 Jan 2027):** Privacy: month and year pictures no longer show absences, and PDF and CSV reports only include money if you turn on estimated earnings. Phone calendar: "Keep up to date" and "Include absences" always keep your choice, and two phones no longer erase each other's shifts in a shared calendar. Import: every day keeps its own hours, including a moved day of a series. Also: fixes for restoring backups, alarms, the widget and extra hours after a 24-hour shift.
- **1.4.1 (17 Dec 2026):** Holidays: 2027 local holidays for more than 7,000 towns in every region, taken from the official bulletins and shown in your language. If yours is missing, you can add them by hand. Backup: saving a copy outside Turnly no longer shows "There are new changes" or makes an extra copy. Notes: attached pictures use much less memory. Also: money fields stay above the keyboard in landscape, and after saving a swap you see the notice with Undo.
- **1.4.0 (10 Dec 2026):** New: Settings and Backup tell you when you last saved a backup outside your phone. After 30 days, a card on the month offers to save one (choose 14, 30 or 60 days, or never). A backup you export and the automatic folder backup both count. Also: the notice for an applied swap takes less room, the day's Undo arrow works after applying one, the Agenda keeps your search and Help explains more.
- **1.3.2 (4 Dec 2026):** 2027 local holidays for Huesca, Teruel, Zaragoza, Santander, Pamplona, Alicante, Castellón de la Plana, València, Ceuta and Melilla, taken from each official bulletin. Catalonia, Madrid and Castilla-La Mancha have not published theirs yet: the app tells you when your town's are missing.
- **1.3.1 (30 Nov 2026):** Turnly leaves testing on Google Play and is now available to everyone, with the same version on Android, iPhone and iPad. A day that an applied swap left empty counts as your next day off in the month's summary strip. With the largest text, the first-use titles keep their question mark with the last word. On iPhone, with the largest text sizes, the small marks of a day no longer cover its number. In landscape with two calendars, the side pane shows the date and the calendar's whole name. With a screen reader, Summary reads the period total once. In Catalan and Basque the month's summary strip shows whole. On iPhone and iPad, the date buttons of the swap form and "Mark as returned" open the app's own date sheet. New home page at turnly.mainshai.com.
- **1.3.0 (26 Nov 2026):** iPhone and iPad get everything from Android 0.12.1 and 0.13.0: create your own cycle during setup, the new sheet for the start day, swaps that also change your schedule and show a mark in the month, “Shifts worked” through yesterday with planned shifts apart, and the large-text and landscape fixes. The app upgrades its database after an automatic backup; your data is kept.
- **0.13.0 (26 Nov 2026):** Android: Days held by an applied swap show a mark in the month and say who the swap is with in their detail. If something is missing when you save a swap, the sheet takes you to that field, and notices no longer cover “Apply to the schedule”. The month summary strip is always shown under the days. Summary, first use, the day pane and the pay template read better with large text and in landscape. 2- and 3-day shortcuts when you build your own cycle.
- **0.12.1 (23 Nov 2026):** Android: new app on Google Play (`es.turnly.app`); save a backup in the old one and import it here. During setup you can create your own cycle or adjust a catalogue rotation. The start day of a rotation is chosen in a new sheet with shortcuts for last Monday and today. In Summary, “Shifts worked” shows shifts through yesterday, with planned shifts shown separately. Saving a swap can also change your schedule; if the swap has shifts that can be applied, you see “Applied” or “Not applied” next to its debt state. Region names appear in the app’s language. With large text, the buttons of the setup steps, the swap form and the “Apply” button in Allowance template stay within reach.
- **0.12.0 (21 Nov 2026):** Android: five ready-made rotations in the catalog: 4 on, 4 off with nights; 24/48 guard; 6 on, 6 off; 7 on, 7 off; and 14 on, 14 off. In the last three, you choose your work shift. The bottom bar stays on Rotation, Agenda and Summary, so you can switch between them without going back to the month. “Rotation” always opens “My rotations” and, if you have none yet, offers “Apply pattern”.
- **0.11.4 (19 Nov 2026):** Android: In “Start the rotation here”, choose the cycle day for that date on the numbered strip. On phones in landscape or with large text, the wizard header scrolls with the step. In “Weeks per shift”, the list stays still when you choose a shift. On tablets, if “Create my own” has only a few blocks, the shift palette sits right below them. With very large text, the digits of each date in “Upcoming days” stay on one line. Shift times fit in the small widget preview. On tablets, opening “Agenda” from the side rail no longer shows a back arrow. The month summary sits just below the calendar, and “Create and share” stays in view as you scroll through the report options.
- **0.11.3 (19 Nov 2026):** Android: the month preview during setup shows the shift hours for the profession you choose. On tablets, the amount field comes back into view above the keyboard when you rotate the tablet, and open sheets follow the system’s light or dark theme. With large text, a new block’s title stays in view. With very large text, the “Today” card takes up less space. VoiceOver and TalkBack announce each button name once (“Undo”, “Clear the cycle” and “Back”).
- **0.11.2 (17 Nov 2026):** Android gets the fixes from 1.2.1 for the rotation builder and issues with very large text. “Other number” selects the current duration, “Undo” restores the selected block, and a warning shows the maximum hourly rate. Text in Catalan, Galician and Basque has also been corrected.
- **1.2.1 (17 Nov 2026):** iPhone and iPad: fixes for very large text (the rotation builder, the “Today” card, the keyboard’s “Done” bar, question titles, the note in the month), the iOS time wheel for overtime, a clearer “Your cycle” strip and a warning when an hourly rate hits its maximum.
- **1.2.0 (16 Nov 2026):** iPhone and iPad get everything from 0.10.1, 0.11.0 and 0.11.1: notes in the month on iPhone, long rotations in blocks with the “Weeks per shift” template, the numbered cycle strip and whole-month previews, “Rate Turnly” in Settings and the large-text fixes.

See [CHANGELOG.md](CHANGELOG.md) or the [releases](https://github.com/dferrandizmont/turnly/releases).

## Contributing

Bug reports, ideas and translations are welcome. How to build, test and
contribute: [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Code: [MIT](LICENSE), Copyright (c) 2026 Daniel Mont Ferrandiz. Original content:
[CC BY-SA 4.0](LICENSE-CONTENT.en.md). Official holiday sources and third-party
materials keep their own terms, detailed in those licences.

To report a vulnerability: [SECURITY.en.md](SECURITY.en.md).
