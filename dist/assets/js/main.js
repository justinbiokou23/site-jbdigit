/* ==========================================================================
   JBDigit — interactions & animations (sans dépendance)
   Tout est désactivé ou simplifié si prefers-reduced-motion est actif.
   ========================================================================== */
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const finePointer = matchMedia('(hover: hover) and (pointer: fine)').matches;
  const desktop = () => innerWidth >= 768;

  /* ---------- Titres découpés en mots ---------------------------------- */
  $$('[data-split]').forEach((el) => {
    let w = 0;
    const walk = (node) => {
      Array.from(node.childNodes).forEach((child) => {
        if (child.nodeType === 3) {
          const frag = document.createDocumentFragment();
          child.textContent.split(/(\s+)/).forEach((part) => {
            if (!part) return;
            if (/^\s+$/.test(part)) { frag.appendChild(document.createTextNode(' ')); return; }
            const outer = document.createElement('span');
            outer.className = 'split-word';
            const inner = document.createElement('span');
            inner.style.setProperty('--w', w++);
            inner.textContent = part;
            outer.appendChild(inner);
            frag.appendChild(outer);
          });
          child.replaceWith(frag);
        } else if (child.nodeType === 1 && child.matches('.text-gradient, [data-nosplit]')) {
          // élément conservé d'un bloc (dégradé de texte) mais animé comme un mot
          const outer = document.createElement('span');
          outer.className = 'split-word';
          child.replaceWith(outer);
          child.style.setProperty('--w', w++);
          outer.appendChild(child);
        } else if (child.nodeType === 1 && child.tagName !== 'BR') {
          walk(child);
        }
      });
    };
    walk(el);
    if (!el.hasAttribute('data-reveal')) el.setAttribute('data-reveal', 'fade');
  });

  /* ---------- Cascade : numérote les enfants de [data-stagger] ---------- */
  $$('[data-stagger]').forEach((group) => {
    Array.from(group.children).forEach((child, i) => {
      if (!child.hasAttribute('data-reveal')) child.setAttribute('data-reveal', group.dataset.stagger || '');
      child.style.setProperty('--i', i);
    });
  });

  /* ---------- Apparition au défilement --------------------------------- */
  const revealEls = $$('[data-reveal], .section-line, .step');
  if ('IntersectionObserver' in window && !reduce) {
    const io = new IntersectionObserver((entries) => {
      entries.forEach((e) => {
        if (e.isIntersecting) { e.target.classList.add('is-in'); io.unobserve(e.target); }
      });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.12 });
    revealEls.forEach((el) => io.observe(el));
  } else {
    revealEls.forEach((el) => el.classList.add('is-in'));
  }

  /* ---------- En-tête, progression, parallaxe, frise ------------------- */
  const header = $('#site-header');
  const progress = $('#progress');
  const parallax = $$('[data-parallax]');
  const timelines = $$('[data-timeline]');
  let lastY = scrollY, ticking = false;

  const onScroll = () => {
    const y = scrollY;
    const max = document.documentElement.scrollHeight - innerHeight;
    if (progress) progress.style.setProperty('--p', max > 0 ? (y / max).toFixed(4) : 0);
    if (header) {
      header.classList.toggle('is-scrolled', y > 20);
      const menuOpen = document.body.classList.contains('menu-open');
      header.classList.toggle('is-hidden', !menuOpen && y > 500 && y > lastY + 4);
      if (y < lastY - 4) header.classList.remove('is-hidden');
    }
    if (!reduce && desktop()) {
      parallax.forEach((el) => {
        const r = el.getBoundingClientRect();
        const speed = parseFloat(el.dataset.parallax) || 0.15;
        const center = r.top + r.height / 2 - innerHeight / 2;
        el.style.setProperty('--py', `${(-center * speed).toFixed(1)}px`);
      });
    }
    timelines.forEach((tl) => {
      const r = tl.getBoundingClientRect();
      const v = Math.min(1, Math.max(0, (innerHeight * 0.6 - r.top) / r.height));
      tl.style.setProperty('--tl', reduce ? 1 : v.toFixed(3));
    });
    lastY = y;
    ticking = false;
  };
  addEventListener('scroll', () => { if (!ticking) { ticking = true; requestAnimationFrame(onScroll); } }, { passive: true });
  addEventListener('resize', onScroll, { passive: true });
  onScroll();

  /* ---------- Menu mobile ---------------------------------------------- */
  const toggle = $('#menu-toggle');
  const menu = $('#menu');
  if (toggle && menu) {
    const setMenu = (open) => {
      menu.classList.toggle('is-open', open);
      menu.setAttribute('aria-hidden', String(!open));
      toggle.setAttribute('aria-expanded', String(open));
      toggle.setAttribute('aria-label', open ? 'Fermer le menu' : 'Ouvrir le menu');
      document.body.classList.toggle('menu-open', open);
      document.body.style.overflow = open ? 'hidden' : '';
      if (open) header && header.classList.remove('is-hidden');
    };
    toggle.addEventListener('click', () => setMenu(toggle.getAttribute('aria-expanded') !== 'true'));
    $$('a', menu).forEach((a) => a.addEventListener('click', () => setMenu(false)));
    addEventListener('keydown', (e) => { if (e.key === 'Escape') setMenu(false); });
  }

  /* ---------- Halo des cartes + inclinaison 3D + boutons magnétiques --- */
  if (finePointer && !reduce) {
    document.addEventListener('pointermove', (e) => {
      const card = e.target.closest && e.target.closest('.card');
      if (card) {
        const r = card.getBoundingClientRect();
        card.style.setProperty('--mx', `${e.clientX - r.left}px`);
        card.style.setProperty('--my', `${e.clientY - r.top}px`);
      }
    }, { passive: true });

    $$('[data-tilt]').forEach((el) => {
      const max = parseFloat(el.dataset.tilt) || 6;
      el.addEventListener('pointermove', (e) => {
        const r = el.getBoundingClientRect();
        const x = (e.clientX - r.left) / r.width - 0.5;
        const y = (e.clientY - r.top) / r.height - 0.5;
        el.classList.add('is-tilting');
        el.style.setProperty('--ry', `${(x * max).toFixed(2)}deg`);
        el.style.setProperty('--rx', `${(-y * max).toFixed(2)}deg`);
      });
      el.addEventListener('pointerleave', () => {
        el.classList.remove('is-tilting');
        el.style.setProperty('--rx', '0deg');
        el.style.setProperty('--ry', '0deg');
      });
    });

    $$('[data-magnetic]').forEach((el) => {
      el.addEventListener('pointermove', (e) => {
        const r = el.getBoundingClientRect();
        el.style.setProperty('--mx-btn', `${((e.clientX - r.left - r.width / 2) * 0.18).toFixed(1)}px`);
        el.style.setProperty('--my-btn', `${((e.clientY - r.top - r.height / 2) * 0.28).toFixed(1)}px`);
      });
      el.addEventListener('pointerleave', () => { el.style.setProperty('--mx-btn', '0px'); el.style.setProperty('--my-btn', '0px'); });
    });

    $$('[data-cursor-glow]').forEach((zone) => {
      zone.addEventListener('pointermove', (e) => {
        const r = zone.getBoundingClientRect();
        zone.style.setProperty('--cx', `${e.clientX - r.left}px`);
        zone.style.setProperty('--cy', `${e.clientY - r.top}px`);
      }, { passive: true });
    });
  }

  /* ---------- Compteurs animés ----------------------------------------- */
  const counters = $$('[data-count]');
  const runCounter = (el) => {
    const target = parseFloat(el.dataset.count);
    const suffix = el.dataset.suffix || '';
    const prefix = el.dataset.prefix || '';
    if (reduce) { el.textContent = prefix + target + suffix; return; }
    const t0 = performance.now(), dur = 1600;
    const step = (t) => {
      const p = Math.min(1, (t - t0) / dur);
      const eased = 1 - Math.pow(1 - p, 4);
      el.textContent = prefix + Math.round(target * eased) + suffix;
      if (p < 1) requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  };
  if ('IntersectionObserver' in window) {
    const co = new IntersectionObserver((entries) => entries.forEach((e) => {
      if (e.isIntersecting) { runCounter(e.target); co.unobserve(e.target); }
    }), { threshold: 0.6 });
    counters.forEach((c) => co.observe(c));
  } else counters.forEach(runCounter);

  /* ---------- Onglets (tarifs) ----------------------------------------- */
  $$('[role="tablist"]').forEach((list) => {
    const tabs = $$('[role="tab"]', list);
    const select = (tab, focus) => {
      tabs.forEach((t) => {
        const on = t === tab;
        t.setAttribute('aria-selected', String(on));
        t.tabIndex = on ? 0 : -1;
        const panel = document.getElementById(t.getAttribute('aria-controls'));
        if (panel) { panel.hidden = !on; panel.classList.toggle('is-active', on); }
      });
      if (focus) tab.focus();
    };
    tabs.forEach((t, i) => {
      t.addEventListener('click', () => select(t));
      t.addEventListener('keydown', (e) => {
        if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
          e.preventDefault();
          select(tabs[(i + (e.key === 'ArrowRight' ? 1 : tabs.length - 1)) % tabs.length], true);
        }
      });
    });
  });

  /* ---------- Quiz : quel service vous faut-il ? ------------------------ */
  const quiz = $('#quiz');
  if (quiz) {
    const answers = {};
    const result = $('#quiz-result', quiz);
    const services = {
      vitrine: { name: 'Site vitrine', url: '/site-jbdigit/creation-site-vitrine-benin/', text: "Un site vitrine professionnel pour présenter votre activité, rassurer vos prospects et recevoir des demandes de devis par WhatsApp ou formulaire." },
      ecommerce: { name: 'Site e-commerce', url: '/site-jbdigit/creation-site-ecommerce-benin/', text: "Une boutique en ligne avec catalogue, panier et paiement Mobile Money ou à la livraison pour vendre 24h/24, partout au Bénin." },
      seo: { name: 'SEO & référencement', url: '/site-jbdigit/referencement-seo-benin/', text: "Un accompagnement SEO pour apparaître sur Google quand vos clients recherchent vos services à Cotonou et au Bénin." },
    };
    const notes = {
      site: ' Comme vous avez déjà un site, nous commençons par analyser votre site actuel pour savoir s’il faut l’optimiser ou le refaire.',
      social: ' Vos pages Facebook, Instagram ou TikTok seront reliées au site pour convertir votre audience en clients.',
      none: '',
    };
    const decide = () => {
      if (!answers.situation || !answers.goal) return;
      const s = services[answers.goal];
      $('[data-quiz-name]', result).textContent = s.name;
      $('[data-quiz-text]', result).textContent = s.text + (notes[answers.situation] || '');
      $('[data-quiz-link]', result).href = s.url;
      const wa = $('[data-quiz-wa]', result);
      wa.href = wa.dataset.base + encodeURIComponent(`Bonjour JBDigit, le quiz me recommande : ${s.name}. Pouvons-nous en parler ?`);
      result.hidden = false;
      result.classList.remove('is-active'); void result.offsetWidth; result.classList.add('is-active');
    };
    $$('.quiz-opt', quiz).forEach((btn) => {
      btn.addEventListener('click', () => {
        const q = btn.dataset.q;
        $$(`.quiz-opt[data-q="${q}"]`, quiz).forEach((b) => b.setAttribute('aria-pressed', String(b === btn)));
        answers[q] = btn.dataset.v;
        decide();
      });
    });
  }

  /* ---------- Filtre du portfolio --------------------------------------- */
  const filters = $$('[data-filter]');
  if (filters.length) {
    const works = $$('.work[data-cat]');
    filters.forEach((f) => f.addEventListener('click', () => {
      const cat = f.dataset.filter;
      filters.forEach((b) => b.setAttribute('aria-pressed', String(b === f)));
      let i = 0;
      works.forEach((w) => {
        const show = cat === 'all' || w.dataset.cat.split(' ').includes(cat);
        w.classList.toggle('is-filtered-out', !show);
        w.classList.remove('is-filtering-in');
        if (show) { void w.offsetWidth; w.style.setProperty('--i', i++); w.classList.add('is-filtering-in'); }
      });
    }));
  }

  /* ---------- Formulaire -> WhatsApp ------------------------------------ */
  $$('form[data-wa-form]').forEach((form) => {
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      if (!form.checkValidity()) { form.reportValidity(); return; }
      const d = new FormData(form);
      const lines = [
        'Bonjour JBDigit,',
        '',
        `Nom : ${d.get('nom') || ''}`,
        d.get('entreprise') ? `Entreprise : ${d.get('entreprise')}` : '',
        d.get('telephone') ? `Téléphone : ${d.get('telephone')}` : '',
        d.get('service') ? `Service : ${d.get('service')}` : '',
        d.get('budget') ? `Budget : ${d.get('budget')}` : '',
        '',
        `${d.get('message') || ''}`,
      ].filter((l, i, a) => l !== '' || (a[i - 1] !== '' && i > 0));
      const url = `https://wa.me/${form.dataset.waForm}?text=${encodeURIComponent(lines.join('\n'))}`;
      window.open(url, '_blank', 'noopener');
      const ok = $('[data-form-ok]', form);
      if (ok) ok.hidden = false;
    });
  });

  /* ---------- Année / liens externes ------------------------------------ */
  $$('a[target="_blank"]').forEach((a) => { if (!a.rel.includes('noopener')) a.rel += ' noopener'; });

  /* ---------- Cookies (mesure d'audience uniquement si configurée) ----- */
  const banner = $('#cookie-banner');
  if (banner) {
    const ga = banner.dataset.ga;
    const KEY = 'jbdigit-consent';
    let choice = null;
    try { choice = localStorage.getItem(KEY); } catch (_) {}
    const loadGA = () => {
      if (!ga) return;
      const s = document.createElement('script');
      s.async = true; s.src = `https://www.googletagmanager.com/gtag/js?id=${ga}`;
      document.head.appendChild(s);
      window.dataLayer = window.dataLayer || [];
      window.gtag = function () { dataLayer.push(arguments); };
      gtag('js', new Date()); gtag('config', ga, { anonymize_ip: true });
    };
    if (ga && !choice) setTimeout(() => { banner.hidden = false; }, 1200);
    if (choice === 'accept') loadGA();
    $$('[data-consent]', banner).forEach((b) => b.addEventListener('click', () => {
      const v = b.dataset.consent;
      try { localStorage.setItem(KEY, v); } catch (_) {}
      banner.hidden = true;
      if (v === 'accept') loadGA();
    }));
  }
})();
