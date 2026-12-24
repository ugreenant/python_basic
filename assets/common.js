/* =========================================================
   파이썬 기초 교안 공통 기능
   각 차시 HTML은 <body class="lesson" data-lesson="05"> 처럼 차시 번호를 적고,
   본문 끝에서 이 파일을 불러온 다음 필요한 활동만 PY.xxx()로 만들어요.

   자동으로 붙는 것
     - 슬라이드 넘기기(← → 키, 아래 버튼, 스와이프), 진행 막대, 목록으로 가기
     - .chk / .rst 버튼: 같은 슬라이드 안의 .fill 칸 채점·지우기
         data-a="정답|다른정답"  data-exact="1"(공백까지 정확히 비교)
     - .stepper 안의 .stage .step: '다음' 버튼으로 한 단계씩 보이기
   차시 스크립트에서 부르는 것
     PY.chips(el, [[이름, 맞으면1]...])        O/X 고르기
     PY.runner(el, {code, input, steps})       한 줄씩 실행 따라가기
     PY.bits(el, {n, signed, value})           비트 켜고 끄기
     PY.problems(el, [[단계, 색, [[번호, 제목, 힌트]...]]...])   백준 링크
     PY.quiz(el)                               확인 문제 (DB에서 불러와 서버에서 채점)
     PY.track(종류, 대상, 데이터)               차시별 도구의 사용 기록 남기기
   DB 연결은 config.js, 차시 목록은 course.js 에 있어요.
   ========================================================= */
