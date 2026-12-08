#!/usr/bin/env node

import { execFileSync, spawn } from 'node:child_process';
import { createReadStream } from 'node:fs';
import { mkdtemp, readFile, readdir, rename, rm, stat, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { dirname, extname, join, resolve, sep } from 'node:path';
import { setTimeout as sleep } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';

const root = dirname(fileURLToPath(import.meta.url));
const slides = join(root, '_slides');
const destination = join(root, 'Tau-Ceti-and-Formal-Commons.pdf');
const args = process.argv.slice(2);
const watch = args.includes('--watch');
const renderOnly = args.includes('--render-only');
const environment = process.env;
const mime = new Map([
  ['.css', 'text/css'], ['.html', 'text/html; charset=utf-8'],
  ['.js', 'text/javascript'], ['.json', 'application/json'],
  ['.png', 'image/png'], ['.svg', 'image/svg+xml'],
  ['.woff2', 'font/woff2'],
]);

async function until(check, description) {
  const deadline = Date.now() + 30000;
  while (Date.now() < deadline) {
    const result = await check();
    if (result) return result;
    await sleep(100);
  }
  throw new Error(`Timed out waiting for ${description}`);
}

async function serveSlides() {
  const server = createServer(async (request, response) => {
    try {
      const url = new URL(request.url, 'http://localhost');
      const file = resolve(slides, '.' + decodeURIComponent(url.pathname));
      if (!file.startsWith(slides + sep) || !(await stat(file)).isFile()) {
        response.writeHead(404).end();
        return;
      }
      response.writeHead(200, {
        'Content-Type': mime.get(extname(file)) ?? 'application/octet-stream',
      });
      createReadStream(file).on('error', () => response.destroy()).pipe(response);
    } catch {
      response.writeHead(404).end();
    }
  });
  await new Promise((done, fail) => server.once('error', fail).listen(0, '127.0.0.1', done));
  return server;
}

async function connect(url) {
  const socket = new WebSocket(url);
  await new Promise((done, fail) => {
    socket.addEventListener('open', done, { once: true });
    socket.addEventListener('error', fail, { once: true });
  });
  let id = 0;
  const pending = new Map();
  socket.addEventListener('message', ({ data }) => {
    const message = JSON.parse(data);
    const call = pending.get(message.id);
    if (!call) return;
    pending.delete(message.id);
    clearTimeout(call.timer);
    if (message.error) call.fail(new Error(message.error.message));
    else call.done(message.result);
  });
  socket.addEventListener('close', () => {
    for (const call of pending.values()) {
      clearTimeout(call.timer);
      call.fail(new Error('Chromium disconnected'));
    }
    pending.clear();
  });
  return {
    close: () => socket.close(),
    send(method, params = {}) {
      return new Promise((done, fail) => {
        const next = ++id;
        const timer = setTimeout(() => {
          pending.delete(next);
          fail(new Error(`Chromium did not respond to ${method}`));
        }, 30000);
        pending.set(next, { done, fail, timer });
        socket.send(JSON.stringify({ id: next, method, params }));
      });
    },
  };
}

async function exportPdf(output = destination) {
  const server = await serveSlides();
  const profile = await mkdtemp(join(tmpdir(), 'deck-chromium-'));
  const staging = await mkdtemp(join(dirname(output), '.deck-pdf-'));
  const browser = spawn(environment.CHROMIUM || 'chromium', [
    '--headless', '--remote-debugging-port=0', '--disable-background-networking',
    '--no-first-run', '--no-default-browser-check', `--user-data-dir=${profile}`,
    'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] });
  let browserError;
  let browserLog = '';
  browser.on('error', error => { browserError = error; });
  browser.stderr.on('data', data => { browserLog = (browserLog + data).slice(-2000); });
  let cdp;
  try {
    const port = await until(async () => {
      if (browserError) throw browserError;
      if (browser.exitCode !== null) throw new Error(`Chromium exited: ${browserLog}`);
      return (await readFile(join(profile, 'DevToolsActivePort'), 'utf8').catch(() => '')).split('\n')[0];
    }, 'Chromium');
    const tabs = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
    cdp = await connect(tabs.find(tab => tab.type === 'page').webSocketDebuggerUrl);
    const preview = `http://127.0.0.1:${server.address().port}/index.html`;
    await cdp.send('Emulation.setEmulatedMedia', { media: 'screen' });
    await cdp.send('Page.navigate', { url: preview });
    const evaluate = async expression => {
      const { result, exceptionDetails } = await cdp.send('Runtime.evaluate', {
        expression, returnByValue: true, awaitPromise: true,
      });
      if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
      return result.value;
    };
    const { width, height } = await until(() => evaluate(`(() => {
      if (!window.Reveal?.isReady()) return null;
      const { width, height } = Reveal.getConfig();
      return { width, height };
    })()`), 'Reveal presentation');
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width, height, deviceScaleFactor: 1, mobile: false,
    });
    // Use the screen layout, as in the Freiburg deck's exporter. Reveal's PDF
    // layout zeros out section padding and changes cover positioning.
    const slidesToPrint = await evaluate(`(async () => {
      const style = document.createElement('style');
      style.textContent = ${JSON.stringify(`
        @page { size: 13.333in 7.5in; margin: 0; }
        html, body { width: ${width}px; height: ${height}px; }
        * { print-color-adjust: exact; -webkit-print-color-adjust: exact; }
        .reveal .controls, .reveal .progress { display: none !important; }
        .reveal .fragment { transition: none !important; }
      `)};
      document.head.append(style);
      Reveal.configure({ transition: 'none', backgroundTransition: 'none', autoSlide: 0 });
      await document.fonts.ready;
      return Reveal.getSlides().map(slide => Reveal.getIndices(slide));
    })()`);
    if (!slidesToPrint.length) throw new Error('No slides to export');
    const pages = [];
    for (const [index, position] of slidesToPrint.entries()) {
      await evaluate(`(async ({ h, v }) => {
        Reveal.slide(h, v, Number.MAX_SAFE_INTEGER);
        const slide = Reveal.getCurrentSlide();
        await Promise.all([...slide.querySelectorAll('img')].map(image => image.decode()));
        // Animations in iframes (editor-demo.html) print a single still. If the iframe has
        // data-online-deck, the still links to this slide in the deck online, over the iframe's
        // positioned wrapper. Reveal sets the iframe's src when the slide is
        // shown, so wait for it to load.
        for (const frame of slide.querySelectorAll('iframe')) {
          await new Promise(resolve => {
            const ready = () => frame.contentWindow?.showStill && frame.contentDocument?.readyState === 'complete';
            const poll = () => ready() ? resolve() : setTimeout(poll, 50);
            poll();
          });
          await frame.contentDocument.fonts.ready;
          frame.contentWindow.showStill(frame.dataset.onlineDeck ? '▶ Play the animation online' : '');
          if (frame.dataset.onlineDeck && !frame.nextElementSibling?.classList.contains('pdf-link')) {
            const link = document.createElement('a');
            link.className = 'pdf-link';
            link.href = frame.dataset.onlineDeck + '#/' + h + (v ? '/' + v : '');
            link.style.cssText = 'position: absolute; inset: 0;';
            frame.after(link);
          }
        }
        await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
      })(${JSON.stringify(position)})`);
      // Lay out at the deck's size (1920x1080 CSS px), but print on a standard 16:9
      // widescreen page (13.333in x 7.5in, the PowerPoint default) by scaling down.
      const pdf = await cdp.send('Page.printToPDF', {
        printBackground: true, displayHeaderFooter: false, preferCSSPageSize: true,
        scale: (13.333 * 96) / width,
      });
      const page = join(staging, `${index + 1}.pdf`);
      await writeFile(page, Buffer.from(pdf.data, 'base64'));
      pages.push(page);
    }
    const candidate = join(staging, 'deck.pdf');
    execFileSync('pdfunite', [...pages, candidate], { stdio: 'inherit' });
    const info = execFileSync('pdfinfo', [candidate], { encoding: 'utf8', env: { ...environment, LC_ALL: 'C' } });
    const printed = Number(info.match(/^Pages:\s+(\d+)/m)?.[1]);
    if (printed !== pages.length) {
      throw new Error(`PDF has ${printed} pages for ${pages.length} slides`);
    }
    await rename(candidate, output);
    console.log(`Updated ${output} (${printed} pages)`);
  } finally {
    cdp?.close();
    const exited = new Promise(done => browser.once('close', done));
    if (browser.exitCode === null && !browserError) {
      browser.kill();
      await Promise.race([exited, sleep(2000)]);
    }
    server.closeAllConnections();
    server.close();
    await rm(profile, { recursive: true, force: true });
    await rm(staging, { recursive: true, force: true });
  }
}

async function sourceSnapshot(directory = root) {
  const files = [];
  for (const entry of (await readdir(directory, { withFileTypes: true })).sort((a, b) => a.name.localeCompare(b.name))) {
    if (entry.name.startsWith('.') || entry.name === '_slides') continue;
    const path = join(directory, entry.name);
    if (entry.isDirectory()) files.push(...await sourceSnapshot(path));
    else if (directory !== root || /\.(lean|css|html|toml|json|mjs)$/.test(entry.name) || entry.name === 'lean-toolchain') {
      const file = await stat(path).catch(() => null);
      if (file) files.push(`${path}:${file.mtimeMs}:${file.size}`);
    }
  }
  return files;
}

async function rebuild() {
  execFileSync('python3', ['tools/figures.py'], { cwd: root, stdio: 'inherit', timeout: 60000 });
  execFileSync('lake', ['exe', 'generate-slides'], { cwd: root, stdio: 'inherit', timeout: 240000 });
  await exportPdf();
}

if (renderOnly) {
  await exportPdf(resolve(args[args.indexOf('--render-only') + 1] || destination));
} else if (watch) {
  let lastAttempt = '';
  for (;;) {
    const current = (await sourceSnapshot()).join('\n');
    if (current !== lastAttempt) {
      await sleep(650);
      if ((await sourceSnapshot()).join('\n') !== current) continue;
      lastAttempt = current;
      try {
        console.log(`[${new Date().toISOString()}] Rebuilding slides`);
        await rebuild();
      } catch (error) {
        console.error(error.message);
      }
    }
    await sleep(750);
  }
} else {
  await rebuild();
}
