# Turnly privacy policy

Last updated: 1 January 2027 · version 2027-01-01

Courtesy translation. The Spanish version ([politica-privacidad.md](politica-privacidad.md)) is the one that
applies.

Turnly is a shift-work calendar app for shift workers in Spain. It is an independent app: not created, reviewed
or endorsed by any company, public body or union.

Summary: **you have no account, there is no server of ours and your shifts stay on your phone.** The app is entirely
free and open source, and sends no data or crash reports to anyone. The only things that can take your data off the
phone are the backups of your Google or Apple account, the daily copy in the folder you choose (on Android, if you
turn it on) and the files or calendars you choose to export, and you control those. If you write to us, Cloudflare forwards your message to Gmail, and a copy is kept in Proton. We send replies
through Cloudflare with no open or click tracking (details in “If you write to us”).

## 1. Data controller

- Controller: Daniel Mont Ferrandiz
- Contact email: turnly@mainshai.com

## 2. What data is processed

### Data that stays on your phone (we never receive it)
Your calendars, shift types, rotations, day changes, notes, reminders, overtime, absences (holidays, personal days,
leave and sick leave), public holidays, region and municipality, hourly rate and settings are stored only in a local
database on the device. Official holidays ship inside the app and everything works offline. There is no sync and no
copy on any server of ours.

**Your sick leave is health data.** We never receive it: there is no server, no analytics and no shared calendar.
Alarms do not ring on absence days, and a note reminder on an absence day does not show the note's text, so none of
that reaches the lock screen. Bear in mind, though, that:

- the today, week and month widgets show the day's shifts on your home screen, including an absence with the code
  and colour you gave it, and their screen-reader description names them. The agenda and two-week widgets only say
  "Absence". The text of your notes never goes to the widget;
- absences, sick leave included, are part of your backups (see below), like the rest of your shifts.

### Backups
The app makes **automatic backups on your own phone** and lets you **export a backup to a `.turnly` file**
(Settings › Backup; older `.cuadrante` backups can also be opened) to keep wherever you like or move to another phone, and restore it later. That file contains your
shifts, notes and absences, carries no identifier and is not encrypted; you keep and control it: the app only hands
it to the app you pick in the system share sheet. What you do with it afterwards (upload it to your cloud, send it by
WhatsApp or email...) is outside the app. When you open a `.turnly` or `.cuadrante` file, nothing is restored until you confirm.

**Daily copy in a folder (Android only).** If you turn it on in Settings › Backup › “Automatic backup to a folder”, you
choose a folder with the system picker (one on the phone or the SD card, or a cloud service's folder if its app offers
it in that picker; not all of them do). The app leaves a `.turnly` copy in it when you choose it and, after that,
roughly once a day if something has changed since the last one (the system decides when), plus another after your
changes while the app is open (at most every 6 hours) and when you tap “Back up to the folder now”. It is the same file
you export by hand: it holds your whole schedule, with notes, their attachments and absences, sick leave included, and
it is not encrypted. It is off by default: nothing is copied until you choose the folder. Turnly only has permission
for that folder, sees no account and sends nothing on its own: if the folder belongs to a cloud service, that service
uploads the copy, under its own terms. The app keeps the last 10 copies and deletes older ones; it only writes, reads
and deletes its own files (`turnly-auto-…`); of anything else in the folder it only sees the name, size and date, and
never opens, changes or deletes it. If you tap “Stop backing up to this folder”, the app stops copying and gives the
permission back, but the copies already in the folder are not deleted, just as with “Delete everything and start over”
or when you uninstall the app. If you choose another folder, the copies in the previous one are not deleted either. If
you do not want them, delete them yourself. Which folder you chose and its permission stay on the phone and are not
part of the system backup.

**System backup.** On Android 9 or later, if Google backup is on and your phone has a screen lock, the system
periodically uploads the app's database, backups and attachments to your Google account, end-to-end encrypted with
that lock (neither Google nor we can read them). Without a screen lock, Turnly is left out of that backup. When you
set up a new phone, the system can also move the data straight from the old phone to the new one. On Android 7 and 8,
Turnly does not use the system backup. On iPhone, the database is part of the device backup (iCloud or computer).
You manage those backups with your Google or Apple account and can turn them off in the system settings; the app
sends nothing on its own and keeps no backup of its own in iCloud.

### Phone calendar
Only if you ask. Import and export happen at the moment you ask; "Keep up to date" and "Phone events" keep using the
calendar while they are on, and you can turn them off at any time:

- **Import** reads the events of the calendar you choose (or of an `.ics` or CSV file, or a backup from another
  shift app) to suggest shifts or public holidays. They are read and grouped on your phone, and only what you accept
  is saved.
