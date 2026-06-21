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
        <a href="mailto:info@am-servis.ru">info@am-servis.ru</a>
        <a href="${PHONE_HREF}">${PHONE_DISPLAY}</a>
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

  // Тень у шапки при прокрутке (визуально подчёркивает фиксацию)
  const header = document.querySelector('.header');
  if (header) {
    const onScroll = () => header.classList.toggle('is-scrolled', window.scrollY > 8);
    onScroll();
    window.addEventListener('scroll', onScroll, { passive: true });
  }

  // Если фото ещё не загружено в assets/img — убираем битую картинку,
  // и остаётся стилизованный плейсхолдер с подписью.
  document.querySelectorAll('.ph > img').forEach(img => {
    img.addEventListener('error', () => img.remove());
  });

  // Демо-обработка форм (в прототипе заявка не отправляется)
  document.querySelectorAll('form[data-demo]').forEach(form => {
    form.addEventListener('submit', e => {
      e.preventDefault();
      form.innerHTML = '<div class="callout"><p><strong>Спасибо! Заявка отправлена.</strong><br>Это демонстрация прототипа — на боевом сайте здесь подключается реальная отправка и CRM.</p></div>';
    });
  });
});
