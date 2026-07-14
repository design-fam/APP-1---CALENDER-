'use strict';

const { app, BrowserWindow, Tray, Menu, Notification, ipcMain, nativeImage, shell } = require('electron');
const path = require('path');
const fs = require('fs');

const ICON_PATH = path.join(__dirname, 'assets', 'icon.png');
const DATA_FILE = path.join(app.getPath('userData'), 'jobs.json');
const SETTINGS_FILE = path.join(app.getPath('userData'), 'settings.json');
const ALARM_CHECK_INTERVAL_MS = 15 * 1000;

let mainWindow = null;
let tray = null;
let isQuitting = false;

// key -> true, marks a specific alarm occurrence ("<jobId>|<YYYY-MM-DD>|<HH:MM>") as already fired
const firedOccurrences = new Set();
// jobId -> epoch ms the alarm should re-fire at (snooze)
const snoozedUntil = new Map();

function readJson(file, fallback) {
  try {
    return JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch (err) {
    return fallback;
  }
}

function writeJson(file, data) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, JSON.stringify(data, null, 2), 'utf8');
}

function loadJobs() {
  return readJson(DATA_FILE, []);
}

function saveJobs(jobs) {
  writeJson(DATA_FILE, jobs);
  return jobs;
}

function loadSettings() {
  return Object.assign({ launchAtStartup: false, soundEnabled: true }, readJson(SETTINGS_FILE, {}));
}

function saveSettings(settings) {
  writeJson(SETTINGS_FILE, settings);
  return settings;
}

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1180,
    height: 800,
    minWidth: 860,
    minHeight: 600,
    title: 'Daily Job Tracker',
    icon: ICON_PATH,
    backgroundColor: '#12131c',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });

  mainWindow.setMenuBarVisibility(false);
  mainWindow.loadFile(path.join(__dirname, 'src', 'index.html'));

  // Minimize to tray instead of quitting when the user closes the window.
  mainWindow.on('close', (event) => {
    if (!isQuitting) {
      event.preventDefault();
      mainWindow.hide();
    }
  });

  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    shell.openExternal(url);
    return { action: 'deny' };
  });
}

function createTray() {
  const image = nativeImage.createFromPath(ICON_PATH);
  tray = new Tray(image.resize({ width: 32, height: 32 }));
  tray.setToolTip('Daily Job Tracker');

  const contextMenu = Menu.buildFromTemplate([
    {
      label: 'Open Daily Job Tracker',
      click: () => {
        mainWindow.show();
        mainWindow.focus();
      },
    },
    { type: 'separator' },
    {
      label: 'Quit',
      click: () => {
        isQuitting = true;
        app.quit();
      },
    },
  ]);
  tray.setContextMenu(contextMenu);
  tray.on('click', () => {
    if (mainWindow.isVisible()) {
      mainWindow.hide();
    } else {
      mainWindow.show();
      mainWindow.focus();
    }
  });
}

function pad2(n) {
  return String(n).padStart(2, '0');
}

function dateKey(d) {
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`;
}

function occursOn(job, d) {
  if (job.repeat === 'daily') return true;
  if (job.repeat === 'weekly') {
    const jobDate = new Date(`${job.date}T00:00:00`);
    return jobDate.getDay() === d.getDay();
  }
  return job.date === dateKey(d);
}

function checkAlarms() {
  if (!mainWindow) return;
  const jobs = loadJobs();
  const now = new Date();
  const today = dateKey(now);
  const nowHM = `${pad2(now.getHours())}:${pad2(now.getMinutes())}`;
  const nowMs = now.getTime();

  for (const job of jobs) {
    if (!job.alarmEnabled || !job.time || job.status === 'done') continue;
    if (!occursOn(job, now)) continue;

    const occurrenceKey = `${job.id}|${today}|${job.time}`;
    const snoozeAt = snoozedUntil.get(job.id);

    const timeMatches = job.time === nowHM;
    const snoozeMatches = snoozeAt && nowMs >= snoozeAt;

    if (snoozeMatches) {
      snoozedUntil.delete(job.id);
      fireAlarm(job, today);
      continue;
    }

    if (timeMatches && !firedOccurrences.has(occurrenceKey)) {
      firedOccurrences.add(occurrenceKey);
      fireAlarm(job, today);
    }
  }

  // Keep the fired-occurrence set from growing forever.
  if (firedOccurrences.size > 5000) firedOccurrences.clear();
}

function fireAlarm(job, forDate) {
  if (Notification.isSupported()) {
    const notif = new Notification({
      title: `Reminder: ${job.title}`,
      body: job.notes ? job.notes : `Scheduled for ${job.time}${forDate ? ' today' : ''}`,
      icon: ICON_PATH,
      urgency: 'critical',
      timeoutType: 'never',
    });
    notif.on('click', () => {
      mainWindow.show();
      mainWindow.focus();
      mainWindow.webContents.send('alarm:focus-job', job.id);
    });
    notif.show();
  }

  if (mainWindow) {
    mainWindow.webContents.send('alarm:fire', job);
    if (!mainWindow.isVisible()) {
      mainWindow.flashFrame(true);
    }
  }
}

app.whenReady().then(() => {
  createWindow();
  createTray();
  checkAlarms();
  setInterval(checkAlarms, ALARM_CHECK_INTERVAL_MS);

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
    else mainWindow.show();
  });
});

app.on('before-quit', () => {
  isQuitting = true;
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});

// --- IPC ---

ipcMain.handle('jobs:load', () => loadJobs());
ipcMain.handle('jobs:save', (_event, jobs) => saveJobs(jobs));

ipcMain.handle('settings:load', () => loadSettings());
ipcMain.handle('settings:save', (_event, settings) => {
  const saved = saveSettings(settings);
  app.setLoginItemSettings({
    openAtLogin: !!saved.launchAtStartup,
    path: process.execPath,
  });
  return saved;
});

ipcMain.handle('alarm:snooze', (_event, { jobId, minutes }) => {
  snoozedUntil.set(jobId, Date.now() + minutes * 60 * 1000);
  return true;
});

ipcMain.handle('alarm:dismiss', (_event, { jobId }) => {
  snoozedUntil.delete(jobId);
  return true;
});

ipcMain.handle('app:quit', () => {
  isQuitting = true;
  app.quit();
});
