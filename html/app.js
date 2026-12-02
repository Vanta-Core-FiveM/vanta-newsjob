// vanta-newsjob page: the camera overlays (news lower third, film letterbox), the headline box and the garage menu.
(() => {
    const $ = (s) => document.querySelector(s);
    const esc = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
    const IN_GAME = typeof window.GetParentResourceName === 'function';
    const post = (event, data) =>
        IN_GAME
            ? fetch(`https://${GetParentResourceName()}/${event}`, { method: 'POST', body: JSON.stringify(data || {}) }).catch(() => {})
            : console.log('[preview]', event, data);

    // ── camera overlay ──
    function overlay(d) {
        const el = $('#overlay');
        el.classList.toggle('is-hidden', !d.show);
        if (!d.show) return;
        const t = d.text || {};
        const film = d.mode === 'film';
        el.classList.toggle('is-film', film);
        el.innerHTML = `
            ${film ? '<div class="nw-bar nw-bar--top"></div><div class="nw-bar nw-bar--bottom"></div>' : ''}
            <div class="nw-frame"><i></i><i></i><i></i><i></i></div>
            <div class="nw-top">
                <div class="nw-brand">${film ? `<span class="nw-badge">${esc(t.rec)}</span>` : `<span class="nw-badge">${esc(t.live)}</span>${esc(t.brand)}`}</div>
                <div class="nw-clock" id="clock">${esc(d.clock)}</div>
            </div>
            <div class="nw-hint">${esc(t.hint)}</div>
            ${film ? '' : `
            <div class="nw-lower">
                <div class="nw-lower__tag">${esc(t.breaking)}</div>
                <div class="nw-lower__headline">${esc(d.headline)}</div>
                <div class="nw-lower__ticker"><span>${esc(t.ticker)}</span></div>
            </div>`}`;
    }

    function clock(d) {
        const el = $('#clock');
        if (el) el.textContent = d.clock || '';
    }

    // ── headline box ──
    function headline(d) {
        const el = $('#headline');
        el.classList.toggle('is-hidden', !d.show);
        if (!d.show) return;
        const t = d.text || {};
        const max = Number(d.max) || 80;
        el.innerHTML = `
            <form class="v-panel nw-dialog__card" id="headline-form">
                <h3>${icon('camera')}${esc(t.title)}</h3>
                <input class="v-input" id="headline-input" maxlength="${max}" autocomplete="off" spellcheck="false">
                <div class="nw-dialog__foot">
                    <span class="nw-dialog__count" id="headline-count"></span>
                    <div class="nw-dialog__buttons">
                        <button type="button" class="v-btn" data-cancel>${esc(t.cancel)}</button>
                        <button type="submit" class="v-btn v-btn--primary">${esc(t.save)}</button>
                    </div>
                </div>
            </form>`;
        const input = $('#headline-input');
        const count = () => { $('#headline-count').textContent = `${input.value.length}/${max}`; };
        input.value = String(d.value ?? '').slice(0, max);
        input.addEventListener('input', count);
        count();
        input.focus();
        input.select();
    }

    const closeHeadline = (text) => {
        $('#headline').classList.add('is-hidden');
        post('headline', text === undefined ? {} : { text });
    };
    $('#headline').addEventListener('submit', (e) => {
        e.preventDefault();
        closeHeadline($('#headline-input').value);
    });
    $('#headline').addEventListener('click', (e) => {
        if (e.target.closest('[data-cancel]')) closeHeadline();
    });

    // ── list menu ──
    let menuItems = [];
    function menu(d) {
        const el = $('#menu');
        el.classList.toggle('is-hidden', !d.show);
        if (!d.show) return;
        menuItems = d.items || [];
        el.innerHTML = `
            <div class="v-panel nw-menu__card">
                <header class="nw-menu__head"><h3>${icon('van')}${esc(d.title)}</h3><button type="button" class="nw-menu__close" data-close title="Close">${icon('x')}</button></header>
                <div class="nw-menu__list">
                    ${menuItems.map((item, i) => `
                        <button type="button" class="nw-menu__item" data-index="${i + 1}">
                            <strong>${esc(item.label)}</strong>${item.sub ? `<small>${esc(item.sub)}</small>` : ''}
                        </button>`).join('') || '<p class="nw-menu__empty">Nothing here</p>'}
                </div>
            </div>`;
    }

    $('#menu').addEventListener('click', (e) => {
        if (e.target.closest('[data-close]')) return post('menuClose');
        const item = e.target.closest('[data-index]');
        if (item) post('menuSelect', { index: Number(item.dataset.index) });
    });
    window.addEventListener('keydown', (e) => {
        if (e.key !== 'Escape') return;
        if (!$('#headline').classList.contains('is-hidden')) closeHeadline();
        else if (!$('#menu').classList.contains('is-hidden')) post('menuClose');
    });

    const handlers = { overlay, clock, headline, menu };
    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (handlers[d.action]) handlers[d.action](d.data || {});
    });

    // Outside the game: sample screens to check the layout (?news, ?film, ?headline, ?menu)
    if (!IN_GAME) {
        document.body.style.background = 'linear-gradient(180deg, #64748b, #1e293b)';
        const q = location.search.slice(1) || 'news';
        const text = {
            brand: 'WEAZEL NEWS', live: 'LIVE', rec: 'REC', breaking: 'BREAKING NEWS',
            ticker: 'Weazel News Exclusive · Stay tuned for more on this developing story',
            hint: q === 'film' ? 'Backspace exit · Scroll zoom' : 'Backspace exit · G headline · Scroll zoom',
        };
        if (q === 'news' || q === 'headline') overlay({ show: true, mode: 'news', clock: '07:00', headline: 'Pileup on the Del Perro Freeway <b>closes</b> two lanes', text });
        if (q === 'film') overlay({ show: true, mode: 'film', clock: '21:45', text });
        if (q === 'headline') headline({ show: true, value: 'Pileup on the Del Perro Freeway', max: 80, text: { title: 'Headline', save: 'Save', cancel: 'Cancel' } });
        if (q === 'menu') menu({ show: true, title: 'Weazel News Helicopters', items: [{ label: 'Frogger', sub: 'frogger' }, { label: 'Conada', sub: 'conada' }] });
    }

    // Accent colour from vanta-core
    if (IN_GAME) {
        fetch(`https://${GetParentResourceName()}/vantaAccent`, { method: 'POST', body: '{}' })
            .then((r) => r.json())
            .then((d) => {
                if (d && typeof d.accent === 'string' && /^#[0-9a-f]{3,8}$/i.test(d.accent)) {
                    document.documentElement.style.setProperty('--v-accent', d.accent);
                }
            })
            .catch(() => {});
    }
})();
