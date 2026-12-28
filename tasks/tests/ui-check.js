// Screen checks for the dashboard. Start tests/ui-server.ps1, open its URL, then run this file
// with the Playwright tool. Black windows are intercepted, so nothing opens on the desktop.
async (page) => {
  const url = page.url();
  const out = [];
  const ok = (cond, name) => out.push((cond ? 'ok   ' : 'FAIL ') + name);
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  let posts = [];
  page.on('request', (q) => {
    const path = new URL(q.url()).pathname;
    if (q.method() === 'POST' && path !== '/api/ping' && path !== '/api/bye') { posts.push(path + ' ' + (q.postData() || '')); }
  });
  const posted = (path) => posts.filter((p) => p.startsWith(path + ' '));
  const json = (body, status = 200) => (route) => route.fulfill({ status, contentType: 'application/json', body: JSON.stringify(body) }).catch(() => {});
  const fresh = async (routes = {}) => {
    await page.unrouteAll({ behavior: 'ignoreErrors' });
    await page.route('**/api/menu', json({ ok: true }));
    await page.route('**/api/open', json({ ok: true }));
    await page.route('**/api/workdir', json({ ok: true }));   // never open a real folder picker
    for (const [pattern, handler] of Object.entries(routes)) { await page.route(pattern, handler); }
    await page.goto(url);
    await page.waitForSelector('#next:not([disabled])', { timeout: 15000 });
    posts = [];
  };
  const info = (patch) => async (route) => {
    try {
      const res = await route.fetch();
      await route.fulfill({ response: res, json: Object.assign(await res.json(), patch) });
    } catch (e) { /* the page moved on before this answer */ }
  };
  const click = (sel) => page.click(sel, { timeout: 3000 });
  const slow = (ms, body, status = 200) => async (route) => { await new Promise((r) => setTimeout(r, ms)); await json(body, status)(route); };
  const local = async (sel) => {
    if (!(await page.locator('#local-box').evaluate((d) => d.open))) { await click('#local-box summary'); }
    await click(sel);
  };
  const shows = async (sel, text, ms = 15000) => {
    try { await page.waitForFunction(([s, t]) => { const e = document.querySelector(s); return e && e.getClientRects().length > 0 && e.textContent.includes(t); }, [sel, text], { timeout: ms }); return true; }
    catch (e) { return false; }
  };
  const step = async (name, fn) => { try { await fn(); } catch (e) { ok(false, name + ': ' + e.message.split('\n')[0]); } };
  const ref = 'abcdefghijklmnopqrst';
  await page.setViewportSize({ width: 1100, height: 860 });

  await step('link list', async () => {
    await fresh();
    await click('#s-home [data-act="link"]');
    ok(await shows('#link-list', 'first', 5000), 'link: my projects are listed');
    await click('#link-list [data-act="pick"]');
    ok(posted('/api/run').some((p) => p.includes(ref)), 'link: one click connects');
    ok(await shows('#run-title', '연결했어요'), 'link: finished');
  });
  await step('link fallback', async () => {
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 0, text: 'x', running: false, rc: 1, act: 'link' }) });
    await click('#s-home [data-act="link"]');
    await click('#link-list [data-act="pick"]');
    await click('#run-menu7');
    ok(posted('/api/menu').some((p) => p.includes(ref)), 'link failed: the black window gets the chosen project');
  });
  await step('link empty', async () => {
    await fresh({ '**/api/projects': json({ projects: [] }) });
    await click('#s-home [data-act="link"]');
    ok(await shows('#link-site', 'Supabase', 5000), 'link: no projects -> site button');
  });
  await step('link logged out', async () => {
    await fresh({ '**/api/projects': json({ err: 'list' }, 502), '**/api/info': info({ loggedIn: false }) });
    await click('#s-home [data-act="link"]');
    ok(await shows('#link-login', '로그인', 5000), 'link: not logged in -> login button');
  });
  const connected = { loggedIn: true, linkedRef: ref, linkedName: 'shop' };
  await step('next step: log in', async () => {
    await fresh({ '**/api/info': info({ loggedIn: false, linkedRef: '' }) });
    ok(await shows('#next', '로그인 하기 (검은 창)', 3000), 'home: next step is login');
    await click('#next');
    ok(posted('/api/menu').some((p) => p.includes('"n":1')), 'home: login opens the black window');
  });
  await step('next step: connect', async () => {
    await fresh({ '**/api/info': info({ loggedIn: true, linkedRef: '' }) });
    ok(await shows('#next', '내 프로젝트 연결하기', 3000), 'home: next step is connect, not init');
    await click('#next');
    ok(await shows('#link-list', 'first', 5000), 'home: connect opens my project list');
  });
  await step('ready', async () => {
    await fresh({ '**/api/info': info(connected) });
    ok(await shows('#chips', '연결된 프로젝트: shop', 3000), 'home: says where it is connected');
    ok(await shows('#btn-login', '다시 로그인', 1000) && await shows('#btn-link', '다른 프로젝트 연결', 1000) && await shows('#home-sub', '골라', 1000), 'home: buttons say what they would do now');
    await click('#next');
    ok(await page.locator('#s-all').isVisible() && await page.locator('#all-list .item').count() === 41, 'home: ready -> what I can do');
  });
  await step('local box', async () => {
    await fresh({ '**/api/info': info({ project: false }) });
    ok(!(await page.locator('#local-box [data-act="start"]').isVisible()), 'local (Docker) actions are folded away without a local project');
    await fresh({ '**/api/info': info({ project: true }) });
    ok(await page.locator('#local-box [data-act="start"]').isVisible(), 'local actions are open for someone who already uses them');
  });
  await step('before install', async () => {
    await fresh({ '**/api/info': info({ installed: false }) });
    ok(!(await page.locator('#row-online').isVisible()) && !(await page.locator('#local-box').isVisible()) && !(await page.locator('#row-manage').isVisible()), 'before install: only what can be used is shown');
    ok(await shows('#next', '설치하기', 3000) && await page.locator('#s-home [data-screen="help"]').isVisible(), 'before install: install and help remain');
    ok(await page.locator('#row-more').evaluate((e) => getComputedStyle(e).borderTopWidth === '0px'), 'before install: no stray line above the only row');
  });
  const open13 = async (preview) => {
    await fresh({ '**/api/info': info(connected), '**/api/push-preview': preview });
    await click('#s-home [data-screen="all"]');
    await click('.item[data-n="13"]');
  };
  await step('push preview', async () => {
    await open13(json({ upToDate: false, files: ['20260101000000_add_orders.sql'] }));
    ok(await shows('#dlg-body', '20260101000000_add_orders.sql', 5000) && await shows('#dlg-body', '대상: shop', 1000), '13: shows the target and what will be uploaded');
    ok(await shows('#dlg-yes', '"shop"에 진행', 1000) && await page.locator('#dlg-yes').isEnabled(), '13: the button names the target');
    await click('#dlg-yes');
    ok(posted('/api/menu').some((p) => p.includes('"n":13') && p.includes('"confirm":true')), '13: then opens the black window');
  });
  await step('push preview waits', async () => {
    await fresh({ '**/api/info': info(connected), '**/api/push-preview': slow(800, { upToDate: true, files: [] }) });
    await click('#s-home [data-screen="all"]');
    await page.route('**/api/info', async (route) => { await new Promise((r) => setTimeout(r, 1500)); await info(connected)(route); });
    await click('.item[data-n="13"]');
    ok(await page.locator('#dlg-yes').isDisabled(), '13: cannot run before the preview is in');
    await page.waitForTimeout(3000);
  });
  await step('push preview: nothing new', async () => {
    await open13(json({ upToDate: true, files: [] }));
    ok(await shows('#dlg-body', '올릴 새 변경이 없어요', 5000) && !(await page.locator('#dlg-yes').isVisible()), '13: nothing to push -> no run button');
    await click('#dlg [data-act="dlg-no"]');
    await click('#s-all [data-screen="home"]');
    await local('#s-home [data-act="stopclean"]');
    ok(await page.locator('#dlg-yes').isVisible() && await page.locator('#dlg-yes').isEnabled(), 'the next dialog has its button back');
  });
  await step('push preview fails', async () => {
    await open13(json({ err: 'preview', detail: 'fake: could not connect' }, 502));
    ok(await shows('#dlg-body', '미리 보기를 가져오지 못했어요', 5000) && await shows('#dlg-body', 'could not connect', 1000) && await shows('#dlg-yes', '그래도 진행', 1000), '13: a failed preview is said, not hidden');
  });
  const failWith = async (text) => {
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 9, text, running: false, rc: 1, act: 'status' }) });
    await local('#s-home [data-act="status"]');
  };
  await step('error help: Docker', async () => {
    await failWith('failed to connect to the docker API at npipe:////./pipe/dockerDesktopLinuxEngine');
    ok(await shows('#run-result', 'Docker Desktop이 꺼져', 5000) && await page.locator('#run-result [data-act="open"]').isVisible(), 'Docker error: said in Korean with a button');
    ok(!(await page.locator('#log').isVisible()), 'Docker error: the English text is folded');
    await click('#log-box summary');
    ok(await page.locator('#log').isVisible(), 'the English text can still be opened');
    await click('#log-box [data-act="copylog"]');
    ok(await shows('#toast', '복사', 3000), 'the copy button answers');
  });
  await step('error help: login', async () => {
    await failWith('Access token not provided. Supply an access token by running supabase login');
    ok(await shows('#run-result', '로그인이 안 됐거나', 5000), 'login error: said in Korean');
    await click('#run-result [data-act="menu"]');
    ok(posted('/api/menu').some((p) => p.includes('"n":1')), 'login error: one click to log in again');
  });
  await step('error help: unknown', async () => {
    await failWith('something nobody has seen before');
    ok(await shows('#run-result', '영어 원문', 5000) && await page.locator('#log').isVisible(), 'unknown error: the original text stays open');
  });
  const picking = (more) => Object.assign({ '**/api/info': info(connected), '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 0, text: '', running: true }) }, more);
  const feature = async (n) => { await click('#s-home [data-screen="all"]'); await click('#all-list .item[data-n="' + n + '"]'); };
  await step('all: frequent ones and help lines', async () => {
    await fresh({ '**/api/info': info(connected) });
    await click('#s-home [data-screen="all"]');
    ok(await page.locator('#fav-list .item').count() === 6 && await page.locator('#all-list .item small').count() === 41, 'all: frequent ones first, every feature explained');
  });
  await step('delete a function by picking', async () => {
    await fresh(picking({ '**/api/names**': json({ names: ['hello', 'send-mail'], ref, target: 'shop' }) }));
    await feature(26);
    ok(await shows('#pick-list', 'send-mail', 5000) && await shows('#pick-sub', 'shop', 1000), 'delete: pick from a list, target shown');
    await click('#pick-list [data-name="hello"]');
    ok(await shows('#dlg-yes', '"shop"에서 삭제', 2000) && posted('/api/run').length === 0, 'delete: asks first');
    await click('#dlg-yes');
    ok(posted('/api/run').some((p) => p.includes('"delfunc"') && p.includes('"hello"') && p.includes(ref) && p.includes('"confirm":true')), 'delete: sends the picked name and the shown project');
  });
  await step('delete a secret: list fails', async () => {
    await fresh(picking({ '**/api/names**': json({ err: 'list' }, 502) }));
    await feature(32);
    ok(await shows('#pick-sub', '불러오지 못했어요', 5000), 'unset: a failed list is said');
    await click('#pick-window');
    ok(posted('/api/menu').some((p) => p.includes('"n":32') && p.includes('"confirm":false')), 'unset: the black window asks after the name');
  });
  await step('deploy all', async () => {
    await fresh(picking({ '**/api/names**': json({ names: ['a', 'b'], ref, target: 'shop' }) }));
    await feature(24);
    await click('#pick-list [data-name=""]');
    await click('#dlg-yes');
    ok(posted('/api/run').some((p) => p.includes('"deploy"') && p.includes('"name":""')), 'deploy: all at once');
  });
  await step('deploy: no functions here', async () => {
    await fresh(picking({ '**/api/names**': json({ names: [], ref, target: 'shop' }) }));
    await feature(24);
    ok(await shows('#pick-sub', '함수가 없어요', 5000) && await page.locator('#pick-list .item').count() === 0, 'deploy: an empty folder is explained');
  });
  await step('export structure', async () => {
    await fresh(picking({ '**/api/docker': json({ docker: true }), '**/api/log**': json({ off: 0, text: '', running: false, rc: 0, act: 'dump', file: 'C:\\x\\supabase-exports\\schema-1.sql' }) }));
    await feature(16);
    await click('#pick-list [data-name="schema"]');
    ok(await shows('#run-result', 'schema-1.sql', 5000), 'export: says where it was saved');
    ok(posted('/api/run').some((p) => p.includes('"dump"') && p.includes('"data":false')), 'export: structure in one click');
    await click('#run-result [data-kind="exports"]');
    ok(posted('/api/open').some((p) => p.includes('"exports"')), 'export: one click opens the folder');
  });
  await step('export data', async () => {
    await fresh(picking({ '**/api/docker': json({ docker: true }) }));
    await feature(16);
    await click('#pick-list [data-name="data"]');
    ok(await shows('#dlg-body', '개인정보', 2000) && posted('/api/run').length === 0, 'export data: warns about personal data first');
    await click('#dlg-yes');
    await page.waitForTimeout(500);
    ok(posted('/api/run').some((p) => p.includes('"data":true')), 'export data: then saves');
  });
  await step('types', async () => {
    await fresh(picking({}));
    await feature(33);
    ok(await shows('#run-title', '타입 파일', 3000) && posted('/api/run').some((p) => p.includes('"types"') && p.includes(ref)), 'types: one click');
  });
  await step('not linked', async () => {
    await fresh({ '**/api/info': info({ loggedIn: true, linkedRef: '' }) });
    await feature(26);
    ok(await shows('#link-list', 'first', 5000) && await shows('#toast', '먼저', 2000), 'not linked: goes to connect first');
  });
  await step('follow along', async () => {
    await fresh();
    await click('#s-home [data-screen="howto"]');
    ok(await page.locator('#s-howto .step').count() === 4 && await page.locator('#s-howto .mock').count() >= 4 && await page.locator('#s-howto .mock').first().isVisible(), 'follow along: four steps with pictures');
  });
  await step('start turns Docker on', async () => {
    await fresh();
    await local('#s-home [data-act="start"]');
    ok(await shows('#run-title', '로컬을 켰어요', 25000), 'start: finished without asking about Docker');
    ok(posted('/api/docker-start').length === 1 && posted('/api/run').some((p) => p.includes('"start"')), 'start: Docker started, then local');
  });
  await step('cancel waiting', async () => {
    await fresh({ '**/api/docker': json({ docker: false }), '**/api/docker-start': json({ ok: true }) });
    await local('#s-home [data-act="start"]');
    ok(await shows('#run-title', 'Docker를 켜고', 5000), 'start: waiting screen');
    await click('#run-stop');
    ok(await shows('#headline', '', 5000) && posted('/api/run').length === 0, 'start: cancel goes home and runs nothing');
  });
  await step('no Docker installed', async () => {
    await fresh({ '**/api/docker': json({ docker: false }), '**/api/docker-start': json({ err: 'nodocker' }, 404) });
    await local('#s-home [data-act="start"]');
    ok(await shows('#dlg-yes', '받기 페이지', 5000), 'no Docker: offers the download page');
  });
  await step('install one click', async () => {
    await fresh();
    await click('#s-home [data-screen="install"]');
    ok(await page.locator('#s-install input').count() === 0 && await page.locator('#inst-go').isEnabled(), 'install: no checkbox, button ready');
    await click('#inst-go');
    ok(posted('/api/run').some((p) => p.includes('"install"') && p.includes('"adminOk":false')), 'install: one click runs');
    ok(await shows('#run-title', '설치를 마쳤어요', 30000), 'install: finished');
  });
  await step('install as admin', async () => {
    await fresh({ '**/api/info': info({ admin: true }), '**/api/run': json({ err: 'busy' }, 409) });
    await click('#s-home [data-screen="install"]');
    ok(await shows('#inst-go', '그래도 설치', 3000), 'admin: button says anyway');
    await click('#inst-go');
    ok(posted('/api/run').some((p) => p.includes('"adminOk":true')), 'admin: sends consent');
  });
  await step('busy', async () => {
    await fresh({ '**/api/run': json({ err: 'busy' }, 409), '**/api/stop': json({ ok: true }) });
    await local('#s-home [data-act="status"]');
    ok(await shows('#dlg-yes', '작업 중지', 3000), 'busy: offers to stop the other job');
    await click('#dlg-yes');
    ok(posted('/api/stop').length === 1, 'busy: stop is sent');
  });
  await step('uninstall one click', async () => {
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 0, text: '[KIT:DATA_FAILED]', running: false, rc: 3, act: 'uninstall' }) });
    await click('#s-home [data-screen="uninstall"]');
    ok(await page.locator('#un-go').isEnabled() && await page.locator('#un-ok').count() === 0, 'uninstall: no consent box');
    ok(!(await page.locator('#un-data').isChecked()), 'uninstall: data delete stays off');
    await click('#un-go');
    ok(posted('/api/run').some((p) => p.includes('"data":false')), 'uninstall: one click runs');
    ok(await shows('#run-result', '지우지 못해', 5000), 'uninstall: data failure explained');
  });
  await step('41 and 13', async () => {
    await fresh();
    await click('#s-home [data-screen="all"]');
    await click('.item[data-n="41"]');
    ok(posted('/api/menu').length === 1 && !(await page.locator('#dlg').isVisible()), '41: no window dialog');
    await click('.item[data-n="13"]');
    ok(await page.locator('#dlg').isVisible() && posted('/api/menu').length === 1, '13: still one confirm');
  });
  // Whatever changes elsewhere, a job must carry what was on the screen when it was chosen.
  const sent = (path) => JSON.parse(posted(path)[0].slice(path.length + 1));
  const quiet = { '**/api/run': json({ ok: true }), '**/api/docker': json({ docker: true }), '**/api/log**': json({ off: 0, text: '', running: false, rc: 0, act: 'status' }) };
  const change = async (patch) => {
    await page.unroute('**/api/info');
    await page.route('**/api/info', info(patch));
    await page.evaluate(() => window.dispatchEvent(new Event('focus')));
    await page.waitForTimeout(800);
  };
  await step('13 sends what was shown', async () => {
    await open13(json({ upToDate: false, files: ['20260101000000_add_orders.sql'] }));
    await shows('#dlg-body', '.sql', 5000);
    await click('#dlg-yes');
    ok(sent('/api/menu').ref === ref && !!sent('/api/menu').dir, '13: sends the shown project and folder');
  });
  await step('13 not linked', async () => {
    await fresh({ '**/api/info': info({ loggedIn: true, linkedRef: '', linkedName: '' }) });
    await click('#s-home [data-screen="all"]');
    await click('.item[data-n="13"]');
    await page.waitForTimeout(800);
    ok(await shows('#dlg-body', '연결된 프로젝트를 찾지 못했어요', 3000) && !(await page.locator('#dlg-yes').isVisible()), '13: no linked project -> cannot run');
  });
  await step('export keeps the shown project', async () => {
    const other = 'zyxwvutsrqponmlkjihg';
    await fresh(Object.assign({ '**/api/info': info(connected) }, quiet));
    await click('#s-home [data-screen="all"]');
    await click('#all-list .item[data-n="16"]');
    await page.waitForSelector('#pick-list [data-name="schema"]');
    await change({ loggedIn: true, linkedRef: other, linkedName: 'other' });
    await click('#pick-list [data-name="schema"]');
    await page.waitForTimeout(500);
    ok(sent('/api/run').ref === ref, 'export: saves the project named on the screen');
  });
  await step('delete keeps the shown folder', async () => {
    await fresh(Object.assign({ '**/api/info': info({ projectDir: 'C:\\work\\a' }) }, quiet));
    await local('#s-home [data-act="stopclean"]');
    await change({ projectDir: 'C:\\work\\b' });
    await click('#dlg-yes');
    await page.waitForTimeout(500);
    ok(sent('/api/run').dir === 'C:\\work\\a', 'stopclean: deletes only in the folder named in the dialog');
  });
  await step('uninstall sends the folder', async () => {
    await fresh(Object.assign({ '**/api/info': info({ projectDir: 'C:\\work\\a' }) }, quiet));
    await click('#s-home [data-screen="uninstall"]');
    await click('#un-go');
    await page.waitForTimeout(500);
    ok(sent('/api/run').dir === 'C:\\work\\a', 'uninstall: sends the folder on the screen');
  });
  await step('not installed', async () => {
    await fresh({ '**/api/info': info({ installed: false }) });
    await click('#s-home [data-screen="all"]');
    await click('.item[data-n="27"]');
    ok(await shows('#toast', '먼저', 3000) && posted('/api/menu').length === 0, 'not installed: no black window');
  });
  await step('narrow', async () => {
    await page.setViewportSize({ width: 400, height: 800 });
    await fresh();
    await click('#s-home [data-act="link"]');
    ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth), 'link screen: no sideways scroll at 400px');
    await page.setViewportSize({ width: 1100, height: 860 });
  });
  await step('uninstall skipped delete', async () => {
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 0, text: '[KIT:DATA_SKIPPED]', running: false, rc: 0, act: 'uninstall' }) });
    await click('#s-home [data-screen="uninstall"]');
    await click('#un-go');
    ok(await shows('#run-result', '지우지 못했어요', 5000), 'uninstall: skipped data delete is shown');
  });
  await step('uninstall config left', async () => {
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 0, text: '[KIT:CONFIG_LEFT]', running: false, rc: 0, act: 'uninstall' }) });
    await click('#s-home [data-screen="uninstall"]');
    await click('#un-go');
    ok(await shows('#run-result', '설정 폴더를 다 지우지 못했어요', 5000), 'uninstall: config folder that stays is shown');
  });
  await step('double click start', async () => {
    await fresh({ '**/api/docker': slow(700, { docker: true }), '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 0, text: '', running: true }) });
    await local('#s-home [data-act="start"]');
    await click('#s-home [data-act="start"]').catch(() => {});
    await page.waitForTimeout(2000);
    ok(posted('/api/run').length === 1 && !(await page.locator('#dlg').isVisible()), 'double click start: one job, no stop dialog');
  });
  await step('double click install', async () => {
    let n = 0;
    await fresh({ '**/api/run': async (route) => { n++; await slow(600, n === 1 ? { ok: true } : { err: 'busy' }, n === 1 ? 200 : 409)(route); }, '**/api/log**': json({ off: 0, text: '', running: true }) });
    await click('#s-home [data-screen="install"]');
    await page.evaluate(() => { const b = document.getElementById('inst-go'); b.click(); b.click(); });
    await page.waitForTimeout(1800);
    ok(posted('/api/run').length === 1 && !(await page.locator('#dlg').isVisible()), 'double click install: one job, no stop dialog');
  });
  await step('request fails', async () => {
    let n = 0;
    await fresh({ '**/api/run': (route) => (++n === 1 ? route.abort() : json({ ok: true })(route)), '**/api/log**': json({ off: 0, text: '', running: true }) });
    await local('#s-home [data-act="status"]');
    await page.waitForTimeout(500);
    await local('#s-home [data-act="status"]');
    ok(await shows('#run-title', '상태를 확인하고', 3000), 'after a failed request the button works again');
  });
  await step('focus while loading', async () => {
    await fresh({ '**/api/projects': slow(900, { projects: [{ ref, name: 'first', region: 'r', linked: false }] }) });
    await click('#s-home [data-act="link"]');
    await page.evaluate(() => window.dispatchEvent(new Event('focus')));
    await page.waitForTimeout(2500);
    ok(await page.locator('#link-list .item').count() === 1, 'focus while loading: each project listed once');
  });
  await step('delete wording', async () => {
    await fresh();
    await click('#s-home [data-screen="uninstall"]');
    ok((await page.locator('#un-data').locator('xpath=..').textContent()).includes('이 폴더'), 'uninstall: says which data is deleted (this folder)');
    await click('#s-uninstall [data-screen="home"]');
    await local('#s-home [data-act="stopclean"]');
    ok((await page.locator('#dlg').textContent()).includes('이 폴더'), 'stopclean: says which data is deleted (this folder)');
  });
  const evil = [{ ref, name: '<img src=x onerror="window.__xss=1">', region: '<b>r</b>', linked: true }];
  for (let i = 0; i < 60; i++) { evil.push({ ref, name: '아주긴프로젝트이름'.repeat(8) + i, region: 'ap-northeast-2', linked: false }); }
  await step('hostile names', async () => {
    await fresh({ '**/api/projects': json({ projects: evil }) });
    await click('#s-home [data-act="link"]');
    await page.waitForSelector('#link-list .item');
    ok(await page.locator('#link-list img, #link-list b').count() === 0 && !(await page.evaluate(() => window.__xss)), 'project names are shown as text, never as HTML');
    ok((await page.locator('#link-list .item').count()) === 61, '61 projects listed');
  });
  await step('hostile log', async () => {
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': json({ off: 9, text: '<img src=x onerror="window.__xss=2">' + 'x'.repeat(3000), running: false, rc: 0, act: 'status' }) });
    await local('#s-home [data-act="status"]');
    await page.waitForTimeout(600);
    ok(await page.locator('#log img').count() === 0 && !(await page.evaluate(() => window.__xss)), 'log output is shown as text, never as HTML');
    ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth), 'long log line: no sideways page scroll');
  });
  await step('big log', async () => {
    let n = 0;
    const chunk = ('a fairly ordinary progress line from the command line tool\n').repeat(1800);
    await fresh({ '**/api/run': json({ ok: true }), '**/api/log**': (route) => { n++; return json({ off: n, text: chunk, running: n < 20, rc: n < 20 ? null : 0, act: 'status' })(route); } });
    const t0 = Date.now();
    await local('#s-home [data-act="status"]');
    const done = await shows('#run-title', '상태를 확인했어요', 60000);
    const t1 = Date.now();
    await click('#run-home');
    ok(done && await shows('#headline', '', 3000), 'big log (about 2 MB): finishes and stays usable, ' + (t1 - t0) + ' ms');
  });
  for (const width of [320, 360, 768, 1920]) {
    await step('width ' + width, async () => {
      await page.setViewportSize({ width, height: 800 });
      const longName = '아주긴프로젝트이름'.repeat(8);
      const many = Array.from({ length: 12 }, (_, i) => '202601010000' + String(i).padStart(2, '0') + '_' + 'very_long_name_'.repeat(6) + '.sql');
      await fresh({ '**/api/projects': json({ projects: evil }), '**/api/info': info({ loggedIn: true, linkedRef: ref, linkedName: longName }), '**/api/push-preview': json({ upToDate: false, files: many }) });
      const wide = [];
      const measure = async (name) => { if (await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth + 1)) { wide.push(name); } };
      await measure('home');
      for (const s of ['install', 'all', 'uninstall', 'help', 'howto']) {
        await click('#s-home [data-screen="' + s + '"]'); await page.waitForTimeout(150); await measure(s);
        await page.goto(url); await page.waitForSelector('#next:not([disabled])');
      }
      await click('#s-home [data-act="link"]'); await page.waitForSelector('#link-list .item'); await measure('link');
      await page.goto(url); await page.waitForSelector('#next:not([disabled])');
      await local('#s-home [data-act="stopclean"]'); await measure('dialog');
      await page.goto(url); await page.waitForSelector('#next:not([disabled])');
      await measure('home with the local box');
      await click('#s-home [data-screen="all"]'); await click('.item[data-n="13"]'); await shows('#dlg-body', '.sql', 5000); await measure('preview dialog');
      await page.goto(url); await page.waitForSelector('#next:not([disabled])');
      await page.route('**/api/names**', json({ names: ['a'.repeat(120), 'B_'.repeat(60)], ref, target: longName }));
      await click('#s-home [data-screen="all"]'); await click('#all-list .item[data-n="26"]'); await page.waitForSelector('#pick-list .item'); await measure('pick');
      ok(wide.length === 0, 'width ' + width + ': no sideways scroll ' + wide.join(','));
    });
  }
  await page.setViewportSize({ width: 1100, height: 860 });
  const mine = 'C:\\Users\\me\\Documents\\my-shop';
  const ready = { installed: true, loggedIn: true, linkedRef: ref, linkedName: 'shop' };
  await step('work folder: default', async () => {
    await fresh({ '**/api/info': info(ready) });
    ok(await shows('#folder-note', '키트 폴더'), 'folder: says it uses the kit folder');
    ok(await page.isHidden('#btn-folder-reset'), 'folder: nothing to undo yet');
    await click('#row-folder [data-act="pickfolder"]');
    await page.waitForTimeout(400);
    ok(posted('/api/workdir').some((p) => p.includes('"pick":true')), 'folder: asks the PC to open the picker');
    ok(await shows('#toast', '작업 폴더를 바꿨어요'), 'folder: says it changed');
  });
  await step('work folder: chosen', async () => {
    await fresh({ '**/api/info': info(Object.assign({ workChosen: true, projectDir: mine }, ready)) });
    ok(await shows('#folder-note', 'my-shop'), 'folder: shows which folder');
    await click('#btn-folder-reset');
    await page.waitForTimeout(400);
    ok(posted('/api/workdir').some((p) => p.includes('"reset":true')), 'folder: back to the kit folder');
  });
  await step('work folder: cancelled and refused', async () => {
    await fresh({ '**/api/info': info(ready), '**/api/workdir': json({ ok: true, cancelled: true }) });
    await click('#row-folder [data-act="pickfolder"]');
    await page.waitForTimeout(400);
    ok(!(await page.textContent('#toast')).includes('바꿨어요'), 'folder: cancel changes nothing');
    await fresh({ '**/api/info': info(ready), '**/api/workdir': json({ err: 'system' }, 400) });
    await click('#row-folder [data-act="pickfolder"]');
    ok(await shows('#toast', 'Program Files'), 'folder: says why a folder is refused');
  });
  await step('work folder: gone', async () => {
    await fresh({ '**/api/info': info(Object.assign({ workChosen: true, workMissing: true, projectDir: mine }, ready)) });
    ok(await shows('#headline', '작업 폴더'), 'folder gone: headline says so');
    ok(await shows('#work-lost', 'my-shop'), 'folder gone: names the folder');
    ok(await shows('#next', '다시 고르기'), 'folder gone: the big button fixes it');
    await click('#next');
    await page.waitForTimeout(400);
    ok(posted('/api/workdir').some((p) => p.includes('"pick":true')), 'folder gone: picker');
    await click('#s-home [data-screen="all"]');
    await click('#all-list .item[data-n="26"]');
    ok(await shows('#toast', '작업 폴더') && await page.isHidden('#s-pick'), 'folder gone: nothing online is started');
  });
  await step('work folder: black window refused', async () => {
    await fresh({ '**/api/info': info(ready), '**/api/menu': json({ err: 'workdir' }, 409) });
    await click('#s-home [data-screen="all"]');
    await click('#all-list .item[data-n="27"]');
    ok(await shows('#toast', '작업 폴더'), 'folder gone: black window says why');
  });
  await step('work folder: narrow window, long path', async () => {
    await page.setViewportSize({ width: 320, height: 800 });
    await fresh({ '**/api/info': info(Object.assign({ workChosen: true, workMissing: true, projectDir: 'D:\\' + 'a-very-long-folder-name-without-any-space'.repeat(3) }, ready)) });
    const over = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    ok(over <= 0, 'folder: long path does not scroll sideways (' + over + ')');
    await page.setViewportSize({ width: 1100, height: 860 });
  });

  await step('clean console', async () => {
    const seen = [];
    const onConsole = (m) => { if (m.type() === 'error' || m.type() === 'warning') { seen.push(m.text()); } };
    await fresh();
    page.on('console', onConsole);
    await page.goto(url); await page.waitForSelector('#next:not([disabled])');
    for (const s of ['install', 'all', 'uninstall', 'help', 'howto']) { await click('#s-home [data-screen="' + s + '"]'); await page.waitForTimeout(400); await page.goto(url); await page.waitForSelector('#next:not([disabled])'); }
    await click('#s-home [data-act="link"]'); await page.waitForSelector('#link-list .item');
    page.off('console', onConsole);
    ok(seen.length === 0, 'normal use: no console errors or warnings ' + seen.slice(0, 3).join(' | '));
  });
  await page.unrouteAll({ behavior: 'ignoreErrors' });
  ok(errors.length === 0, 'no page errors: ' + errors.join(' | '));
  return out.join('\n');
}