- **Export** writes your shifts (name, code and hours, plus a technical line Turnly uses to recognise its own events;
  never notes or amounts) to the phone calendar you choose or to a new one called "Turnly". **If that calendar syncs
  with an account** (Google, iCloud, Exchange...), your shifts will also appear in that account: the system uploads
  them, outside the app's control. The screen warns you. Absences and days off are not exported unless you turn on
  their switches for that calendar.
- **Keep up to date** repeats that export on its own every time your shifts change and when you open the app or come
  back to it, with the options you have chosen, in the phone calendar you chose: from a week ago to the next three
  months. It only changes or deletes the events Turnly created. If you turn it off, it stops and the events already
  there stay.
- **Phone events** reads the events of the calendars you choose, each time you open the month, the day or the agenda,
  to show them next to your shifts. It only reads them on your phone, does not store them and does not change them.
  It stops when no calendar is chosen.

The calendar permission is requested when you start using one of these features, never at launch. The app schedules
no background tasks for the calendar: it only reads or writes it while the app is open, and never touches it while
the app is closed.

### Permissions
Besides the calendar, the app asks for **notifications** and **alarms and reminders** permission when you enable
shift alarms or a note reminder, so they ring on time and the widget changes day at midnight. If you decline, alarms
may ring late. It does not ask for location, contacts, photos, camera, microphone or general storage access, and the
published Android version has no network permission.

### Communications
The app transmits no shifts, identifiers or crash reports. It uses no purchases, ads or analytics. Errors are handled
on the device only.

**Store ratings.** Now and then, after you apply a rotation or paint days, Turnly may ask the store (Google Play or the
App Store) to show you its window to rate the app; the store decides whether to show it. You can also open Turnly's
store page from Settings › Help › “Rate Turnly”. For this the app uses the Google Play review library on Android and
the system feature on iPhone and iPad. Turnly only tells the store which app it is: it passes none of your shifts or
any other data of yours, and does not know whether you rated the app or what you wrote. You write your rating and
review in the store's window and Google or Apple receives them, with your store account and under their terms. To
decide when to ask, the app keeps on the phone the day you first opened it, how many days you have opened it, and how
many times, when and with which version it asked for a rating. These counters are not in the `.turnly` file and Turnly
sends them to no one; they sit in the app's database, so they only leave the phone inside the system backup, if you
have it on (see “System backup”).

If you tap "Privacy policy" in Settings › Help, this page opens in your external browser. The browser connects to
the website; Turnly sends it none of your shifts, notes or absences.

### Data NOT processed
- The app does not ask for or store your name, email, phone, ID number, date of birth or employer details.
- In the app and on the website there are no analytics, no ads, no personalised advertising and no cross-app
  tracking. Support email has its own section (“If you write to us”).
- We do not access your location, contacts, photos, camera or microphone.
- We do not receive your shifts, notes, absences or hours.

### If you write to us
"Help and contact" (Settings) shows you the support address to copy so you can write from your own mail app, with
the app version if you want to attach it. The app opens no mail client and sends nothing by itself. Do not send us
`.turnly` or `.cuadrante` backups or screenshots with real shifts, notes or absences: made-up data is enough to fix a
bug.

If you write to turnly@mainshai.com (or to dev@mainshai.com, the address of the first versions), we use your email
address, your name if you give it and what you tell us to reply and deal with your question. If you exercise a data
protection right, we process your request to meet our obligations under the GDPR (art. 6(1)(c)). If we need to keep a
conversation for a legal claim, we do so for as long as necessary for our legitimate interest in establishing,
exercising or defending that claim (art. 6(1)(f)). These providers are involved along the way:

- **Cloudflare** (Cloudflare, Inc., United States) receives your message at our domain and forwards it straight away
  to our mailbox, and it also sends our replies. It does not keep the messages once they are delivered, but it does
  keep a technical log of each forwarded message and each reply (sender, recipient, subject, date, authentication
  checks and delivery result). We can look at that log for 30 days; Cloudflare does not publish how long it keeps it or
  whether it can be deleted sooner. If you ask us to delete your data, we will also pass the request on to Cloudflare
  and tell you the result. Cloudflare also processes the email in the United States.
- **Google** (Gmail; Google Ireland Limited) is the mailbox where we read your message, store our replies and keep the
  conversation. Google may also process this data in the United States.
- **Proton** (Proton AG, Switzerland) keeps a copy of the messages we receive, as a backup. We do not reply from it.

We do not add invisible images to our replies, or links that record whether you open them or click them, and,
according to its documentation, neither does Cloudflare.

We keep the conversation in Gmail (and in the mail program on our computer, which syncs with Gmail) and the copy in
Proton for at most one year after the last message of the conversation, unless we need to keep them longer to deal
with a complaint or claim. We run a clean-up every three months, and each one deletes whatever would turn one year old
before the next clean-up. If we stop using any of those services, we delete whatever is in it. If you ask us to delete
your messages sooner and the right to erasure applies, we delete them from all of them. If we need to keep any data, we
will explain what we keep and why.

