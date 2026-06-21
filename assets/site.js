/* АМ СЕРВИС — общий шапка/подвал/меню для всех страниц прототипа.
   Шапка и подвал генерируются здесь, чтобы на всех страницах было единообразно
   и правки делались в одном месте. */

const NAV = [
  { href: 'index.html',           label: 'Главная',        key: 'home' },
  { href: 'about.html',           label: 'О компании',     key: 'about' },
  { href: 'services.html',        label: 'Услуги',         key: 'services' },
  { href: 'projects.html',        label: 'Проекты',        key: 'projects' },
  { href: 'gallery.html',         label: 'Галерея',        key: 'gallery' },
  { href: 'contacts.html',        label: 'Контакты',       key: 'contacts' },
];

const PHONE_DISPLAY = '+7 926 174-96-66';
const PHONE_HREF = 'tel:+79261749666';

function renderHeader() {
  const active = document.body.dataset.page || '';
  const navLinks = NAV.map(n =>
    `<a href="${n.href}" class="${active === n.key ? 'is-active' : ''}">${n.label}</a>`
  ).join('');

  return `
  <div class="topbar">
    <div class="container">
      <div class="topbar__meta">
        <span>Инфраструктурное строительство и благоустройство</span>
        <span class="t-hide">Работаем по договору · официально</span>
      </div>
      <div class="topbar__meta">
        <a href="mailto:info@am-service.ru">info@am-service.ru</a>
        
      </div>
    </div>
  </div>
  <header class="header">
    <div class="container">
      <a href="index.html" class="logo">
        <img src="assets/logo.png" alt="АМ Сервис" class="logo__img" onerror="this.onerror=null;this.src='assets/logo.svg'">
        <span class="logo__txt">АМ&nbsp;Сервис<small>инфраструктура · благоустройство</small></span>
      </a>
      <nav class="nav" id="nav">${navLinks}
        <div class="nav__mobile">
          <span class="nav__label">Услуги</span>
          <a href="kotlovany.html">Разработка котлованов</a>
          <a href="vyvoz-grunta.html">Вывоз грунта</a>
          <a href="materialy.html">Песок, щебень, грунт</a>
          <a href="kommunikacii.html">Инженерные коммуникации</a>
          <a href="blagoustroystvo.html">Благоустройство</a>
          <a href="transport.html">Спецтехника и транспорт</a>
          <a href="${PHONE_HREF}" class="nav__phone">${PHONE_DISPLAY}</a>
          <a href="contacts.html" class="btn btn--primary btn--block" style="margin-top:8px">Оставить заявку</a>
        </div>
      </nav>
      <div class="header__cta">
        <a href="${PHONE_HREF}" class="header__phone">${PHONE_DISPLAY}</a>
        <a href="contacts.html" class="btn btn--primary">Оставить заявку</a>
        <button class="burger" id="burger" aria-label="Меню"><span></span><span></span><span></span></button>
      </div>
    </div>
  </header>`;
}

