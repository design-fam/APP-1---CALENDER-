'use strict';

const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('api', {
  loadJobs: () => ipcRenderer.invoke('jobs:load'),
  saveJobs: (jobs) => ipcRenderer.invoke('jobs:save', jobs),

  loadSettings: () => ipcRenderer.invoke('settings:load'),
  saveSettings: (settings) => ipcRenderer.invoke('settings:save', settings),

  snoozeAlarm: (jobId, minutes) => ipcRenderer.invoke('alarm:snooze', { jobId, minutes }),
  dismissAlarm: (jobId) => ipcRenderer.invoke('alarm:dismiss', { jobId }),

  quitApp: () => ipcRenderer.invoke('app:quit'),

  onAlarmFire: (callback) => {
    const listener = (_event, job) => callback(job);
    ipcRenderer.on('alarm:fire', listener);
    return () => ipcRenderer.removeListener('alarm:fire', listener);
  },
  onFocusJob: (callback) => {
    const listener = (_event, jobId) => callback(jobId);
    ipcRenderer.on('alarm:focus-job', listener);
    return () => ipcRenderer.removeListener('alarm:focus-job', listener);
  },
});
