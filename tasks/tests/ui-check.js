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
  await step('start turns Docker on', async () => {
    await fresh();
    await click('#s-home [data-act="start"]');
    ok(await shows('#run-title', '로컬을 켰어요', 25000), 'start: finished without asking about Docker');
    ok(posted('/api/docker-start').length === 1 && posted('/api/run').some((p) => p.includes('"start"')), 'start: Docker started, then local');
  });
  await step('cancel waiting', async () => {
    await fresh({ '**/api/docker': json({ docker: false }), '**/api/docker-start': json({ ok: true }) });
    await click('#s-home [data-act="start"]');
    ok(await shows('#run-title', 'Docker를 켜고', 5000), 'start: waiting screen');
    await click('#run-stop');
    ok(await shows('#headline', '', 5000) && posted('/api/run').length === 0, 'start: cancel goes home and runs nothing');
  });
  await step('no Docker installed', async () => {
    await fresh({ '**/api/docker': json({ docker: false }), '**/api/docker-start': json({ err: 'nodocker' }, 404) });
    await click('#s-home [data-act="start"]');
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
    await click('#s-home [data-act="status"]');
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
  await page.unrouteAll({ behavior: 'ignoreErrors' });
  ok(errors.length === 0, 'no page errors: ' + errors.join(' | '));
  return out.join('\n');
}