window.PY = (() => {
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => [...r.querySelectorAll(s)];
  const pad = n => String(n).padStart(2, '0');
  const esc = s => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  const el = x => typeof x === 'string' ? $(x) : x;
  const lessonId = document.body.dataset.lesson || 'x';

  const root = document.body.dataset.root || '';

  /* ---------- DB (Supabase) ----------
     config.js에 url과 key가 있으면 Supabase를 불러와 연결해요. 없으면 null이 되고
     교안은 지금처럼 DB 없이 동작해요. */
  const CFG = window.PY_CONFIG || {};
  const SB_SRC = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.119.2/dist/umd/supabase.js';
  const db = (CFG.url && CFG.key) ? new Promise(res => {
    const sc = document.createElement('script');
    sc.src = SB_SRC;
    sc.onload = () => res(window.supabase.createClient(CFG.url, CFG.key));
    sc.onerror = () => res(null);
    document.head.appendChild(sc);
  }) : Promise.resolve(null);

  /* 로그인한 사람의 프로필 {id, name, role, ...}, 로그인 전이면 null */
  const me = db.then(async c => {
    if (!c) return null;
    const { data: { session } } = await c.auth.getSession();
    if (!session) return null;
    const { data } = await c.from('profiles').select('*').eq('id', session.user.id).maybeSingle();
    return data || { id: session.user.id, name: session.user.email, role: 'student' };
  }).catch(() => null);
  const loginUrl = () => `${root}login.html?next=${encodeURIComponent(location.href)}`;

  /* 손으로 채우기 결과 저장 (로그인했을 때만) */
  const record = async (sec, score, total, answers) => {
    const [c, u] = await Promise.all([db, me]);
    if (!c || !u || lessonId === 'x') return false;
    const { error } = await c.from('submissions').insert({
      lesson: lessonId, kind: 'fill', activity: sec?.getAttribute('aria-label') || '활동', score, total, answers
    });
    return !error;
  };
  const saved = (m, p) => p.then(ok => { if (ok) m.textContent += ' · 기록됨'; });

  /* ---------- 학습 활동 기록 ----------
     로그인한 학생이 교안에서 한 일을 events 테이블에 남겨요 (supabase/002_activity.sql).
     모아 두었다가 5초마다, 그리고 페이지를 떠날 때 한 번에 보내요. 로그인 전에는 남기지 않아요. */
  const evq = [];
  let token = null, tracking = lessonId !== 'x';
  const track = (type, target = null, data = null) => {
    if (!tracking) return;
    evq.push({ lesson: lessonId, type, target: target == null ? null : String(target).slice(0, 200), data });
  };
  me.then(async u => {
    if (!u) { tracking = false; evq.length = 0; return; }
    const c = await db;
    token = (await c.auth.getSession()).data.session?.access_token || null;
    c.auth.onAuthStateChange((_, s) => { token = s?.access_token || null; });
  });
  const flush = () => {
    if (!token || !evq.length) return;
    const batch = evq.splice(0);
    fetch(`${CFG.url}/rest/v1/events`, {
      method: 'POST', keepalive: true,
      headers: { apikey: CFG.key, Authorization: `Bearer ${token}`, 'Content-Type': 'application/json', Prefer: 'return=minimal' },
      body: JSON.stringify(batch)
    }).then(r => { if (!r.ok && r.status >= 500) evq.unshift(...batch); }).catch(() => {});
  };
  setInterval(flush, 5000);
  /* 머문 시간: 화면이 보이는 동안만 세요 */
  let shownAt = Date.now(), maxSlide = 0;
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
      track('leave', null, { sec: Math.round((Date.now() - shownAt) / 1000), max: maxSlide });
      flush();
    } else shownAt = Date.now();
  });
  addEventListener('pagehide', flush);
  const label = el => el?.closest?.('.slide')?.getAttribute('aria-label') || null;
  /* '펼쳐 보기'를 연 것 */
  document.addEventListener('toggle', e => { if (e.target.open) track('detail', label(e.target), { summary: $('summary', e.target)?.textContent }); }, true);
  if (lessonId !== 'x') track('open', document.title);


  /* ---------- 차시 목록 (course.js) ----------
     차시 페이지는 course.js를 직접 불러오지 않아서 필요할 때 불러와요. */
  const course = window.LESSONS ? Promise.resolve(window.LESSONS) : new Promise(res => {
    const sc = document.createElement('script');
    sc.src = `${root}assets/course.js`;
    sc.onload = () => res(window.LESSONS || []);
    sc.onerror = () => res([]);
    document.head.appendChild(sc);
  });
  const lessonUrl = f => `${root}${f}`;

  /* ---------- 위쪽 고정 메뉴 ----------
     왼쪽: 차시 목록 · 가운데: 지금 보는 차시 · 오른쪽: 로그인 또는 이름 메뉴(내 진도 · 내 정보 · 로그아웃)
     메뉴로 내 정보에 가도 back= 주소로 공부하던 곳에 돌아올 수 있어요. */
  const here = lessonId !== 'x' ? document.title.replace(/^(\d+)차시\s*/, (m, n) => `${pad(n)}차시 · `) : '';
  document.body.insertAdjacentHTML('afterbegin',
    `<header class="site" id="site"><a class="brand" href="${root}index.html" title="차시 목록">☰ <span>차시 목록</span></a>
      <span class="here">${esc(here)}</span><div class="who" id="who"></div></header>`);
  const backQ = lessonId !== 'x' ? `back=${encodeURIComponent(location.href.split('#')[0])}` : (new URLSearchParams(location.search).get('back') ? `back=${encodeURIComponent(new URLSearchParams(location.search).get('back'))}` : '');
  const acctUrl = view => `${root}login.html?${[view ? `view=${view}` : '', backQ].filter(Boolean).join('&')}`;
  db.then(c => { if (c && !$('#who').innerHTML) $('#who').innerHTML = `<a class="login" href="${esc(loginUrl())}">로그인</a>`; });
  me.then(u => {
    if (!u) return;
    const w = $('#who');
    w.innerHTML = `<button class="me" aria-haspopup="true" aria-expanded="false"><span class="av">${esc((u.name || '나').slice(0, 1))}</span><span>${esc(u.name || '내 계정')}</span> ▾</button>
      <div class="menu" hidden role="menu"><small>${u.role === 'teacher' ? '교사 계정' : '학생 계정'}</small>
       <a role="menuitem" href="${esc(acctUrl(''))}">내 진도</a>
       <a role="menuitem" href="${esc(acctUrl('info'))}">내 정보</a>
       ${u.role === 'teacher' ? `<a role="menuitem" href="${root}teacher.html">교사 화면</a>` : ''}
       <button role="menuitem" data-out>로그아웃</button></div>`;
    const b = $('.me', w), m = $('.menu', w);
    const show = on => { m.hidden = !on; b.setAttribute('aria-expanded', on); };
    b.onclick = e => { e.stopPropagation(); show(m.hidden); };
    document.addEventListener('click', e => { if (!w.contains(e.target)) show(false); });
    document.addEventListener('keydown', e => { if (e.key === 'Escape') show(false); });
    $('[data-out]', m).onclick = async () => { const c = await db; await c.auth.signOut(); location.href = `${root}index.html`; };
  });

  /* ---------- 슬라이드 덱 ---------- */
  const deck = $('#deck');
  const slides = $$('.slide');
  const N = slides.length;
  let cur = 0;
  if (deck) {
    document.body.insertAdjacentHTML('beforeend',
      `<div class="bar" id="bar"></div>
       <nav class="nav" aria-label="슬라이드 이동">
        <button id="prev" aria-label="이전 슬라이드">←</button>
        <span class="cnt" id="cnt">01 / ${pad(N)}</span>
        <button id="next" aria-label="다음 슬라이드">→</button>
       </nav>`);
    const key = `py${lessonId}-slide`;
    const go = i => { i = Math.max(0, Math.min(N - 1, i)); slides[i].scrollIntoView({ behavior: 'smooth', inline: 'start', block: 'nearest' }); };
    const jump = i => { deck.style.scrollBehavior = 'auto'; deck.scrollLeft = i * deck.clientWidth; deck.style.scrollBehavior = ''; };
    let seen = -1, seenT;
    const upd = () => {
      cur = Math.round(deck.scrollLeft / deck.clientWidth);
      $('#cnt').textContent = `${pad(cur + 1)} / ${pad(N)}`;
      $('#bar').style.width = ((cur + 1) / N * 100) + '%';
      try {
        localStorage.setItem(key, cur);
        localStorage.setItem('py-last', JSON.stringify({ id: lessonId, title: here, slide: cur + 1, n: N, href: location.href.split('#')[0] }));
      } catch (e) {}
      if (cur !== seen) {
        seen = cur; clearTimeout(seenT);
        const i = cur;
        seenT = setTimeout(() => { if (i === cur) { maxSlide = Math.max(maxSlide, i + 1); track('slide', slides[i].getAttribute('aria-label') || `${i + 1}장`, { i: i + 1, n: N }); } }, 1000);
      }
    };
    deck.addEventListener('scroll', () => requestAnimationFrame(upd));
    $('#prev').onclick = () => go(cur - 1);
    $('#next').onclick = () => go(cur + 1);
    document.addEventListener('keydown', e => {
      if (/INPUT|TEXTAREA|SELECT/.test(document.activeElement.tagName)) return;
      if (e.key === 'ArrowRight' || e.key === 'PageDown') { e.preventDefault(); go(cur + 1); }
      if (e.key === 'ArrowLeft' || e.key === 'PageUp') { e.preventDefault(); go(cur - 1); }
    });
    addEventListener('resize', () => jump(cur));
    try { const s = +localStorage.getItem(key); if (s > 0) jump(s); } catch (e) {}
    upd();
  }

  /* ---------- 채점 칸 ---------- */
  const norm = (v, exact) => exact ? v.replace(/^\s+|\s+$/g, '') : v.trim().toLowerCase().replace(/^['"](.*)['"]$/, '$1').replace(/\s+/g, ' ');
  $$('.chk').forEach(b => {
    const sec = b.closest('.slide');
    b.onclick = () => {
      let ok = 0, all = 0;
      $$('.fill', sec).forEach(f => {
        if (!f.dataset.a) return;
        all++;
        const ex = f.dataset.exact;
        const good = f.dataset.a.split('|').some(a => norm(f.value, ex) === norm(a, ex));
        f.classList.toggle('ok', good); f.classList.toggle('no', !good);
        if (good) ok++;
      });
      const m = $('.msg', b.parentElement) || $('.msg', sec);
      m.textContent = ok === all ? `모두 맞았어요! (${ok}/${all})` : `${ok}/${all} 맞음 · 주황 칸을 다시 생각해 보세요`;
      m.className = 'msg ' + (ok === all ? 'ok' : 'no');
      const vals = $$('.fill', sec).filter(f => f.dataset.a).map(f => f.value);
      saved(m, record(sec, ok, all, vals));
      track('fill', label(b), { score: ok, total: all, answers: vals });
    };
  });
  $$('.rst').forEach(b => {
    const sec = b.closest('.slide');
    b.onclick = () => {
      $$('.fill', sec).forEach(f => { if (!f.dataset.a) return; f.value = ''; f.classList.remove('ok', 'no'); });
      const m = $('.msg', b.parentElement) || $('.msg', sec); m.textContent = '';
    };
  });

  /* ---------- 단계별 보기 ---------- */
  $$('.stepper').forEach(box => {
    const st = $$('.step', box); let k = 0;
    box.insertAdjacentHTML('beforeend', `<div class="row"><button class="btn ghost" data-act="reset">⟲ 처음부터</button><button class="btn" data-act="next">다음</button><span class="badge" data-act="cnt"></span></div>`);
    const nb = $('[data-act=next]', box);
    const draw = () => {
      st.forEach((s, i) => { s.classList.toggle('on', i < k); s.classList.toggle('cur', i === k - 1); });
      $('[data-act=cnt]', box).textContent = `Step ${k} / ${st.length}`;
      const end = k >= st.length;
      nb.textContent = end ? '완료 ✓' : '다음'; nb.disabled = end; nb.classList.toggle('step-done', end);
    };
    $('[data-act=next]', box).onclick = () => { if (k < st.length) k++; draw(); track('step', label(box), { k, n: st.length }); };
    $('[data-act=reset]', box).onclick = () => { k = 0; draw(); };
    draw();
  });

  /* ---------- O/X 칩 ---------- */
  const chips = (box, items) => {
    const root = el(box);
    root.innerHTML = `<div class="chips">${items.map(([n, o]) => `<button class="chip" data-ok="${o}" data-s="">${esc(n)}</button>`).join('')}</div>
      <div class="row"><button class="btn" data-act="chk">채점하기</button><button class="btn ghost" data-act="rst">지우기</button><span class="msg" aria-live="polite"></span></div>`;
    const cs = $$('.chip', root), m = $('.msg', root);
    cs.forEach(c => c.onclick = () => { c.dataset.s = c.dataset.s === '' ? 'O' : c.dataset.s === 'O' ? 'X' : ''; c.classList.remove('ok', 'no'); });
    $('[data-act=chk]', root).onclick = () => {
      let ok = 0;
      cs.forEach(c => { const g = c.dataset.s !== '' && (c.dataset.s === 'O') === (c.dataset.ok === '1'); c.classList.toggle('ok', g); c.classList.toggle('no', !g); if (g) ok++; });
      m.textContent = ok === cs.length ? '모두 맞았어요!' : `${ok}/${cs.length} 맞음`;
      m.className = 'msg ' + (ok === cs.length ? 'ok' : 'no');
      const picks = cs.map(c => `${c.textContent}:${c.dataset.s}`);
      saved(m, record(root.closest('.slide'), ok, cs.length, picks));
      track('chip', label(root), { score: ok, total: cs.length, answers: picks });
    };
    $('[data-act=rst]', root).onclick = () => { cs.forEach(c => { c.dataset.s = ''; c.classList.remove('ok', 'no'); }); m.textContent = ''; };
  };

  /* ---------- 실행 따라가기 ----------
     cfg.code  : 코드 줄 배열
     cfg.input : 표준 입력 글자 (없으면 칸을 숨김)  ·  출력은 '실행 결과' 칸에 쌓여요
     cfg.steps : [[실행할 줄 번호(0부터), 변수 글자 또는 null(그대로), 출력에 덧붙일 글자 또는 null], ...]
                 생략하면 한 줄씩 차례로 실행하고 변수·출력 칸은 비워 둬요. */
  const runner = (box, cfg) => {
    const root = el(box);
    const steps = cfg.steps || cfg.code.map((_, i) => [i, null, null]);
    root.innerHTML = `<div class="run">
        <div class="lines">${cfg.code.map((l, i) => `<div data-n="${i + 1}">${esc(l)}</div>`).join('')}</div>
        <div class="panel">
         ${cfg.input != null ? `<div class="box"><h3>표준 입력</h3><div class="out">${esc(cfg.input)}</div></div>` : ''}
         <div class="box"><h3>변수</h3><div class="out" data-r="vars"></div></div>
         <div class="box"><h3>실행 결과</h3><div class="out" data-r="out"></div></div>
        </div></div>
      <div class="row"><button class="btn ghost" data-r="reset">⟲ 처음부터</button><button class="btn" data-r="next">다음 줄 실행</button><button class="btn ghost" data-r="auto">▶ 자동 재생</button><span class="badge" data-r="cnt"></span></div>`;
    const ls = $$('.lines div', root), q = s => $(`[data-r=${s}]`, root);
    let k = 0, timer = null;
    const draw = () => {
      let v = '(아직 없음)', o = [];
      steps.slice(0, k).forEach(([, vv, oo]) => { if (vv != null) v = vv; if (oo != null) o.push(oo); });
      ls.forEach(d => d.classList.remove('cur'));
      if (k > 0) ls[steps[k - 1][0]].classList.add('cur');
      q('vars').textContent = v; q('out').textContent = o.join('\n');
      q('cnt').textContent = `Step ${k} / ${steps.length}`;
    };
    const stop = () => { clearInterval(timer); timer = null; q('auto').textContent = '▶ 자동 재생'; };
    const next = () => { if (k < steps.length) { k++; draw(); } else stop(); };
    q('next').onclick = () => { stop(); next(); track('run', label(root), { k, n: steps.length }); };
    q('reset').onclick = () => { stop(); k = 0; draw(); };
    q('auto').onclick = () => { if (timer) { stop(); return; } if (k >= steps.length) k = 0; q('auto').textContent = '❚❚ 멈춤'; timer = setInterval(next, cfg.speed || 1100); track('run', label(root), { auto: true, n: steps.length }); };
    draw();
  };

  /* ---------- 비트 토글 ---------- */
  const bits = (box, opt = {}) => {
    const root = el(box);
    const n = opt.n || 8, signed = !!opt.signed;
    let v = opt.value || 0;
    const max = 2 ** n;
    root.innerHTML = `<div class="bits">${Array.from({ length: n }, (_, i) => {
        const p = n - 1 - i, w = signed && p === n - 1 ? -(2 ** p) : 2 ** p;
        return `<div class="bit${signed && p === n - 1 ? ' sign' : ''}"><small>${w}</small><button aria-pressed="false" aria-label="${w} 자리 비트" data-p="${p}">0</button><small>2<sup>${p}</sup></small></div>`;
      }).join('')}</div>
      <div class="readout">
       <div><small>2진수</small><b data-o="b"></b></div>
       <div><small>${signed ? '부호 없이 읽으면' : '10진수'}</small><b data-o="u"></b></div>
       ${signed ? '<div><small>2의 보수로 읽으면</small><b data-o="s"></b></div>' : '<div><small>8진수</small><b data-o="o"></b></div>'}
       <div><small>16진수</small><b data-o="h"></b></div>
      </div>
      <div class="row"><label for="${root.id}-in">10진수로 넣기</label><input id="${root.id}-in" class="fill" type="number" min="${signed ? -(max / 2) : 0}" max="${signed ? max / 2 - 1 : max - 1}" inputmode="numeric">
       <button class="btn ghost" data-o="clr">모두 0</button></div>`;
    const bs = $$('.bit button', root), o = s => $(`[data-o=${s}]`, root), inp = $('input', root);
    const draw = () => {
      bs.forEach(b => { const on = (v >> +b.dataset.p) & 1; b.textContent = on; b.setAttribute('aria-pressed', !!on); });
      const bin = v.toString(2).padStart(n, '0');
      o('b').textContent = bin.replace(/(.{4})(?=.)/g, '$1 ');
      o('u').textContent = v;
      if (signed) o('s').textContent = v >= max / 2 ? v - max : v; else o('o').textContent = v.toString(8);
      o('h').textContent = v.toString(16).toUpperCase().padStart(Math.ceil(n / 4), '0');
    };
    let bt; const tb = () => { clearTimeout(bt); bt = setTimeout(() => track('bits', label(root), { value: v, bin: v.toString(2).padStart(n, '0') }), 1500); };
    bs.forEach(b => b.onclick = () => { v ^= 1 << +b.dataset.p; draw(); tb(); });
    inp.oninput = () => { let x = parseInt(inp.value, 10); if (isNaN(x)) return; if (x < 0) x += max; if (x >= 0 && x < max) { v = x; draw(); tb(); } };
    o('clr').onclick = () => { v = 0; inp.value = ''; draw(); };
    draw();
  };

  /* ---------- 백준 문제 목록 ---------- */
  const problems = (box, P) => {
    el(box).addEventListener('click', e => { const a = e.target.closest('.prob'); if (a) { track('problem', $('.no', a).textContent, { title: $('.t', a).textContent }); flush(); } });
    el(box).innerHTML = P.map(([lv, c, ps]) => `<div class="lv box"><h3><i style="background:${c}"></i>${esc(lv)}</h3>${ps.map(([n, t, h]) =>
      `<a class="prob" href="https://www.acmicpc.net/problem/${n}" target="_blank" rel="noopener"><span class="no">${n}</span><span class="t">${esc(t)}</span><span class="h">${esc(h)}</span></a>`).join('')}</div>`).join('');
  };

  /* ---------- 확인 문제 ----------
     문제와 정답은 DB(quiz_items)에 있어요. 페이지 코드에는 정답이 없고, 제출하면 서버가 채점해요.
     교사로 로그인하면 정답과 해설을 볼 수 있어요. */
  const quiz = async box => {
    const root = el(box);
    const note = t => `<div class="box lock">${t}</div>`;
    const c = await db;
    if (!c) { root.innerHTML = note('확인 문제는 DB에 저장되어 있어요. <code>assets/config.js</code>에 Supabase 주소를 넣으면 여기에 나타나요.'); return; }
    const [{ data: Q, error }, u] = await Promise.all([c.rpc('get_quiz', { p_lesson: lessonId }), me]);
    if (error) { root.innerHTML = note('확인 문제를 불러오지 못했어요. 잠시 뒤 다시 열어 보세요.'); return; }
    if (!Q.length) { root.innerHTML = note('이 차시의 확인 문제가 아직 없어요.'); return; }
    root.innerHTML = `<div class="box lock"><span data-q="state">${u ? `${esc(u.name)} 님, 모두 풀고 제출하세요.` : '로그인해야 제출할 수 있어요.'}</span>
        ${u ? '<button class="btn" data-q="submit">제출하기</button>' : `<a class="btn" href="${esc(loginUrl())}">로그인</a>`}
        ${u?.role === 'teacher' ? '<button class="btn ghost" data-q="reveal">정답 보기 (교사)</button>' : ''}</div>
      ${Q.map(({ q_no, question, options }) => `<div class="q" data-no="${q_no}"><p>${q_no}. ${esc(question)}</p>${options
        ? `<div class="opts">${options.map((t, j) => `<button class="opt mono" aria-pressed="false" data-v="${j + 1}">${options.length > 2 ? '①②③④⑤'[j] + ' ' : ''}${esc(t)}</button>`).join('')}</div>`
        : `<input class="fill w12" aria-label="${q_no}번 답">`}<div class="ans"></div></div>`).join('')}
      <div data-q="done"></div>`;
    /* 다음 차시 안내 */
    const L = await course;
    const at = L.findIndex(l => l[0] === lessonId);
    const nx = L.slice(at + 1).find(l => l[3]);
    const nextHtml = nx ? `<a class="btn" href="${esc(lessonUrl(nx[3]))}">다음 차시: ${esc(nx[0])} ${esc(nx[1])} →</a>` : '';
    const doneBox = $('[data-q=done]', root);
    if (!u) doneBox.innerHTML = nextHtml ? `<div class="nextlink">${nextHtml}</div>` : '';
    const showDone = (score, total) => {
      const all = score === total;
      doneBox.innerHTML = `<div class="done${all ? '' : ' part'}">
        <h3>${all ? `🎉 ${esc(here || '이 차시')} 완료!` : `${score} / ${total} 맞았어요`}</h3>
        <p style="margin:0">${all ? '확인 문제를 모두 맞혔어요. 다음 차시로 넘어가도 좋아요.' : '틀린 문제 아래의 정답과 해설을 읽고, 고쳐서 다시 제출해 보세요. 제출 기록은 모두 남고 가장 높은 점수가 성적이 돼요.'}</p>
        <div class="row">${nextHtml || '<strong>18차시 전체 과정을 마쳤어요. 수고 많았어요!</strong>'}<a class="btn ghost" href="${esc(acctUrl(''))}">내 진도 보기</a></div></div>`;
    };
    $$('.opt', root).forEach(b => b.onclick = () => {
      $$('.opt', b.parentElement).forEach(x => x.setAttribute('aria-pressed', 'false'));
      b.setAttribute('aria-pressed', 'true');
    });
    const st = $('[data-q=state]', root);
    const sub = $('[data-q=submit]', root);
    if (sub) sub.onclick = async () => {
      const ans = {};
      $$('.q', root).forEach(q => {
        const o = $('.opt[aria-pressed=true]', q), i = $('input', q);
        ans[q.dataset.no] = o ? o.dataset.v : (i ? i.value : '');
      });
      sub.disabled = true; st.textContent = '채점 중…';
      const { data, error } = await c.rpc('submit_quiz', { p_lesson: lessonId, p_answers: ans });
      sub.disabled = false;
      if (error) { st.textContent = '제출하지 못했어요. 다시 눌러 보세요.'; return; }
      $$('.q', root).forEach(q => {
        const no = q.dataset.no, ok = !!data.result[no], a = $('.ans', q), d = data.detail?.[no];
        q.classList.toggle('ok', ok); q.classList.toggle('no', !ok);
        a.className = 'ans'; a.innerHTML = '';
        if (!ok && d) {
          const shown = d.options ? d.answers.map(x => (d.options.length > 2 ? '①②③④⑤'[x - 1] + ' ' : '') + d.options[x - 1]).join(', ') : d.answers[0];
          a.innerHTML = `<b>정답:</b> ${esc(shown)}${d.explain ? `<br>${esc(d.explain)}` : ''}`;
          a.className = 'ans why';
        }
      });
      showDone(data.score, data.total);
      track('quiz', '확인 문제', { score: data.score, total: data.total, answers: ans });
      st.textContent = `${data.score} / ${data.total} 맞음 · 기록됨${data.score < data.total ? ' · 틀린 문제의 해설을 보고 다시 제출할 수 있어요' : ''}`;
    };
    const rv = $('[data-q=reveal]', root);
    if (rv) rv.onclick = async () => {
      const { data } = await c.from('quiz_items').select('q_no,answers,explain,options').eq('lesson', lessonId);
      (data || []).forEach(r => {
        const a = $(`.q[data-no="${r.q_no}"] .ans`, root); if (!a) return;
        const shown = r.options ? r.answers.map(x => r.options.length > 2 ? '①②③④⑤'[x - 1] : r.options[x - 1]).join(', ') : r.answers.join(' / ');
        a.textContent = `정답: ${shown}${r.explain ? ' · ' + r.explain : ''}`;
        a.classList.toggle('show');
      });
    };
  };

  /* 새 버전이 올라와 페이지가 다시 열려도 학생이 적은 답을 되살려요 */
  const keepFills = () => {
    const h = window.claude?.hot; if (!h) return;
    const fs = () => $$('input.fill');
    addEventListener('input', e => { if (e.target.matches?.('input.fill')) h.snapshot?.(() => ({ f: fs().map(f => f.value) })); }, true);
    const restore = d => { (d?.f || []).forEach((v, i) => { const f = fs()[i]; if (f && v) f.value = v; }); };
    h.ready ? h.ready(restore) : restore(h.data);
  };
  setTimeout(keepFills, 0);

  return { $, $$, esc, db, me, root, loginUrl, acctUrl, course, track, chips, runner, bits, problems, quiz };
})();
