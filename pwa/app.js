(() => {
  "use strict";

  // ==================== CONSTANTS & MODELS (1:1 PORT OF LifeProfile.swift) ====================
  const STORAGE_KEY = "deathdate.lifeProfile.v2";
  const NOTIF_STORAGE_KEY = "deathdate.notifications.v1";

  const COUNTRIES = [
    { key: "Canada", baseline: 82.2 },
    { key: "United States", baseline: 78.4 },
    { key: "United Kingdom", baseline: 81.3 },
    { key: "Australia", baseline: 83.6 },
    { key: "Japan", baseline: 84.5 },
    { key: "Germany", baseline: 81.1 },
    { key: "France", baseline: 83.0 },
    { key: "Italy", baseline: 83.5 },
    { key: "Spain", baseline: 83.6 },
    { key: "Switzerland", baseline: 84.0 },
    { key: "Sweden", baseline: 83.2 },
    { key: "Netherlands", baseline: 82.1 },
    { key: "South Korea", baseline: 83.6 },
    { key: "Brazil", baseline: 76.0 },
    { key: "Mexico", baseline: 75.4 },
    { key: "India", baseline: 71.2 },
    { key: "Other / Global Average", baseline: 79.0 }
  ];

  const FACTORS = {
    biologicalSex: [
      { key: "Male", adj: -2.2 },
      { key: "Female", adj: 2.2 },
      { key: "Prefer not to say", adj: 0.0 }
    ],
    bodyMass: [
      { key: "Underweight (BMI < 18.5)", adj: -1.5 },
      { key: "Healthy weight (BMI 18.5–24.9)", adj: 1.5 },
      { key: "Overweight (BMI 25–29.9)", adj: -0.6 },
      { key: "Obese (BMI 30–34.9)", adj: -3.2 },
      { key: "Severe obesity (BMI 35+)", adj: -6.5 }
    ],
    cardiometabolic: [
      { key: "Normal BP & no chronic conditions", adj: 1.5 },
      { key: "Managed high BP or cholesterol", adj: -1.5 },
      { key: "Unmanaged high BP or diabetes", adj: -5.5 },
      { key: "Multiple chronic conditions", adj: -8.5 }
    ],
    familyLongevity: [
      { key: "Strong longevity (85+ in family)", adj: 3.2 },
      { key: "Average family lifespan", adj: 0.0 },
      { key: "Early heart disease or cancer (< 60)", adj: -3.8 }
    ],
    smoking: [
      { key: "Never", adj: 1.5 },
      { key: "Former smoker", adj: -1.2 },
      { key: "Occasionally", adj: -4.5 },
      { key: "Daily", adj: -9.5 }
    ],
    exercise: [
      { key: "Rarely or never", adj: -3.2 },
      { key: "1–2 times a week", adj: 0.0 },
      { key: "3–4 times a week", adj: 2.5 },
      { key: "5+ times a week", adj: 4.0 }
    ],
    sleep: [
      { key: "Less than 6 hours", adj: -2.5 },
      { key: "6–7 hours", adj: 0.0 },
      { key: "7–8 hours", adj: 1.8 },
      { key: "More than 8 hours", adj: 0.4 }
    ],
    diet: [
      { key: "Mostly processed", adj: -2.8 },
      { key: "Balanced", adj: 0.0 },
      { key: "Mostly whole foods", adj: 2.5 }
    ],
    alcohol: [
      { key: "Never", adj: 1.0 },
      { key: "Occasionally", adj: 0.0 },
      { key: "A few times a week", adj: -1.8 },
      { key: "Daily", adj: -5.5 }
    ],
    stress: [
      { key: "Low", adj: 1.2 },
      { key: "Moderate", adj: 0.0 },
      { key: "High", adj: -2.5 }
    ],
    socialConnection: [
      { key: "Strong close circle", adj: 2.0 },
      { key: "Moderate social life", adj: 0.0 },
      { key: "Mostly isolated or lonely", adj: -3.5 }
    ]
  };

  // ==================== STOIC QUOTES (1:1 PORT OF StoicQuotes.swift) ====================
  const STOIC_QUOTES = [
    { text: "You could leave life right now. Let that determine what you do and say and think.", author: "Marcus Aurelius" },
    { text: "It is not that we have a short time to live, but that we waste a lot of it.", author: "Seneca" },
    { text: "How long are you going to wait before you demand the best for yourself?", author: "Epictetus" },
    { text: "Think of yourself as dead. You have lived your life. Now, take what's left and live it properly.", author: "Marcus Aurelius" },
    { text: "Begin at once to live, and count each separate day as a separate life.", author: "Seneca" },
    { text: "Let us prepare our minds as if we'd come to the very end of life. Let us postpone nothing.", author: "Seneca" },
    { text: "Waste no more time arguing about what a good person should be. Be one.", author: "Marcus Aurelius" },
    { text: "No person has the power to have everything they want, but it is in their power not to want what they don't have.", author: "Seneca" },
    { text: "Keep death and exile before your eyes each day, and you will never entertain any abject thought.", author: "Epictetus" },
    { text: "Life is long if you know how to use it.", author: "Seneca" },
    { text: "When you arise in the morning, think of what a precious privilege it is to be alive—to breathe, to think, to enjoy, to love.", author: "Marcus Aurelius" },
    { text: "We are dying every day; for every day a little of our life is taken from us.", author: "Seneca" },
    { text: "Don't explain your philosophy. Embody it.", author: "Epictetus" },
    { text: "The whole future lies in uncertainty: live immediately.", author: "Seneca" },
    { text: "Dwell on the beauty of life. Watch the stars, and see yourself running with them.", author: "Marcus Aurelius" },
    { text: "He who fears death will never do anything worthy of a living person.", author: "Seneca" },
    { text: "The happiness of your life depends upon the quality of your thoughts.", author: "Marcus Aurelius" },
    { text: "While we wait for life, life passes.", author: "Seneca" }
  ];

  const MONTHS = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ];

  // ==================== STATE & PERSISTENCE ====================
  function defaultProfile() {
    return {
      birthDate: "2000-01-01",
      country: "Canada",
      biologicalSex: "Prefer not to say",
      useCustomLifespan: false,
      customLifespanYears: 80,
      smoking: "Never",
      exercise: "3–4 times a week",
      sleep: "7–8 hours",
      diet: "Balanced",
      stress: "Moderate",
      alcohol: "Occasionally",
      bodyMass: "Healthy weight (BMI 18.5–24.9)",
      cardiometabolic: "Normal BP & no chronic conditions",
      familyLongevity: "Average family lifespan",
      socialConnection: "Moderate social life",
      hasCompletedOnboarding: false
    };
  }

  function loadProfile() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return defaultProfile();
      return { ...defaultProfile(), ...JSON.parse(raw) };
    } catch {
      return defaultProfile();
    }
  }

  function saveProfile(p) {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(p));
    } catch {
      // Ignore storage quota errors
    }
  }

  function loadNotifPrefs() {
    try {
      const raw = localStorage.getItem(NOTIF_STORAGE_KEY);
      if (!raw) return { enabled: false, time: "09:00", freq: 1 };
      return { enabled: false, time: "09:00", freq: 1, ...JSON.parse(raw) };
    } catch {
      return { enabled: false, time: "09:00", freq: 1 };
    }
  }

  function saveNotifPrefs(prefs) {
    try {
      localStorage.setItem(NOTIF_STORAGE_KEY, JSON.stringify(prefs));
    } catch {}
  }

  let profile = loadProfile();
  let notifPrefs = loadNotifPrefs();
  let activeTab = "countdown";
  let onboardingState = { active: false, isRecalculating: false, step: 0, draft: null };
  let quoteIndex = getDayOfYear(new Date()) - 1;
  let wakeLock = null;
  let notifTimer = null;

  // ==================== ACTUARIAL CALCULATION (1:1 PORT) ====================
  function parseBirthDate(isoStr) {
    const [y, m, d] = (isoStr || "2000-01-01").split("-").map(Number);
    return new Date(y || 2000, (m || 1) - 1, d || 1, 0, 0, 0, 0);
  }

  function formatISODate(date) {
    const y = date.getFullYear();
    const m = String(date.getMonth() + 1).padStart(2, "0");
    const d = String(date.getDate()).padStart(2, "0");
    return `${y}-${m}-${d}`;
  }

  function getFactorAdj(group, key) {
    const list = FACTORS[group] || [];
    const found = list.find((x) => x.key === key);
    return found ? found.adj : 0;
  }

  function getCountryBaseline(countryKey) {
    const found = COUNTRIES.find((c) => c.key === countryKey);
    return found ? found.baseline : 79.0;
  }

  function computeEstimatedLifespan(p, now = new Date()) {
    if (p.useCustomLifespan) {
      return Math.min(Math.max(Number(p.customLifespanYears) || 80, 1), 120);
    }

    const birth = parseBirthDate(p.birthDate);
    const currentAge = Math.max((now.getTime() - birth.getTime()) / (365.2425 * 86400000), 0);

    let survivalBoost = 0;
    if (currentAge > 35 && currentAge <= 65) {
      survivalBoost = (currentAge - 35) * 0.07;
    } else if (currentAge > 65) {
      survivalBoost = 2.1 + (currentAge - 65) * 0.22;
    }

    const rawDelta =
      getFactorAdj("biologicalSex", p.biologicalSex) +
      getFactorAdj("smoking", p.smoking) +
      getFactorAdj("exercise", p.exercise) +
      getFactorAdj("sleep", p.sleep) +
      getFactorAdj("diet", p.diet) +
      getFactorAdj("stress", p.stress) +
      getFactorAdj("alcohol", p.alcohol) +
      getFactorAdj("bodyMass", p.bodyMass) +
      getFactorAdj("cardiometabolic", p.cardiometabolic) +
      getFactorAdj("familyLongevity", p.familyLongevity) +
      getFactorAdj("socialConnection", p.socialConnection);

    const dampenedDelta = rawDelta > 0 ? 14.0 * Math.tanh(rawDelta / 16.0) : rawDelta;

    const interactionPenalty =
      p.smoking === "Daily" &&
      (p.cardiometabolic === "Unmanaged high BP or diabetes" ||
        p.cardiometabolic === "Multiple chronic conditions")
        ? -2.5
        : 0.0;

    const estimated = getCountryBaseline(p.country) + survivalBoost + dampenedDelta + interactionPenalty;
    const minimumFloor = Math.max(45.0, currentAge + 2.0);
    return Math.min(Math.max(Math.round(estimated), minimumFloor), 108.0);
  }

  function getDayOfYear(date) {
    const start = new Date(date.getFullYear(), 0, 0);
    const diff = date - start + (start.getTimezoneOffset() - date.getTimezoneOffset()) * 60000;
    return Math.floor(diff / 86400000);
  }

  function isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0;
  }

  function computeSnapshot(p, now = new Date()) {
    const birth = parseBirthDate(p.birthDate);
    const lifespan = computeEstimatedLifespan(p, now);
    const target = new Date(birth.getTime() + lifespan * 365.2425 * 86400000);

    const totalDuration = Math.max(target.getTime() - birth.getTime(), 1000);
    const elapsed = Math.max(now.getTime() - birth.getTime(), 0);
    const remainingMs = Math.max(target.getTime() - now.getTime(), 0);

    // Calendar-accurate years + remaining days/hours/minutes/seconds
    let yearsLeft = 0;
    let cursor = new Date(now.getTime());
    if (remainingMs > 0) {
      let tentativeYears = target.getFullYear() - now.getFullYear();
      let testDate = new Date(now.getTime());
      testDate.setFullYear(now.getFullYear() + tentativeYears);
      if (testDate > target) {
        tentativeYears -= 1;
        testDate = new Date(now.getTime());
        testDate.setFullYear(now.getFullYear() + tentativeYears);
      }
      yearsLeft = Math.max(tentativeYears, 0);
      cursor = testDate;
    }

    let remAfterYears = Math.max(target.getTime() - cursor.getTime(), 0);
    const daysInYearLeft = Math.floor(remAfterYears / 86400000);
    remAfterYears -= daysInYearLeft * 86400000;
    const hoursLeft = Math.floor(remAfterYears / 3600000);
    remAfterYears -= hoursLeft * 3600000;
    const minutesLeft = Math.floor(remAfterYears / 60000);
    remAfterYears -= minutesLeft * 60000;
    const secondsLeft = Math.floor(remAfterYears / 1000);

    const progressLived = Math.min(Math.max(elapsed / totalDuration, 0), 1);
    const totalWeeks = Math.max(Math.round(lifespan) * 52, 52);
    const weeksLived = Math.min(Math.max(Math.floor(elapsed / (7 * 86400000)), 0), totalWeeks);
    const totalDaysLeft = Math.floor(remainingMs / 86400000);

    const dayOfYear = getDayOfYear(now);
    const totalDaysInYear = isLeapYear(now.getFullYear()) ? 366 : 365;
    const daysLeftInYear = Math.max(totalDaysInYear - dayOfYear, 0);
    const yearPercentFormatted = `${Math.round((dayOfYear / totalDaysInYear) * 100)}%`;

    return {
      now,
      birthDate: birth,
      targetDate: target,
      estimatedLifespanWholeYears: Math.round(lifespan),
      totalDaysLeft,
      yearsLeft,
      daysInYearLeft,
      hoursLeft,
      minutesLeft,
      secondsLeft,
      progressLived,
      percentLivedOneDecimal: `${(progressLived * 100).toFixed(1)}%`,
      weeksLived,
      totalWeeks,
      dayOfYear,
      totalDaysInYear,
      daysLeftInYear,
      yearPercentFormatted
    };
  }

  function pad2(n) {
    return String(Math.max(0, Math.floor(n))).padStart(2, "0");
  }

  function formatShortDate(date) {
    return date.toLocaleDateString(undefined, {
      month: "short",
      day: "numeric",
      year: "numeric"
    });
  }

  // ==================== DOM REFERENCES ====================
  const el = {
    onboardingScreen: document.getElementById("onboarding-screen"),
    onboardingProgressBar: document.getElementById("onboarding-progress-bar"),
    onboardingProgressFill: document.getElementById("onboarding-progress-fill"),
    onboardingBackBtn: document.getElementById("onboarding-back-btn"),
    onboardingBody: document.getElementById("onboarding-body"),
    onboardingContinueBtn: document.getElementById("onboarding-continue-btn"),

    mainApp: document.getElementById("main-app"),
    tabBtns: document.querySelectorAll(".tab-btn"),
    tabPanels: {
      countdown: document.getElementById("tab-countdown"),
      lifeWeeks: document.getElementById("tab-lifeWeeks"),
      widgets: document.getElementById("tab-widgets"),
      recalculate: document.getElementById("tab-recalculate")
    },

    cdYrs: document.getElementById("cd-yrs"),
    cdDay: document.getElementById("cd-day"),
    cdHrs: document.getElementById("cd-hrs"),
    cdMin: document.getElementById("cd-min"),
    cdSec: document.getElementById("cd-sec"),

    weeksSummaryText: document.getElementById("weeks-summary-text"),
    lifeGridContainer: document.getElementById("life-grid-container"),
    lifeGridCanvas: document.getElementById("life-grid-canvas"),

    wYrs: document.getElementById("w-yrs"),
    wDay: document.getElementById("w-day"),
    wHrs: document.getElementById("w-hrs"),
    wMin: document.getElementById("w-min"),
    widgetLifeCanvas: document.getElementById("widget-life-canvas"),
    widgetLifeFooter: document.getElementById("widget-life-footer"),
    widgetYearCanvas: document.getElementById("widget-year-canvas"),
    widgetYearFooter: document.getElementById("widget-year-footer"),

    btnGuidedQuestions: document.getElementById("btn-guided-questions"),
    btnManualAge: document.getElementById("btn-manual-age"),

    manualAgeModal: document.getElementById("manual-age-modal"),
    manualAgeBackBtn: document.getElementById("manual-age-back-btn"),
    manualAgeWheel: document.getElementById("manual-age-wheel"),
    manualBirthInput: document.getElementById("manual-birth-input"),
    manualAgeSaveBtn: document.getElementById("manual-age-save-btn"),

    menuOpenBtn: document.getElementById("menu-open-btn"),
    menuBackdrop: document.getElementById("menu-backdrop"),
    menuDoneBtn: document.getElementById("menu-done-btn"),
    openDeskClockBtn: document.getElementById("open-desk-clock-btn"),
    notifToggle: document.getElementById("notif-toggle"),
    notifDetails: document.getElementById("notif-details"),
    notifTime: document.getElementById("notif-time"),
    notifFreq: document.getElementById("notif-freq"),
    notifTestBtn: document.getElementById("notif-test-btn"),
    quoteNextBtn: document.getElementById("quote-next-btn"),
    menuQuoteText: document.getElementById("menu-quote-text"),
    menuQuoteAuthor: document.getElementById("menu-quote-author"),
    menuLifespanVal: document.getElementById("menu-lifespan-val"),
    menuDateVal: document.getElementById("menu-date-val"),

    deskClockOverlay: document.getElementById("desk-clock-overlay"),
    dkYrs: document.getElementById("dk-yrs"),
    dkDay: document.getElementById("dk-day"),
    dkHrs: document.getElementById("dk-hrs"),
    dkMin: document.getElementById("dk-min"),
    dkSec: document.getElementById("dk-sec")
  };

  // ==================== WHEEL PICKER HELPER ====================
  function buildWheel(container, items, selectedIndex, onSelect) {
    container.innerHTML = "";
    const itemHeight = 44;

    items.forEach((label, idx) => {
      const div = document.createElement("div");
      div.className = "wheel-item" + (idx === selectedIndex ? " active" : "");
      div.textContent = label;
      div.addEventListener("click", () => {
        container.scrollTo({ top: idx * itemHeight, behavior: "smooth" });
      });
      container.appendChild(div);
    });

    requestAnimationFrame(() => {
      container.scrollTop = selectedIndex * itemHeight;
    });

    let scrollDebounce = null;
    container.onscroll = () => {
      const idx = Math.min(Math.max(Math.round(container.scrollTop / itemHeight), 0), items.length - 1);
      const children = container.children;
      for (let i = 0; i < children.length; i++) {
        children[i].classList.toggle("active", i === idx);
      }
      clearTimeout(scrollDebounce);
      scrollDebounce = setTimeout(() => {
        onSelect(idx);
      }, 60);
    };
  }

  // ==================== ONBOARDING / GUIDED QUESTIONS FLOW ====================
  const QUESTION_STEPS = [
    null, // 0: Welcome
    { type: "birthDate" }, // 1
    { type: "country" }, // 2
    { type: "choice", field: "biologicalSex", title: "What is your biological sex?", subtitle: "Used to adjust your statistical baseline." },
    { type: "choice", field: "bodyMass", title: "What is your body weight range?", subtitle: "BMI strongly affects long-term metabolic health." },
    { type: "choice", field: "cardiometabolic", title: "Blood pressure & health?", subtitle: "Cardiometabolic health is a top longevity factor." },
    { type: "choice", field: "familyLongevity", title: "Family longevity?", subtitle: "Genetics and early-onset history in close relatives." },
    { type: "choice", field: "smoking", title: "Do you smoke?", subtitle: "Select the option that best describes you." },
    { type: "choice", field: "exercise", title: "How often do you exercise?", subtitle: "Include workouts, sports, or brisk walks." },
    { type: "choice", field: "sleep", title: "How much do you sleep?", subtitle: "Average hours per night." },
    { type: "choice", field: "diet", title: "How would you describe your diet?", subtitle: "Choose what matches most days." },
    { type: "choice", field: "alcohol", title: "How often do you drink alcohol?", subtitle: "Be honest for a more realistic estimate." },
    { type: "choice", field: "stress", title: "What is your stress level?", subtitle: "Your typical day-to-day stress." },
    { type: "choice", field: "socialConnection", title: "How strong is your social circle?", subtitle: "Social connection has a major impact on longevity." },
    { type: "summary" } // 14
  ];

  const MAX_STEP = QUESTION_STEPS.length - 1;

  function openOnboarding(isRecalculating) {
    onboardingState = {
      active: true,
      isRecalculating,
      step: isRecalculating ? 1 : 0,
      draft: { ...profile }
    };
    el.onboardingScreen.classList.remove("hidden");
    el.mainApp.classList.add("hidden");
    renderOnboardingStep();
  }

  function closeOnboarding(commit) {
    if (commit && onboardingState.draft) {
      onboardingState.draft.useCustomLifespan = false;
      onboardingState.draft.hasCompletedOnboarding = true;
      profile = { ...onboardingState.draft };
      saveProfile(profile);
    }
    onboardingState.active = false;
    el.onboardingScreen.classList.add("hidden");
    el.mainApp.classList.remove("hidden");
    renderAll();
  }

  function renderOnboardingStep() {
    const step = onboardingState.step;
    const draft = onboardingState.draft;

    if (step === 0) {
      el.onboardingProgressBar.classList.add("hidden");
      el.onboardingContinueBtn.textContent = "Get Started";
      el.onboardingBody.innerHTML = `
        <div class="welcome-center">
          <svg class="welcome-tombstone" viewBox="0 0 82 94" fill="currentColor" aria-hidden="true">
            <path d="M9 79 L9 41 A32 32 0 0 1 73 41 L73 79 L76 79 Q79 79 79 82 L82 91 Q82 94 79 94 L3 94 Q0 94 0 91 L3 82 Q3 79 6 79 Z"></path>
          </svg>
          <div class="welcome-title">DEADLINE</div>
          <div class="welcome-sub">Live life with intention</div>
        </div>
      `;
      return;
    }

    el.onboardingProgressBar.classList.remove("hidden");
    const pct = Math.min(Math.max((step / MAX_STEP) * 100, 7), 100);
    el.onboardingProgressFill.style.width = `${pct}%`;
    el.onboardingContinueBtn.textContent =
      step === MAX_STEP ? (onboardingState.isRecalculating ? "Save Prediction" : "Continue") : "Continue";

    const cfg = QUESTION_STEPS[step];

    if (cfg.type === "birthDate") {
      el.onboardingBody.innerHTML = `
        <h1 class="question-title">When were you born?</h1>
        <div class="wheel-group">
          <div class="wheel-picker-container">
            <div class="wheel-highlight"></div>
            <div id="wheel-day" class="wheel-column day-col"></div>
            <div id="wheel-month" class="wheel-column month-col"></div>
            <div id="wheel-year" class="wheel-column year-col"></div>
          </div>
        </div>
      `;

      const birth = parseBirthDate(draft.birthDate);
      let selDay = birth.getDate();
      let selMonth = birth.getMonth();
      let selYear = birth.getFullYear();

      const currentYear = new Date().getFullYear();
      const years = [];
      for (let y = 1920; y <= currentYear; y++) years.push(String(y));
      const days = Array.from({ length: 31 }, (_, i) => String(i + 1));

      const syncDate = () => {
        const maxDay = new Date(selYear, selMonth + 1, 0).getDate();
        const clampedDay = Math.min(selDay, maxDay);
        draft.birthDate = formatISODate(new Date(selYear, selMonth, clampedDay));
      };

      buildWheel(document.getElementById("wheel-day"), days, selDay - 1, (idx) => {
        selDay = idx + 1;
        syncDate();
      });
      buildWheel(document.getElementById("wheel-month"), MONTHS, selMonth, (idx) => {
        selMonth = idx;
        syncDate();
      });
      buildWheel(document.getElementById("wheel-year"), years, Math.max(selYear - 1920, 0), (idx) => {
        selYear = 1920 + idx;
        syncDate();
      });
      return;
    }

    if (cfg.type === "country") {
      el.onboardingBody.innerHTML = `
        <h1 class="question-title">Where do you live?</h1>
        <p class="question-subtitle">Used as your baseline life expectancy.</p>
        <div class="wheel-group">
          <div class="wheel-picker-container">
            <div class="wheel-highlight"></div>
            <div id="wheel-country" class="wheel-column single-wheel"></div>
          </div>
        </div>
      `;
      const labels = COUNTRIES.map((c) => c.key);
      const selectedIdx = Math.max(labels.indexOf(draft.country), 0);
      buildWheel(document.getElementById("wheel-country"), labels, selectedIdx, (idx) => {
        draft.country = labels[idx];
      });
      return;
    }

    if (cfg.type === "choice") {
      const options = FACTORS[cfg.field];
      el.onboardingBody.innerHTML = `
        <h1 class="question-title">${cfg.title}</h1>
        <p class="question-subtitle">${cfg.subtitle}</p>
        <div class="choice-list" id="choice-list"></div>
      `;
      const listEl = document.getElementById("choice-list");
      options.forEach((opt) => {
        const btn = document.createElement("button");
        btn.type = "button";
        const isSel = draft[cfg.field] === opt.key;
        btn.className = "choice-card" + (isSel ? " selected" : "");
        btn.innerHTML = `
          <span>${opt.key}</span>
          <span class="choice-radio">${isSel ? `<svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"></polyline></svg>` : ""}</span>
        `;
        btn.addEventListener("click", () => {
          draft[cfg.field] = opt.key;
          renderOnboardingStep();
        });
        listEl.appendChild(btn);
      });
      return;
    }

    if (cfg.type === "summary") {
      const preview = { ...draft, useCustomLifespan: false };
      const snap = computeSnapshot(preview);
      el.onboardingBody.innerHTML = `
        <h1 class="question-title">Your estimated deadline</h1>
        <p class="question-subtitle">Calculated from your country, age survival curve, health, family history, and lifestyle.</p>
        <div class="summary-box">
          <div class="summary-big-age">${snap.estimatedLifespanWholeYears}</div>
          <div class="summary-big-label">ESTIMATED LIFESPAN (YEARS)</div>
          <div class="card-divider" style="margin-top: 18px;"></div>
          <div class="summary-stats-row">
            <div>
              <div class="summary-stat-label">Estimated date</div>
              <div class="summary-stat-val">${formatShortDate(snap.targetDate)}</div>
            </div>
            <div>
              <div class="summary-stat-label">Days remaining</div>
              <div class="summary-stat-val">${snap.totalDaysLeft.toLocaleString()}</div>
            </div>
          </div>
        </div>
        <p class="summary-disclaimer">For mindfulness and motivation only — not medical advice.</p>
      `;
    }
  }

  el.onboardingBackBtn.addEventListener("click", () => {
    const minStep = onboardingState.isRecalculating ? 1 : 0;
    if (onboardingState.step <= minStep) {
      if (onboardingState.isRecalculating) closeOnboarding(false);
    } else {
      onboardingState.step -= 1;
      renderOnboardingStep();
    }
  });

  el.onboardingContinueBtn.addEventListener("click", () => {
    if (onboardingState.step < MAX_STEP) {
      onboardingState.step += 1;
      renderOnboardingStep();
    } else {
      closeOnboarding(true);
    }
  });

  // ==================== MANUAL AGE MODAL ====================
  let manualAgeDraft = 80;

  function openManualAgeModal() {
    manualAgeDraft = Math.min(Math.max(computeSnapshot(profile).estimatedLifespanWholeYears, 40), 120);
    el.manualBirthInput.value = profile.birthDate;
    el.manualBirthInput.max = formatISODate(new Date());
    el.manualAgeModal.classList.remove("hidden");

    const ages = [];
    for (let a = 40; a <= 120; a++) ages.push(`${a} years`);
    buildWheel(el.manualAgeWheel, ages, manualAgeDraft - 40, (idx) => {
      manualAgeDraft = 40 + idx;
    });
  }

  el.btnManualAge.addEventListener("click", openManualAgeModal);
  el.manualAgeBackBtn.addEventListener("click", () => el.manualAgeModal.classList.add("hidden"));
  el.manualAgeSaveBtn.addEventListener("click", () => {
    if (el.manualBirthInput.value) {
      profile.birthDate = el.manualBirthInput.value;
    }
    profile.useCustomLifespan = true;
    profile.customLifespanYears = manualAgeDraft;
    saveProfile(profile);
    el.manualAgeModal.classList.add("hidden");
    renderAll();
  });

  el.btnGuidedQuestions.addEventListener("click", () => openOnboarding(true));

  // ==================== TABS ====================
  function switchTab(tabName) {
    activeTab = tabName;
    el.tabBtns.forEach((btn) => btn.classList.toggle("active", btn.dataset.tab === tabName));
    Object.entries(el.tabPanels).forEach(([key, panel]) => {
      panel.classList.toggle("active", key === tabName);
    });
    if (tabName === "lifeWeeks") {
      requestAnimationFrame(() => renderLifeGrid(computeSnapshot(profile)));
    } else if (tabName === "widgets") {
      requestAnimationFrame(() => renderWidgetCanvases(computeSnapshot(profile)));
    }
  }

  el.tabBtns.forEach((btn) => {
    btn.addEventListener("click", () => switchTab(btn.dataset.tab));
  });

  // ==================== CANVAS RENDERERS ====================
  function drawLifeGridCanvas(canvas, container, snap, columns, isWidget) {
    const rect = container.getBoundingClientRect();
    if (rect.width < 10 || rect.height < 10) return;

    const dpr = Math.min(window.devicePixelRatio || 1, 3);
    canvas.width = Math.round(rect.width * dpr);
    canvas.height = Math.round(rect.height * dpr);
    canvas.style.width = `${rect.width}px`;
    canvas.style.height = `${rect.height}px`;

    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, rect.width, rect.height);

    const total = snap.totalWeeks;
    const rows = Math.max(Math.ceil(total / columns), 1);

    if (isWidget) {
      const stepX = rect.width / columns;
      const stepY = rect.height / rows;
      const dotSize = Math.max(Math.min(stepX, stepY) * 0.7, 1.3);
      const radius = dotSize / 2;

      for (let i = 0; i < total; i++) {
        const r = Math.floor(i / columns);
        const c = i % columns;
        const cx = (c + 0.5) * stepX;
        const cy = (r + 0.5) * stepY;

        ctx.fillStyle =
          i < snap.weeksLived ? "#ffffff" : i === snap.weeksLived ? "#e86b38" : "#4d4d4d";
        ctx.beginPath();
        ctx.arc(cx, cy, radius, 0, Math.PI * 2);
        ctx.fill();
      }
    } else {
      const gap = 1.4;
      const maxByW = (rect.width - gap * (columns - 1)) / columns;
      const maxByH = (rect.height - gap * (rows - 1)) / rows;
      const cell = Math.max(Math.min(maxByW, maxByH), 1.5);
      const gridW = columns * cell + (columns - 1) * gap;
      const gridH = rows * cell + (rows - 1) * gap;
      const ox = Math.max((rect.width - gridW) / 2, 0);
      const oy = Math.max((rect.height - gridH) / 2, 0);
      const radius = Math.max(cell * 0.16, 0.6);

      for (let i = 0; i < total; i++) {
        const r = Math.floor(i / columns);
        const c = i % columns;
        const x = ox + c * (cell + gap);
        const y = oy + r * (cell + gap);

        ctx.fillStyle = i < snap.weeksLived ? "#ffffff" : "#2a2a2a";
        ctx.beginPath();
        ctx.roundRect(x, y, cell, cell, radius);
        ctx.fill();
      }
    }
  }

  function drawYearDaysCanvas(canvas, container, snap) {
    const rect = container.getBoundingClientRect();
    if (rect.width < 10 || rect.height < 10) return;

    const dpr = Math.min(window.devicePixelRatio || 1, 3);
    canvas.width = Math.round(rect.width * dpr);
    canvas.height = Math.round(rect.height * dpr);
    canvas.style.width = `${rect.width}px`;
    canvas.style.height = `${rect.height}px`;

    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, rect.width, rect.height);

    const columns = 19;
    const total = snap.totalDaysInYear;
    const rows = Math.max(Math.ceil(total / columns), 1);
    const stepX = rect.width / columns;
    const stepY = rect.height / rows;
    const dotSize = Math.max(Math.min(stepX, stepY) * 0.66, 1.8);
    const radius = dotSize / 2;

    for (let i = 0; i < total; i++) {
      const r = Math.floor(i / columns);
      const c = i % columns;
      const cx = (c + 0.5) * stepX;
      const cy = (r + 0.5) * stepY;
      const dayNumber = i + 1;

      ctx.fillStyle =
        dayNumber < snap.dayOfYear ? "#ffffff" : dayNumber === snap.dayOfYear ? "#e86b38" : "#4d4d4d";
      ctx.beginPath();
      ctx.arc(cx, cy, radius, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  function renderLifeGrid(snap) {
    el.weeksSummaryText.textContent = `You've lived ${snap.weeksLived.toLocaleString()} of ${snap.totalWeeks.toLocaleString()} weeks (${snap.percentLivedOneDecimal} of your predicted life).`;
    drawLifeGridCanvas(el.lifeGridCanvas, el.lifeGridContainer, snap, 52, false);
  }

  function renderWidgetCanvases(snap) {
    el.widgetLifeFooter.textContent = `${snap.percentLivedOneDecimal} to ${snap.estimatedLifespanWholeYears}`;
    el.widgetYearFooter.innerHTML = `<span class="orange">${snap.daysLeftInYear}d left</span> · ${snap.yearPercentFormatted}`;
    drawLifeGridCanvas(el.widgetLifeCanvas, el.widgetLifeCanvas.parentElement, snap, 36, true);
    drawYearDaysCanvas(el.widgetYearCanvas, el.widgetYearCanvas.parentElement, snap);
  }

  // ==================== LIVE TICK & RENDER ====================
  function renderLiveNumbers() {
    const snap = computeSnapshot(profile);
    const yrs = pad2(snap.yearsLeft);
    const day = pad2(snap.daysInYearLeft);
    const hrs = pad2(snap.hoursLeft);
    const min = pad2(snap.minutesLeft);
    const sec = pad2(snap.secondsLeft);

    el.cdYrs.textContent = yrs;
    el.cdDay.textContent = day;
    el.cdHrs.textContent = hrs;
    el.cdMin.textContent = min;
    el.cdSec.textContent = sec;

    el.wYrs.textContent = yrs;
    el.wDay.textContent = day;
    el.wHrs.textContent = hrs;
    el.wMin.textContent = min;

    el.dkYrs.textContent = yrs;
    el.dkDay.textContent = day;
    el.dkHrs.textContent = hrs;
    el.dkMin.textContent = min;
    el.dkSec.textContent = sec;
  }

  function renderAll() {
    const snap = computeSnapshot(profile);
    renderLiveNumbers();
    if (activeTab === "lifeWeeks") renderLifeGrid(snap);
    if (activeTab === "widgets") renderWidgetCanvases(snap);
  }

  // ==================== MENU SHEET, NOTIFICATIONS & DESK CLOCK ====================
  function renderQuote() {
    const q = STOIC_QUOTES[((quoteIndex % STOIC_QUOTES.length) + STOIC_QUOTES.length) % STOIC_QUOTES.length];
    el.menuQuoteText.textContent = `"${q.text}"`;
    el.menuQuoteAuthor.textContent = `— ${q.author}`;
  }

  function openMenu() {
    const snap = computeSnapshot(profile);
    el.menuLifespanVal.textContent = `${snap.estimatedLifespanWholeYears} years`;
    el.menuDateVal.textContent = formatShortDate(snap.targetDate);
    el.notifToggle.checked = notifPrefs.enabled;
    el.notifTime.value = notifPrefs.time;
    el.notifFreq.value = String(notifPrefs.freq);
    el.notifDetails.classList.toggle("hidden", !notifPrefs.enabled);
    renderQuote();
    el.menuBackdrop.classList.remove("hidden");
  }

  function closeMenu() {
    el.menuBackdrop.classList.add("hidden");
  }

  el.menuOpenBtn.addEventListener("click", openMenu);
  el.menuDoneBtn.addEventListener("click", closeMenu);
  el.menuBackdrop.addEventListener("click", (e) => {
    if (e.target === el.menuBackdrop) closeMenu();
  });

  el.quoteNextBtn.addEventListener("click", () => {
    quoteIndex += 1;
    renderQuote();
  });

  function sendNotificationNow(title, body) {
    if ("Notification" in window && Notification.permission === "granted") {
      new Notification(title, { body, icon: "./icons/icon-192.png" });
    }
  }

  el.notifToggle.addEventListener("change", async () => {
    if (el.notifToggle.checked) {
      if ("Notification" in window && Notification.permission === "default") {
        await Notification.requestPermission();
      }
      notifPrefs.enabled = true;
    } else {
      notifPrefs.enabled = false;
    }
    saveNotifPrefs(notifPrefs);
    el.notifDetails.classList.toggle("hidden", !notifPrefs.enabled);
  });

  el.notifTime.addEventListener("change", () => {
    notifPrefs.time = el.notifTime.value || "09:00";
    saveNotifPrefs(notifPrefs);
  });

  el.notifFreq.addEventListener("change", () => {
    notifPrefs.freq = Number(el.notifFreq.value) || 1;
    saveNotifPrefs(notifPrefs);
  });

  el.notifTestBtn.addEventListener("click", () => {
    const snap = computeSnapshot(profile);
    const q = STOIC_QUOTES[quoteIndex % STOIC_QUOTES.length];
    el.notifTestBtn.textContent = "Test alert scheduled (3s)";
    clearTimeout(notifTimer);
    notifTimer = setTimeout(() => {
      sendNotificationNow(
        `Memento Mori · ${snap.totalDaysLeft.toLocaleString()} days left`,
        `"${q.text}" — ${q.author}`
      );
      el.notifTestBtn.textContent = "Send test alert";
    }, 3000);
  });

  // Desk Clock / StandBy with Screen Wake Lock API
  async function openDeskClock() {
    closeMenu();
    el.deskClockOverlay.classList.remove("hidden");
    renderLiveNumbers();
    if ("wakeLock" in navigator) {
      try {
        wakeLock = await navigator.wakeLock.request("screen");
      } catch {}
    }
  }

  function closeDeskClock() {
    el.deskClockOverlay.classList.add("hidden");
    if (wakeLock) {
      wakeLock.release().catch(() => {});
      wakeLock = null;
    }
  }

  el.openDeskClockBtn.addEventListener("click", openDeskClock);
  el.deskClockOverlay.addEventListener("click", closeDeskClock);

  // ==================== RESIZE & INIT ====================
  window.addEventListener("resize", () => {
    if (!onboardingState.active) {
      const snap = computeSnapshot(profile);
      if (activeTab === "lifeWeeks") renderLifeGrid(snap);
      if (activeTab === "widgets") renderWidgetCanvases(snap);
    }
  });

  if ("serviceWorker" in navigator) {
    window.addEventListener("load", () => {
      navigator.serviceWorker.register("./sw.js").catch(() => {});
    });
  }

  if (!profile.hasCompletedOnboarding) {
    openOnboarding(false);
  } else {
    el.mainApp.classList.remove("hidden");
    renderAll();
  }

  setInterval(renderLiveNumbers, 1000);
})();