function renderFooter() {
  return `
  <footer class="footer">
    <div class="container">
      <div class="footer__top">
        <div class="footer__about">
          <a href="index.html" class="logo" style="color:#fff">
            <img src="assets/logo.png" alt="АМ Сервис" class="logo__img logo__img--footer" onerror="this.onerror=null;this.src='assets/logo.svg'">
            <span class="logo__txt" style="color:#fff">АМ&nbsp;Сервис</span>
          </a>
          <p>Инфраструктурное строительство, реконструкция инженерных коммуникаций, разработка котлованов, вывоз грунта, поставка нерудных материалов и комплексное благоустройство.</p>
        </div>
        <div>
          <h4>Услуги</h4>
          <ul>
            <li><a href="kotlovany.html">Разработка котлованов</a></li>
            <li><a href="vyvoz-grunta.html">Вывоз грунта</a></li>
            <li><a href="materialy.html">Песок, щебень, грунт</a></li>
            <li><a href="kommunikacii.html">Инженерные коммуникации</a></li>
            <li><a href="blagoustroystvo.html">Благоустройство</a></li>
            <li><a href="transport.html">Спецтехника и транспорт</a></li>
          </ul>
        </div>
        <div>
          <h4>Компания</h4>
          <ul>
            <li><a href="about.html">О компании</a></li>
            <li><a href="projects.html">Выполненные работы</a></li>
            <li><a href="gallery.html">Галерея</a></li>
            <li><a href="contacts.html">Контакты</a></li>
          </ul>
        </div>
        <div>
          <h4>Контакты</h4>
          <ul>
            <li><a href="${PHONE_HREF}">${PHONE_DISPLAY}</a></li>
            <li><a href="mailto:info@am-servis.ru">info@am-servis.ru</a></li>
            <li>Адрес — уточнить</li>
            <li>Пн–Сб, режим — уточнить</li>
          </ul>
          <a href="contacts.html" class="btn btn--primary" style="margin-top:18px; color: black">Связаться</a>
        </div>
      </div>
      <div class="footer__bottom">
        <span>© 2026 АМ Сервис.</span>
        <span>Политика конфиденциальности · Согласие на обработку ПДн</span>
      </div>
    </div>
  </footer>`;
}

