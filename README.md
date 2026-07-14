# Daily Job Tracker

A small Windows desktop app to plan your day: a monthly calendar, a job/task
list per day, and alarms that ring (sound + Windows notification) at the
scheduled time — even while the app is minimized to the system tray.

## Features

- **Calendar** — month view, click any day to see/add jobs for it.
- **Jobs** — title, notes, date, time, status (to do / in progress / done),
  and optional repeat (daily / weekly).
- **Alarms** — enable an alarm on any job with a time. When it's due you get
  a native Windows notification plus an in-app ringing screen (sound loop,
  Snooze 5m/10m, Dismiss). Alarms still fire while the window is closed,
  because closing the window just minimizes it to the tray — use the tray
  menu's **Quit** to actually exit.
- **Tray icon** — quick open/quit without hunting for the taskbar window.
- **Launch at Windows startup** — optional, toggle in Settings (⚙️).
- **Local-only storage** — jobs are saved as JSON in your Windows user
  profile, nothing leaves your machine.

## Running it (development)

Requires [Node.js](https://nodejs.org) (18+) on the machine you develop on.

```bash
npm install
npm start
```

## Building a Windows app

```bash
npm install
npm run build:win
```

This produces, in `dist/`:

- `Daily Job Tracker Setup <version>.exe` — a normal installer (Start Menu
  + Desktop shortcuts, uninstaller).
- `Daily Job Tracker <version>.exe` — a portable build, no install needed.

> Building the Windows `.exe` must be done on a machine with normal internet
> access (it downloads the Electron runtime from GitHub during `npm
> install`). Cloud/sandboxed CI environments that block GitHub downloads
> won't be able to run this step — build locally on your PC instead.

## Where your data lives

Jobs and settings are stored as JSON files in the app's user-data folder,
e.g. on Windows:

```
%APPDATA%\daily-job-tracker\jobs.json
%APPDATA%\daily-job-tracker\settings.json
```

Back up or sync that folder if you want to move your data to another PC.

## Notes on the alarm

- Alarms are checked every 15 seconds; a job's alarm fires once per minute
  it's scheduled for (so it won't repeat-fire within the same minute).
- Daily/weekly repeating jobs re-arm automatically for their next
  occurrence.
- Snoozing re-fires the alarm after the chosen number of minutes.
- If you'd rather not hear a sound, turn off "Play alarm sound" in Settings
  — you'll still get the native Windows notification and the in-app ringing
  screen.