Until 20 November 2026 this policy said that we sent replies through Brevo (Sendinblue SAS, France) and, from 20
November to 1 December 2026, through Resend (Plus Five Five, Inc., United States). Neither was ever used to send a
reply to anyone who wrote to us, only our own test emails. We no longer use either of them for this email, we
have deleted what Brevo held and we have closed its account.

## 3. Purposes and legal basis

| Processing | Purpose | Legal basis (GDPR) |
|---|---|---|
| Shifts, notes, absences and settings on your phone | Keeping your roster, hours and alarms | We do not receive them: they stay on your device, under your control |
| Backups and exports | Not losing your data and changing phones | You make them; the services you use (Google, Apple, your cloud) have their own terms |
| Support emails | Answering your query and keeping the conversation for the period in “Retention” | Your request and our legitimate interest in handling it (art. 6(1)(f)) |
| Data protection rights requests | Handling and documenting your request | Meeting our obligations under the GDPR (art. 6(1)(c)) |
| Keeping a conversation for a legal claim | Establishing, exercising or defending a legal claim | Our legitimate interest (art. 6(1)(f)), for as long as necessary |

We make no automated decisions and build no profiles about you.

## 4. Who receives the data
The app transmits no data to third parties. If you rate the app in the store, Google or Apple receives your rating and
review directly, not us. If you export to a synced calendar, choose a cloud service's folder for the daily copy or have system
backup on, the recipient of that data is your account provider (Google, Apple or another), on your behalf and under
its terms.

If you write to us, the support email goes through these providers, each at the step shown in the table (details in
“If you write to us”):

| Provider | What for | Where |
|---|---|---|
| Cloudflare, Inc. | Receiving and forwarding support email, sending the replies; technical log of forwarded and sent emails | United States |
| Google Ireland Limited (Gmail) | Support mailbox | Ireland; Google LLC may process data in the United States |
| Proton AG | Backup copy of the email received | Switzerland |

We use an ordinary Gmail account, with no data processing agreement with Google: Google processes those emails under
its own terms.

## 5. International transfers
The app makes no data transfers. External services you decide to use (your mail, cloud, synced calendar, the
destination of an export or the store where you rate the app) are governed by their own terms.

For support email, Cloudflare and Google may process data in the United States. Cloudflare, Inc. and Google LLC are certified under the EU-U.S. Data Privacy Framework (European Commission adequacy decision of 10 July 2023); Cloudflare's data
processing agreement also includes standard contractual clauses. Proton is in Switzerland, which is covered by a European Commission adequacy decision.

## 6. Retention

- **Data on your phone:** until you uninstall the app or clear its data from the system settings (and, where
  relevant, from your account's backups, the files you exported and the daily copies in the folder you chose, which stay
  there until you delete them).
- **Support emails:** the conversation in Gmail (and in the mail program on our computer, which syncs with Gmail) and
  the copy in Proton, at most one year after the last message of the conversation, with a clean-up every three months,
  unless we need to keep them longer to deal with a complaint or claim. Cloudflare does not keep the messages once they
  are delivered; we can look at its technical log of forwarded messages and replies for 30 days, and Cloudflare does
  not publish how long it keeps it. You can ask for erasure sooner. Where the right to erasure applies, we delete the
  messages from Gmail, the mail program and Proton and pass the request on to Cloudflare, and we will tell you the
  result. If we need to keep any data, we will explain what we keep and why (details in “If you write to us”).

## 7. Your rights

You can exercise your rights of **access, rectification, erasure, objection, restriction of processing and
portability** by writing to turnly@mainshai.com. We will reply within one month.

We do not receive the data stored on your phone, so we cannot see or delete it for you. You can delete it by
uninstalling the app or clearing its data from the system settings, and take it with you using "Export backup".

If you believe we have not handled your data properly, you can complain to the Spanish Data Protection Agency:
https://www.aepd.es

## 8. Minors

The app is meant for working people. It does not ask for age or collect personal data from anyone, minors included:
shifts and settings stay on the device.

## 9. Security
There is no server and no data transmission from the app. Automatic backups are kept in the app's private folder;
the daily copy in a folder, if you turn it on, sits outside the app and unencrypted: anyone with access to that
folder can read it (other apps with permission on it, the cloud service it belongs to or whoever uses your account).
You control exported files and the backups of your Google or Apple account; Turnly's Google backup only happens
encrypted with your screen lock. The code is public and anyone can check what it does.

## 10. Changes to this policy

If what we do with data changes, in the app or in support email, we will update this page and the date above. If the change is significant
(for example, if an iCloud backup or any feature that sends data were ever added, which would only be enabled with
your consent), we will also tell you inside the app.

## 11. Contact

turnly@mainshai.com