document.addEventListener('DOMContentLoaded', () => {
  const h = document.getElementById('site-header');
  const f = document.getElementById('site-footer');
  if (h) h.innerHTML = renderHeader();
  if (f) f.innerHTML = renderFooter();

  // Мобильное меню
  const burger = document.getElementById('burger');
  const nav = document.getElementById('nav');
  if (burger && nav) {
    const closeMenu = () => { nav.classList.remove('is-open'); document.body.classList.remove('nav-open'); };
    burger.addEventListener('click', () => {
      const open = nav.classList.toggle('is-open');
      document.body.classList.toggle('nav-open', open);
    });
    // закрываем меню при выборе пункта
    nav.querySelectorAll('a').forEach(a => a.addEventListener('click', closeMenu));
  }

  // Декоративные вращающиеся фигуры на фоне тёмных секций
  document.querySelectorAll('.section--ink').forEach(sec => {
    const d = document.createElement('span');
    d.className = 'deco-shape';
    sec.insertBefore(d, sec.firstChild);
  });
  const decos = document.querySelectorAll('.deco-shape');

  // Плавное появление блоков при попадании в зону видимости
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (!reduceMotion && 'IntersectionObserver' in window) {
    const revealEls = document.querySelectorAll('.section-head, .service-card, .material-card, .feature, .project-card, .step, .split__media, .gallery .ph');
    revealEls.forEach(el => el.classList.add('reveal'));
    const io = new IntersectionObserver((entries) => {
      entries.forEach(e => { if (e.isIntersecting) { e.target.classList.add('is-in'); io.unobserve(e.target); } });
    }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });
    revealEls.forEach(el => io.observe(el));
  }

  // Кнопка «наверх» (появляется при прокрутке справа внизу)
  const toTop = document.createElement('button');
  toTop.className = 'to-top';
  toTop.setAttribute('aria-label', 'Наверх');
  toTop.innerHTML = '&#8593;';
  document.body.appendChild(toTop);
  toTop.addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));

  // Тень у шапки при прокрутке + показ кнопки «наверх»
  const header = document.querySelector('.header');
  const onScroll = () => {
    const y = window.scrollY;
    if (header) header.classList.toggle('is-scrolled', y > 8);
    toTop.classList.toggle('is-visible', y > 400);
    // плавно меняем угол фоновых фигур по мере прокрутки
    const rot = y * 0.03;
    decos.forEach(d => { d.style.transform = 'rotate(' + rot + 'deg)'; });
  };
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });

  // Если фото ещё не загружено в assets/img — убираем битую картинку,
  // и остаётся стилизованный плейсхолдер с подписью.
  document.querySelectorAll('.ph > img').forEach(img => {
    img.addEventListener('error', () => img.remove());
  });

  // ---- Лайтбокс с листанием: клик по фото/видео открывает просмотр поверх страницы ----
  // Список слайдов — все плитки галереи и видео-плитки в порядке на странице.
  const items = [];
  document.querySelectorAll('.gallery .ph, .ph--video').forEach(tile => {
    if (items.some(it => it.tile === tile)) return; // дедуп (плитка может попасть в оба селектора)
    const video = tile.getAttribute('data-video');
    let slide = null;
    if (video) slide = { type: 'video', src: video };
    else { const img = tile.querySelector('img'); if (img) slide = { type: 'image', src: img.getAttribute('src'), alt: img.getAttribute('alt') || '' }; }
    if (slide) items.push({ tile, slide });
  });
  const slides = items.map(it => it.slide);

  if (slides.length) {
    const lb = document.createElement('div');
    lb.className = 'lightbox';
    lb.innerHTML =
      '<button class="lightbox__close" aria-label="Закрыть">&times;</button>' +
      '<button class="lightbox__nav lightbox__nav--prev" aria-label="Назад">&#8249;</button>' +
      '<button class="lightbox__nav lightbox__nav--next" aria-label="Вперёд">&#8250;</button>' +
      '<div class="lightbox__content"><div class="lightbox__media"></div></div>';
    document.body.appendChild(lb);
    const lbMedia = lb.querySelector('.lightbox__media');
    const navBtns = lb.querySelectorAll('.lightbox__nav');
    let current = 0;

    const render = () => {
      const s = slides[current];
      lbMedia.innerHTML = s.type === 'video'
        ? '<video src="' + s.src + '" controls autoplay playsinline></video>'
        : '<img src="' + s.src + '" alt="' + s.alt + '">';
    };
    const openAt = i => {
      current = i;
      render();
      navBtns.forEach(b => b.style.display = slides.length > 1 ? 'grid' : 'none');
      lb.classList.add('is-open');
      document.body.classList.add('nav-open');
    };
    const closeLb = () => { lb.classList.remove('is-open'); document.body.classList.remove('nav-open'); lbMedia.innerHTML = ''; };
    const go = step => { current = (current + step + slides.length) % slides.length; render(); };

    lb.querySelector('.lightbox__close').addEventListener('click', closeLb);
    lb.querySelector('.lightbox__nav--prev').addEventListener('click', e => { e.stopPropagation(); go(-1); });
    lb.querySelector('.lightbox__nav--next').addEventListener('click', e => { e.stopPropagation(); go(1); });
    lb.addEventListener('click', e => { if (e.target === lb || e.target.classList.contains('lightbox__content')) closeLb(); });
    document.addEventListener('keydown', e => {
      if (!lb.classList.contains('is-open')) return;
      if (e.key === 'Escape') closeLb();
      else if (e.key === 'ArrowLeft') go(-1);
      else if (e.key === 'ArrowRight') go(1);
    });

    let sx = null;
    lb.addEventListener('touchstart', e => { sx = e.changedTouches[0].clientX; }, { passive: true });
    lb.addEventListener('touchend', e => {
      if (sx === null) return;
      const dx = e.changedTouches[0].clientX - sx;
      if (Math.abs(dx) > 50) go(dx < 0 ? 1 : -1);
      sx = null;
    }, { passive: true });

    items.forEach((it, i) => it.tile.addEventListener('click', () => openAt(i)));
  }

  // Демо-обработка форм (в прототипе заявка не отправляется)
  document.querySelectorAll('form[data-demo]').forEach(form => {
    form.addEventListener('submit', e => {
      e.preventDefault();
      form.innerHTML = '<div class="callout"><p><strong>Спасибо! Заявка отправлена.</strong><br>Это демонстрация прототипа — на боевом сайте здесь подключается реальная отправка и CRM.</p></div>';
    });
  });
});
