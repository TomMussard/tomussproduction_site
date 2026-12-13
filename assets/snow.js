/* ═══════════════════════════════════════════════════════════════════════════
   TOMUSS PRODUCTION — Overlay de neige
   ---------------------------------------------------------------------------
   Chargé par partials.js, donc actif sur toutes les pages.

   - Ne tourne que pendant la saison (voir SAISON ci-dessous).
   - Les flocons s'écartent du curseur.
   - Se coupe quand l'onglet n'est pas visible (zéro CPU en arrière-plan).
   - Respecte prefers-reduced-motion.
   - Petit bouton flocon en bas à gauche pour couper/remettre ; le choix est
     retenu dans le navigateur du visiteur.
   - window.snowBurst() déclenche une bourrasque (utilisé par l'easter egg).

   POUR TOUT COUPER APRÈS L'HIVER : passer FORCE_OFF à true, ou supprimer la
   ligne qui charge ce fichier dans partials.js.
   ═══════════════════════════════════════════════════════════════════════════ */
(function () {
  'use strict';

  const FORCE_OFF = false;
  /* Saison : du 1er décembre au 15 janvier inclus. */
  const SAISON = d => {
    const m = d.getMonth(), j = d.getDate();
    return (m === 11) || (m === 0 && j <= 15);
  };

  if (FORCE_OFF || !SAISON(new Date())) return;

  const reduit = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduit) return;

  const CLE = 'tp_neige';
  let actif = true;
  try { actif = localStorage.getItem(CLE) !== 'off'; } catch (e) {}

  /* ── Canvas ───────────────────────────────────────────────────────────── */
  const cv = document.createElement('canvas');
  cv.id = 'tp-neige';
  cv.setAttribute('aria-hidden', 'true');
  cv.style.cssText =
    'position:fixed;inset:0;width:100%;height:100%;pointer-events:none;' +
    'z-index:998;opacity:0;transition:opacity .9s ease';
  document.body.appendChild(cv);
  const ctx = cv.getContext('2d', { alpha: true });

  let L = 0, H = 0, dpr = 1;
  function taille() {
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    L = window.innerWidth;
    H = window.innerHeight;
    cv.width  = Math.floor(L * dpr);
    cv.height = Math.floor(H * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }
  taille();

  /* ── Flocons ──────────────────────────────────────────────────────────── */
  const mobile  = L < 760;
  const NOMBRE  = mobile ? 42 : 90;
  const flocons = [];
  const r = (a, b) => a + Math.random() * (b - a);

  function neuf(enHaut) {
    return {
      x: r(0, L),
      y: enHaut ? r(-H, 0) : r(0, H),
      ray: r(0.9, 2.9),
      vy: r(14, 42),            // px par seconde
      vx: r(-7, 7),
      phase: r(0, Math.PI * 2),
      amp: r(6, 20),
      alpha: r(0.25, 0.8)
    };
  }
  for (let i = 0; i < NOMBRE; i++) flocons.push(neuf(false));

  /* Bourrasques : utilisées par snowBurst(), retombent toutes seules. */
  const rafales = [];

  /* ── Souris ───────────────────────────────────────────────────────────── */
  let sx = -9999, sy = -9999;
  const RAYON = 110;
  window.addEventListener('pointermove', e => { sx = e.clientX; sy = e.clientY; }, { passive: true });
  window.addEventListener('pointerleave', () => { sx = sy = -9999; }, { passive: true });

  /* ── Boucle ───────────────────────────────────────────────────────────── */
  let dernier = performance.now();
  let frame = null;
  let visible = !document.hidden;

  function dessine(t) {
    frame = requestAnimationFrame(dessine);
    const dt = Math.min((t - dernier) / 1000, 0.05);   // borne les gros sauts
    dernier = t;
    if (!visible || !actif) return;

    ctx.clearRect(0, 0, L, H);
    ctx.fillStyle = '#F4EFE6';

    const tous = flocons.concat(rafales);
    for (let i = 0; i < tous.length; i++) {
      const f = tous[i];
      f.phase += dt * 1.1;
      f.y += f.vy * dt;
      f.x += (f.vx + Math.sin(f.phase) * f.amp * 0.35) * dt;

      /* Le curseur repousse les flocons proches. */
      const dx = f.x - sx, dy = f.y - sy;
      const d2 = dx * dx + dy * dy;
      if (d2 < RAYON * RAYON) {
        const d = Math.sqrt(d2) || 1;
        const force = (1 - d / RAYON) * 52 * dt;
        f.x += (dx / d) * force;
        f.y += (dy / d) * force;
      }

      if (f.y - f.ray > H) {
        if (f.rafale) { f.mort = true; }
        else { Object.assign(f, neuf(true)); f.y = -f.ray - r(0, 60); }
      }
      if (f.x < -24) f.x = L + 24;
      else if (f.x > L + 24) f.x = -24;

      ctx.globalAlpha = f.alpha;
      ctx.beginPath();
      ctx.arc(f.x, f.y, f.ray, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;

    for (let i = rafales.length - 1; i >= 0; i--) if (rafales[i].mort) rafales.splice(i, 1);
  }

  /* ── Pause hors écran ─────────────────────────────────────────────────── */
  document.addEventListener('visibilitychange', () => {
    visible = !document.hidden;
    dernier = performance.now();
  });

  let tmr;
  window.addEventListener('resize', () => {
    clearTimeout(tmr);
    tmr = setTimeout(taille, 180);
  }, { passive: true });

  /* ── Bouton ───────────────────────────────────────────────────────────── */
  const btn = document.createElement('button');
  btn.id = 'tp-neige-btn';
  btn.type = 'button';
  btn.style.cssText =
    'position:fixed;bottom:28px;left:28px;z-index:200;width:40px;height:40px;' +
    'border-radius:50%;border:1px solid rgba(244,239,230,.22);' +
    'background:rgba(15,15,15,.85);color:#F4EFE6;font-size:16px;line-height:1;' +
    'cursor:pointer;display:flex;align-items:center;justify-content:center;' +
    'backdrop-filter:blur(8px);transition:opacity .25s,transform .25s;opacity:.45';
  btn.addEventListener('mouseenter', () => { btn.style.opacity = '1'; btn.style.transform = 'scale(1.08)'; });
  btn.addEventListener('mouseleave', () => { btn.style.opacity = '.45'; btn.style.transform = 'none'; });

  function majBouton() {
    btn.textContent = actif ? '❄' : '✳';
    btn.setAttribute('aria-label', actif ? 'Couper la neige' : 'Remettre la neige');
    btn.title = actif ? 'Couper la neige' : 'Remettre la neige';
    cv.style.opacity = actif ? '1' : '0';
  }

  btn.addEventListener('click', () => {
    actif = !actif;
    try { localStorage.setItem(CLE, actif ? 'on' : 'off'); } catch (e) {}
    if (actif) { dernier = performance.now(); }
    else { ctx.clearRect(0, 0, L, H); }
    majBouton();
  });
  document.body.appendChild(btn);

  /* ── Bourrasque, pour l'easter egg ────────────────────────────────────── */
  window.snowBurst = function (n) {
    if (!actif) return;
    const total = Math.min(n || 90, 200);
    for (let i = 0; i < total; i++) {
      const f = neuf(true);
      f.y = r(-H * 0.7, -10);
      f.vy = r(90, 230);
      f.ray = r(1.4, 4.2);
      f.alpha = r(.5, 1);
      f.rafale = true;
      rafales.push(f);
    }
  };

  majBouton();
  requestAnimationFrame(t => { dernier = t; dessine(t); });
})();
