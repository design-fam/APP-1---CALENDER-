'use strict';

(() => {
  const WEEKDAY_LONG = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  const MONTH_LONG = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  /** @type {Array<Object>} */
  let jobs = [];
  let settings = { launchAtStartup: false, soundEnabled: true };
  let viewMonth = startOfMonth(new Date());
  let selectedDate = stripTime(new Date());
  let activeAlarmJob = null;
  let alarmAudioTimer = null;
  let audioCtx = null;

  const $ = (id) => document.getElementById(id);

  const els = {
    todayLabel: $('todayLabel'),
    statPill: $('statPill'),
    monthLabel: $('monthLabel'),
    calendarGrid: $('calendarGrid'),
    selectedDayLabel: $('selectedDayLabel'),
    selectedDayCount: $('selectedDayCount'),
    jobList: $('jobList'),
    upcomingList: $('upcomingList'),

    jobModalOverlay: $('jobModalOverlay'),
    jobForm: $('jobForm'),
    jobModalTitle: $('jobModalTitle'),
    jobId: $('jobId'),
    jobTitle: $('jobTitle'),
    jobNotes: $('jobNotes'),
    jobDate: $('jobDate'),
    jobTime: $('jobTime'),
    jobRepeat: $('jobRepeat'),
    jobStatus: $('jobStatus'),
    jobAlarmEnabled: $('jobAlarmEnabled'),
    deleteJobBtn: $('deleteJobBtn'),

    alarmOverlay: $('alarmOverlay'),
    alarmTitle: $('alarmTitle'),
    alarmBody: $('alarmBody'),

    settingsModalOverlay: $('settingsModalOverlay'),
    launchAtStartupToggle: $('launchAtStartupToggle'),
    soundEnabledToggle: $('soundEnabledToggle'),
  };

  // ---------- date helpers ----------

  function pad2(n) { return String(n).padStart(2, '0'); }
  function stripTime(d) { return new Date(d.getFullYear(), d.getMonth(), d.getDate()); }
  function startOfMonth(d) { return new Date(d.getFullYear(), d.getMonth(), 1); }
  function dateKey(d) { return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`; }
  function sameDay(a, b) { return dateKey(a) === dateKey(b); }
  function parseDateKey(key) {
    const [y, m, d] = key.split('-').map(Number);
    return new Date(y, m - 1, d);
  }

  function jobOccursOn(job, d) {
    if (job.repeat === 'daily') return true;
    if (job.repeat === 'weekly') return parseDateKey(job.date).getDay() === d.getDay();
    return job.date === dateKey(d);
  }

  /** Next occurrence of a job at/after `from` (inclusive), or null if it never occurs again. */
  function nextOccurrence(job, from) {
    if (!job.time) return null;
    const base = parseDateKey(job.date);
    if (job.repeat === 'none') {
      const dt = new Date(base);
      const [h, m] = job.time.split(':').map(Number);
      dt.setHours(h, m, 0, 0);
      return dt >= from ? dt : null;
    }
    // daily / weekly: scan forward up to 370 days
    for (let i = 0; i < 370; i++) {
      const candidateDay = new Date(from.getFullYear(), from.getMonth(), from.getDate() + i);
      if (candidateDay < base && job.repeat !== 'daily') continue;
      if (candidateDay < stripTime(base)) continue;
      if (jobOccursOn(job, candidateDay)) {
        const [h, m] = job.time.split(':').map(Number);
        const dt = new Date(candidateDay);
        dt.setHours(h, m, 0, 0);
        if (dt >= from) return dt;
      }
    }
    return null;
  }

  // ---------- persistence ----------

  async function loadAll() {
    jobs = await window.api.loadJobs();
    settings = await window.api.loadSettings();
    els.launchAtStartupToggle.checked = !!settings.launchAtStartup;
    els.soundEnabledToggle.checked = settings.soundEnabled !== false;
    renderAll();
  }

  async function persistJobs() {
    await window.api.saveJobs(jobs);
  }

  // ---------- rendering ----------

  function renderAll() {
    renderHeader();
    renderCalendar();
    renderDayPanel();
    renderUpcoming();
  }

  function renderHeader() {
    const now = new Date();
    els.todayLabel.textContent = `${WEEKDAY_LONG[now.getDay()]}, ${MONTH_LONG[now.getMonth()]} ${now.getDate()}, ${now.getFullYear()}`;

    const todayKey = dateKey(now);
    const todayJobs = jobs.filter((j) => jobOccursOn(j, now));
    const done = todayJobs.filter((j) => j.status === 'done').length;
    els.statPill.textContent = `${done} / ${todayJobs.length} done today`;
  }

  function renderCalendar() {
    els.monthLabel.textContent = `${MONTH_LONG[viewMonth.getMonth()]} ${viewMonth.getFullYear()}`;
    els.calendarGrid.innerHTML = '';

    const firstOfMonth = startOfMonth(viewMonth);
    const gridStart = new Date(firstOfMonth);
    gridStart.setDate(gridStart.getDate() - firstOfMonth.getDay());

    const today = stripTime(new Date());

    for (let i = 0; i < 42; i++) {
      const cellDate = new Date(gridStart.getFullYear(), gridStart.getMonth(), gridStart.getDate() + i);
      const cell = document.createElement('div');
      cell.className = 'day-cell';
      if (cellDate.getMonth() !== viewMonth.getMonth()) cell.classList.add('other-month');
      if (sameDay(cellDate, today)) cell.classList.add('is-today');
      if (sameDay(cellDate, selectedDate)) cell.classList.add('is-selected');

      const num = document.createElement('div');
      num.className = 'day-number';
      num.textContent = String(cellDate.getDate());
      cell.appendChild(num);

      const dayJobs = jobs.filter((j) => jobOccursOn(j, cellDate));
      if (dayJobs.length) {
        const dots = document.createElement('div');
        dots.className = 'day-dots';
        dayJobs.slice(0, 6).forEach((j) => {
          const dot = document.createElement('span');
          dot.className = 'day-dot' + (j.status === 'done' ? ' done' : j.alarmEnabled ? ' alarm' : '');
          dots.appendChild(dot);
        });
        cell.appendChild(dots);
      }

      cell.addEventListener('click', () => {
        selectedDate = stripTime(cellDate);
        if (cellDate.getMonth() !== viewMonth.getMonth()) {
          viewMonth = startOfMonth(cellDate);
        }
        renderAll();
      });

      els.calendarGrid.appendChild(cell);
    }
  }

  function renderDayPanel() {
    els.selectedDayLabel.textContent = `${WEEKDAY_LONG[selectedDate.getDay()]}, ${MONTH_LONG[selectedDate.getMonth()]} ${selectedDate.getDate()}`;

    const dayJobs = jobs
      .filter((j) => jobOccursOn(j, selectedDate))
      .sort((a, b) => (a.time || '99:99').localeCompare(b.time || '99:99'));

    els.selectedDayCount.textContent = dayJobs.length
      ? `${dayJobs.length} job${dayJobs.length > 1 ? 's' : ''}`
      : 'No jobs scheduled';

    els.jobList.innerHTML = '';

    if (!dayJobs.length) {
      const empty = document.createElement('li');
      empty.className = 'empty-state';
      empty.textContent = 'Nothing here yet. Add a job to get started.';
      els.jobList.appendChild(empty);
      return;
    }

    dayJobs.forEach((job) => {
      const li = document.createElement('li');
      li.className = 'job-item' + (job.status === 'done' ? ' done' : '');

      const check = document.createElement('div');
      check.className = 'job-check' + (job.status === 'done' ? ' done' : '');
      check.textContent = job.status === 'done' ? '✓' : '';
      check.addEventListener('click', (e) => {
        e.stopPropagation();
        job.status = job.status === 'done' ? 'todo' : 'done';
        if (job.status === 'done' && activeAlarmJob && activeAlarmJob.id === job.id) hideAlarm();
        persistJobs();
        renderAll();
      });
      li.appendChild(check);

      const body = document.createElement('div');
      body.className = 'job-item-body';

      const title = document.createElement('div');
      title.className = 'job-title';
      title.textContent = job.title;
      body.appendChild(title);

      const meta = document.createElement('div');
      meta.className = 'job-meta';
      if (job.time) {
        const t = document.createElement('span');
        t.textContent = `⏰ ${job.time}`;
        meta.appendChild(t);
      }
      if (job.repeat !== 'none') {
        const r = document.createElement('span');
        r.textContent = job.repeat === 'daily' ? 'Repeats daily' : 'Repeats weekly';
        meta.appendChild(r);
      }
      const statusTag = document.createElement('span');
      statusTag.className = `tag status-${job.status}`;
      statusTag.textContent = job.status === 'todo' ? 'To do' : job.status === 'in-progress' ? 'In progress' : 'Done';
      meta.appendChild(statusTag);
      if (job.alarmEnabled) {
        const a = document.createElement('span');
        a.className = 'tag alarm';
        a.textContent = 'Alarm on';
        meta.appendChild(a);
      }
      body.appendChild(meta);

      if (job.notes) {
        const notes = document.createElement('div');
        notes.className = 'job-notes';
        notes.textContent = job.notes;
        body.appendChild(notes);
      }

      li.appendChild(body);
      li.addEventListener('click', () => openJobModal(job));
      els.jobList.appendChild(li);
    });
  }

  function renderUpcoming() {
    const now = new Date();
    const items = jobs
      .filter((j) => j.alarmEnabled && j.time && j.status !== 'done')
      .map((j) => ({ job: j, when: nextOccurrence(j, now) }))
      .filter((x) => x.when)
      .sort((a, b) => a.when - b.when)
      .slice(0, 8);

    els.upcomingList.innerHTML = '';
    if (!items.length) {
      const empty = document.createElement('li');
      empty.className = 'empty-state';
      empty.textContent = 'No upcoming alarms.';
      els.upcomingList.appendChild(empty);
      return;
    }

    items.forEach(({ job, when }) => {
      const li = document.createElement('li');
      li.className = 'upcoming-item';

      const label = document.createElement('span');
      label.textContent = job.title;
      li.appendChild(label);

      const when2 = document.createElement('span');
      when2.className = 'upcoming-when';
      const isToday = sameDay(when, now);
      const isTomorrow = sameDay(when, new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1));
      const dayLabel = isToday ? 'Today' : isTomorrow ? 'Tomorrow' : `${MONTH_LONG[when.getMonth()].slice(0, 3)} ${when.getDate()}`;
      when2.textContent = `${dayLabel} ${pad2(when.getHours())}:${pad2(when.getMinutes())}`;
      li.appendChild(when2);

      li.addEventListener('click', () => {
        selectedDate = stripTime(when);
        viewMonth = startOfMonth(when);
        renderAll();
      });

      els.upcomingList.appendChild(li);
    });
  }

  // ---------- job modal ----------

  function openJobModal(job) {
    els.jobModalTitle.textContent = job ? 'Edit job' : 'Add job';
    els.jobId.value = job ? job.id : '';
    els.jobTitle.value = job ? job.title : '';
    els.jobNotes.value = job ? job.notes || '' : '';
    els.jobDate.value = job ? job.date : dateKey(selectedDate);
    els.jobTime.value = job ? job.time || '' : '';
    els.jobRepeat.value = job ? job.repeat : 'none';
    els.jobStatus.value = job ? job.status : 'todo';
    els.jobAlarmEnabled.checked = job ? !!job.alarmEnabled : false;
    els.deleteJobBtn.hidden = !job;
    els.jobModalOverlay.hidden = false;
    els.jobTitle.focus();
  }

  function closeJobModal() {
    els.jobModalOverlay.hidden = true;
    els.jobForm.reset();
  }

  els.jobForm.addEventListener('submit', (e) => {
    e.preventDefault();

    if (els.jobAlarmEnabled.checked && !els.jobTime.value) {
      els.jobTime.setCustomValidity('Set a time so the alarm knows when to ring.');
      els.jobTime.reportValidity();
      els.jobTime.setCustomValidity('');
      return;
    }

    const id = els.jobId.value;
    const payload = {
      id: id || crypto.randomUUID(),
      title: els.jobTitle.value.trim(),
      notes: els.jobNotes.value.trim(),
      date: els.jobDate.value,
      time: els.jobTime.value || null,
      repeat: els.jobRepeat.value,
      status: els.jobStatus.value,
      alarmEnabled: els.jobAlarmEnabled.checked,
      createdAt: id ? jobs.find((j) => j.id === id)?.createdAt || Date.now() : Date.now(),
    };

    if (id) {
      jobs = jobs.map((j) => (j.id === id ? payload : j));
      if (activeAlarmJob && activeAlarmJob.id === id && (payload.status === 'done' || !payload.alarmEnabled)) {
        hideAlarm();
      }
    } else {
      jobs.push(payload);
    }

    persistJobs();
    closeJobModal();
    selectedDate = parseDateKey(payload.date);
    viewMonth = startOfMonth(selectedDate);
    renderAll();
  });

  $('cancelJobBtn').addEventListener('click', closeJobModal);
  $('addJobBtn').addEventListener('click', () => openJobModal(null));

  $('deleteJobBtn').addEventListener('click', () => {
    const id = els.jobId.value;
    if (!id) return;
    if (activeAlarmJob && activeAlarmJob.id === id) hideAlarm();
    jobs = jobs.filter((j) => j.id !== id);
    persistJobs();
    closeJobModal();
    renderAll();
  });

  els.jobModalOverlay.addEventListener('click', (e) => {
    if (e.target === els.jobModalOverlay) closeJobModal();
  });

  // ---------- calendar nav ----------

  $('prevMonthBtn').addEventListener('click', () => {
    viewMonth = new Date(viewMonth.getFullYear(), viewMonth.getMonth() - 1, 1);
    renderCalendar();
  });
  $('nextMonthBtn').addEventListener('click', () => {
    viewMonth = new Date(viewMonth.getFullYear(), viewMonth.getMonth() + 1, 1);
    renderCalendar();
  });
  $('todayBtn').addEventListener('click', () => {
    viewMonth = startOfMonth(new Date());
    selectedDate = stripTime(new Date());
    renderAll();
  });

  // ---------- settings ----------

  $('settingsBtn').addEventListener('click', () => {
    els.settingsModalOverlay.hidden = false;
  });
  $('closeSettingsBtn').addEventListener('click', () => {
    els.settingsModalOverlay.hidden = true;
  });
  els.settingsModalOverlay.addEventListener('click', (e) => {
    if (e.target === els.settingsModalOverlay) els.settingsModalOverlay.hidden = true;
  });
  els.launchAtStartupToggle.addEventListener('change', persistSettings);
  els.soundEnabledToggle.addEventListener('change', persistSettings);

  function persistSettings() {
    settings = {
      launchAtStartup: els.launchAtStartupToggle.checked,
      soundEnabled: els.soundEnabledToggle.checked,
    };
    window.api.saveSettings(settings);
  }

  // ---------- alarm ringing ----------

  function playBeepLoop() {
    if (settings.soundEnabled === false) return;
    if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();

    const beepOnce = () => {
      const osc = audioCtx.createOscillator();
      const gain = audioCtx.createGain();
      osc.type = 'square';
      osc.frequency.value = 880;
      gain.gain.setValueAtTime(0.0001, audioCtx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.15, audioCtx.currentTime + 0.02);
      gain.gain.exponentialRampToValueAtTime(0.0001, audioCtx.currentTime + 0.35);
      osc.connect(gain).connect(audioCtx.destination);
      osc.start();
      osc.stop(audioCtx.currentTime + 0.4);
    };

    beepOnce();
    alarmAudioTimer = setInterval(beepOnce, 700);
  }

  function stopBeepLoop() {
    if (alarmAudioTimer) {
      clearInterval(alarmAudioTimer);
      alarmAudioTimer = null;
    }
  }

  function showAlarm(job) {
    activeAlarmJob = job;
    els.alarmTitle.textContent = job.title;
    els.alarmBody.textContent = job.notes || `Scheduled for ${job.time || 'now'}`;
    els.alarmOverlay.hidden = false;
    playBeepLoop();
  }

  function hideAlarm() {
    els.alarmOverlay.hidden = true;
    stopBeepLoop();
    activeAlarmJob = null;
  }

  $('alarmSnooze5').addEventListener('click', async () => {
    if (activeAlarmJob) await window.api.snoozeAlarm(activeAlarmJob.id, 5);
    hideAlarm();
  });
  $('alarmSnooze10').addEventListener('click', async () => {
    if (activeAlarmJob) await window.api.snoozeAlarm(activeAlarmJob.id, 10);
    hideAlarm();
  });
  $('alarmDismiss').addEventListener('click', async () => {
    if (activeAlarmJob) await window.api.dismissAlarm(activeAlarmJob.id);
    hideAlarm();
  });

  window.api.onAlarmFire((job) => showAlarm(job));
  window.api.onFocusJob((jobId) => {
    const job = jobs.find((j) => j.id === jobId);
    if (job) openJobModal(job);
  });

  // ---------- keep the "today" label / calendar fresh across midnight ----------
  setInterval(renderAll, 60 * 1000);

  loadAll();
})();
