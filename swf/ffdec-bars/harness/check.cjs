// Checks the bars widget (swf/ffdec/BUILD.md step 7) by running it: renders the harness (scripts/frame_1/DoAction.as,
// compiled into harness.swf) in Ruffle inside headless Chrome (no window), the way the game stages TrueHUD's menu (a
// 1280 x 720 movie in showAll at the screen's size), and asserts what it reads back.
//
//   node check.cjs --dir <folder> --modules <node_modules> --offset <fMultipleBossBarsOffset> [--anchor <fBossBarAnchorY>]
//                  [--chrome <chrome.exe>] [--out <folder for the renders>] [--bg <picture of the game>] [--screens <WxH,...>] [--perf | --perf-only]
//
// <folder> holds harness.swf, the TrueHUD_Widgets.swf to check, TrueHUD 1.1.9's TrueHUD_Assets0-2.swf and Skyrim's
// gfxfontlib.swf; <node_modules> holds puppeteer-core and @ruffle-rs/ruffle. --offset is the fMultipleBossBarsOffset the
// players' TrueHUD reads (stage units).
//
// 1. The floating bars (scene=sheet, 1280 x 720): each bar's lines, lift, drawn top and foot in stage units from its anchor
//    are the ones the name plates are laid out on (the edge 3.6 units each side of the point, the lower lines inside the
//    lift so the foot stays at the health bar's).
// 2. Stacked boss bars (scene=stack) at 960x540, 1280x720, 1366x768, 1920x1080 and 3440x1440, at UI Scale 100% and 140%,
//    with and without a special bar, every bar with both lower lines and its damage counter: the traced boxes of
//    neighbouring bars do not overlap, and neither do their pixels (each bar rendered alone over flat grey without its soft
//    night: the rows it inks).
//    Under the compass (Dovakarn keeps the compass on screen, 28/11/2026): handed the HUD Menu's compass foot, one to three bars with and
//    without their lower lines at UI Scale 100%, 125% and 140%: the first bar's name box starts 4 HUD units under the foot, its ink below
//    the foot's row, and the widget's _root.dovBossFoot is the stack's lowest foot.
// 3. --perf: the script cost of a frame with 40 floating bars, 3 boss bars and the shout view (scene=perf), three runs;
//    --perf-only: that alone (any widget build with dovTick, e.g. an older one to compare against).
"use strict";
const fs = require("fs");
const path = require("path");
const http = require("http");
const assert = require("assert");

function args(argv) {
  const a = { perf: false };
  for (let i = 0; i < argv.length; i++) {
    const k = argv[i];
    if (k === "--perf") a.perf = true;
    else if (k === "--perf-only") { a.perf = true; a["perf-only"] = true; }
    else if (k.startsWith("--")) a[k.slice(2)] = argv[++i];
  }
  return a;
}
const opt = args(process.argv.slice(2));
if (!opt.dir || !opt.modules || !opt.offset) {
  console.error("usage: node check.cjs --dir <folder> --modules <node_modules> --offset <n> [--chrome exe] [--out folder] [--bg jpg] [--perf]");
  process.exit(2);
}
const OFFSET = Number(opt.offset);
// The served fBossBarAnchorY (skyrp server-admin/player-settings/MCM/Settings/TrueHUD.ini): where the DLL puts the first boss bar before
// the widget moves the stack under the compass
const ANCHOR = opt.anchor || "0.11";
const puppeteer = require(path.join(opt.modules, "puppeteer-core"));
const RUFFLE = path.join(opt.modules, "@ruffle-rs", "ruffle");
const CHROME = opt.chrome || ["C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe", "/usr/bin/google-chrome"].find((p) => fs.existsSync(p));
const OUT = opt.out ? path.resolve(opt.out) : null;
if (OUT) fs.mkdirSync(OUT, { recursive: true });

// The player's UI Scale in TrueHUD units, as Dovakarn's client writes _root.dovLootScale (skyrp lootScaleService.ts: the
// HUD movie's unit, DovLogic.uiStageScale, over TrueHUD's showAll unit)
function lootScale(w, h, ui) {
  const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));
  const pct = Math.round(clamp(ui * 100, 70, 140));
  const root = Math.max(15, h * 0.015);
  const top = (Math.min(h / 48, w / 85.3) / root) * 100;
  const bottom = (15 / root) * 100;
  const max = Math.max(100, Math.min(140, Math.floor(top / 5 + 1e-9) * 5));
  const min = Math.min(100, Math.max(70, Math.ceil(bottom / 5 - 1e-9) * 5));
  const usable = clamp(pct, min, max) / 100;
  const unit = (Math.max(15, 0.015 * h) / 15) * usable;
  return Math.round((unit / Math.min(w / 1280, h / 720)) * 10000) / 10000;
}

const MIME = { ".html": "text/html", ".js": "text/javascript", ".wasm": "application/wasm", ".swf": "application/x-shockwave-flash", ".jpg": "image/jpeg", ".png": "image/png" };
function page(W, H, vars, bg) {
  const back = bg ? `#05080b url(/bg/${encodeURIComponent(path.basename(bg))}) center/cover` : "#808080";
  return `<!doctype html><html><head><meta charset="utf-8"><style>
html,body{margin:0;width:${W}px;height:${H}px;overflow:hidden;background:${back}}
#p{position:absolute;left:0;top:0;width:${W}px;height:${H}px}</style>
<script>window.__calls=[];window.RufflePlayer=window.RufflePlayer||{};
window.RufflePlayer.config={autoplay:"on",unmuteOverlay:"hidden",splashScreen:false,letterbox:"off",wmode:"transparent",contextMenu:"off",
warnOnUnsupportedContent:false,logLevel:"warn",allowScriptAccess:true,quality:"high",backgroundColor:null,publicPath:"/ruffle/",scale:"showAll",forceScale:true};
window.dovTrace=function(){window.__calls.push([].slice.call(arguments));return null;};</script>
<script src="/ruffle/ruffle.js"></script></head><body><div id="p"></div><script>
var player=window.RufflePlayer.newest().createPlayer();player.style.width="${W}px";player.style.height="${H}px";
document.getElementById("p").appendChild(player);
player.ruffle().load({url:"/swf/harness.swf",parameters:${JSON.stringify(vars)},allowScriptAccess:true,wmode:"transparent",backgroundColor:null,scale:"showAll",letterbox:"off"}).then(function(){window.__loaded=true;},function(e){window.__loadError=String(e);});
</script></body></html>`;
}

let current = "";
const server = http.createServer((req, res) => {
  const url = decodeURIComponent(req.url.split("?")[0]);
  if (url === "/h.html") { res.writeHead(200, { "content-type": "text/html" }); return res.end(current); }
  const roots = [["/ruffle/", RUFFLE], ["/swf/", path.resolve(opt.dir)], ["/bg/", opt.bg ? path.dirname(path.resolve(opt.bg)) : path.resolve(opt.dir)], ["/", path.resolve(opt.dir)]];
  for (const [p, d] of roots) if (url.startsWith(p)) {
    const f = path.join(d, url.slice(p.length));
    if (fs.existsSync(f) && fs.statSync(f).isFile()) { res.writeHead(200, { "content-type": MIME[path.extname(f)] || "application/octet-stream" }); return res.end(fs.readFileSync(f)); }
  }
  res.writeHead(404); res.end();
});

async function run(browser, W, H, vars, o) {
  current = page(W, H, vars, o && o.bg);
  const tab = await browser.newPage();
  try {
    await tab.setViewport({ width: W, height: H, deviceScaleFactor: 1 });
    await tab.goto(`http://127.0.0.1:${server.address().port}/h.html`);
    await tab.waitForFunction("window.__loaded || window.__loadError", { timeout: 30000 });
    const err = await tab.evaluate("window.__loadError");
    if (err) throw new Error("Ruffle could not load the harness: " + err);
    await tab.waitForFunction("window.__calls.some(function(c){return c[0]=='ready'})", { timeout: 60000 });
    await new Promise((r) => setTimeout(r, 150));
    const lines = (await tab.evaluate("window.__calls")).map((c) => String(c[0])).filter((l) => l !== "ready");
    let rows = null;
    if (o && o.rows) rows = await inkRows(browser, await tab.screenshot({ encoding: "base64", clip: { x: 0, y: 0, width: W, height: H } }), W, H, o.rows);
    if (o && o.shot) await tab.screenshot({ path: o.shot, clip: { x: 0, y: 0, width: W, height: H } });
    return { lines, rows };
  } finally {
    await tab.close();
  }
}

// The rows of a render (over flat #808080) where anything is drawn between columns x0 and x1: [first, last] or null
async function inkRows(browser, b64, W, H, [x0, x1]) {
  const tab = await browser.newPage();
  try {
    await tab.setContent("<canvas id=c></canvas>");
    return await tab.evaluate(async (data, W, H, x0, x1) => {
      const img = new Image();
      await new Promise((ok, no) => { img.onload = ok; img.onerror = no; img.src = "data:image/png;base64," + data; });
      const c = document.getElementById("c");
      c.width = W; c.height = H;
      const g = c.getContext("2d");
      g.drawImage(img, 0, 0);
      const px = g.getImageData(0, 0, W, H).data;
      let first = -1, last = -1;
      for (let y = 0; y < H; y++) {
        for (let x = Math.max(0, x0); x < Math.min(W, x1); x++) {
          const i = (y * W + x) * 4;
          if (Math.abs(px[i] - 128) > 6 || Math.abs(px[i + 1] - 128) > 6 || Math.abs(px[i + 2] - 128) > 6) {
            if (first < 0) first = y;
            last = y;
            break;
          }
        }
      }
      return first < 0 ? null : [first, last];
    }, b64, W, H, x0, x1);
  } finally {
    await tab.close();
  }
}

const field = (line, k) => { const m = new RegExp(`\\|${k}=([^|]*)`).exec(line); return m ? m[1] : undefined; };

// --screens 1920x1080,3440x1440: those alone
const SCREENS = [[960, 540], [1280, 720], [1366, 768], [1920, 1080], [3440, 1440]].filter(([w, h]) => !opt.screens || opt.screens.split(",").includes(`${w}x${h}`));

(async () => {
  await new Promise((ok) => server.listen(0, "127.0.0.1", ok));
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ["--no-first-run", "--disable-extensions", "--mute-audio"] });
  let failures = 0;
  const check = (fn, label) => { try { fn(); console.log("  ok   " + label); } catch (e) { failures++; console.log("  FAIL " + label + ": " + e.message); } };
  try {
    // 1. The floating bars
    if (opt["perf-only"] === undefined) {
    console.log("floating bars (scene=sheet, 1280x720)");
    const sheet = await run(browser, 1280, 720, { scene: "sheet", scale: "1" }, OUT ? { bg: opt.bg, shot: path.join(OUT, "sheet-1280x720.png") } : null);
    const floats = Object.fromEntries(sheet.lines.filter((l) => l.startsWith("float|")).map((l) => [l.split("|")[1], l]));
    // name: [lines, lift] (TrueHUD_InfoBar resourcesYOffsetOne 6, Two 9), edge 3.6 = 10 HUD units / 2 x 0.72
    const want = { "target both": [2, -9], "hostile stamina": [1, -6], "other full": [0, 0], "seeker magicka": [1, -6], "low with trail": [0, 0], "target full": [2, -9], "killed": [0, 0] };
    for (const [name, [lines, lift]] of Object.entries(want)) {
      const l = floats[name];
      check(() => {
        assert.ok(l, "traced");
        assert.equal(Number(field(l, "lines")), lines, "lines");
        assert.equal(Number(field(l, "lift")), lift, "lift");
        assert.equal(Number(field(l, "top")), lift - 3.6, "top: the edge 3.6 over the lifted point");
        const foot = Number(field(l, "bottom"));
        assert.ok(foot <= 3.6 + 1e-9 && foot >= 3.4, `foot ${foot}: at the health bar's own (3.6), never below it`);
      }, `${name}: lines ${lines}, lift ${lift}, top ${lift - 3.6}, foot ${field(l || "", "bottom")}`);
    }
    // 2. Stacked boss bars
    for (const special of ["0", "1"]) {
      for (const [W, H] of SCREENS) {
        for (const ui of [1, 1.4]) {
          const scale = lootScale(W, H, ui);
          const tag = `${W}x${H} UI ${Math.round(ui * 100)}% (dovLootScale ${scale})${special === "1" ? " with a special bar" : ""}`;
          console.log(`stacked boss bars, offset ${OFFSET}: ${tag}`);
          const vars = { scene: "stack", scale: String(scale), offset: String(OFFSET), special };
          const shot = OUT ? path.join(OUT, `stack-${W}x${H}-ui${Math.round(ui * 100)}${special === "1" ? "-special" : ""}.png`) : null;
          const all = await run(browser, W, H, vars, shot ? { bg: opt.bg, shot } : null);
          const boss = all.lines.filter((l) => l.startsWith("boss|")).map((l) => ({ i: Number(l.split("|")[1]), k: Number(field(l, "k")), top: Number(field(l, "top")), bottom: Number(field(l, "bottom")), lines: Number(field(l, "lines")), special: field(l, "special") }));
          check(() => {
            assert.equal(boss.length, 3);
            for (const b of boss) {
              assert.equal(b.lines, 2, `bar ${b.i} shows both lower lines`);
              assert.equal(b.special, special === "1" ? "true" : "false", `bar ${b.i} special`);
            }
            for (let i = 0; i + 1 < boss.length; i++) assert.ok(boss[i].bottom < boss[i + 1].top, `bar ${i} foot ${boss[i].bottom} is above bar ${i + 1} top ${boss[i + 1].top}`);
          }, `traced boxes apart: ${boss.map((b) => `[${b.top}, ${b.bottom}] k ${b.k}`).join(" ")}`);
          // Each bar alone, no soft night, over flat grey: the rows it inks (the bar is centred; its width with the end marks
          // and the damage counter is well inside 1280 - 2 x 100 stage units)
          const s = Math.min(W / 1280, H / 720), ox = (W - 1280 * s) / 2;
          const cols = [Math.floor(ox + 100 * s), Math.ceil(ox + 1180 * s)];
          const bands = [];
          for (let i = 0; i < 3; i++) {
            const one = await run(browser, W, H, Object.assign({}, vars, { only: String(i), ground: "0" }), { rows: cols });
            bands.push(one.rows);
          }
          check(() => {
            for (let i = 0; i < 3; i++) assert.ok(bands[i], `bar ${i} is drawn`);
            for (let i = 0; i + 1 < 3; i++) assert.ok(bands[i][1] < bands[i + 1][0], `bar ${i} inks rows ${bands[i]}, bar ${i + 1} rows ${bands[i + 1]}`);
          }, `pixels apart: rows ${bands.map((b) => (b ? b.join("-") : "none")).join(", ")} (gaps ${bands.slice(1).map((b, i) => (b && bands[i] ? b[0] - bands[i][1] - 1 : "?")).join(", ")} px)`);
        }
      }
    }
      // 2b. Under the compass (Chris 28/11/2026: the compass stays, the boss bars below it; Dovakarn serves uBossBarModifyHUD 0 and
      // fBossBarAnchorY ANCHOR): handed the HUD Menu's compass foot as the client hands it (_root.dovCompassFoot), one, two and three
      // bars, with and without their lower lines, at UI Scale 100%, 125% and 140%. The first bar's name box starts DOV_COMPASS_GAP HUD
      // units under the foot, its ink (rendered alone over flat grey) below the foot's row, and the widget says the stack's foot
      // (_root.dovBossFoot) where its lowest bar ends
      for (const [W, H] of SCREENS) {
        for (const ui of [1, 1.25, 1.4]) {
          const scale = lootScale(W, H, ui);
          // The HUD Menu's foot (local-tools/dovui hudmenu HLogic.compassFoot: the band's middle 36 stage units down, the shout meter's
          // foot 21 of its units under it; these screens are 16:9 or wider, so the stage's top is the screen's)
          const compass = Math.round((36 + 21 * scale) * 100) / 100;
          for (const count of [1, 2, 3]) {
            for (const full of ["0", "1"]) {
              const tag = `${W}x${H} UI ${Math.round(ui * 100)}%, ${count} bar(s)${full === "1" ? ", no lower lines" : ""}, compass foot ${compass}`;
              const vars = { scene: "stack", scale: String(scale), offset: String(OFFSET), anchor: ANCHOR, compass: String(compass), count: String(count), full, shout: "0", special: "0" };
              const shot = OUT ? path.join(OUT, `compass-${W}x${H}-ui${Math.round(ui * 100)}-${count}${full === "1" ? "-nolines" : ""}.png`) : null;
              const all = await run(browser, W, H, vars, shot ? { bg: opt.bg, shot } : null);
              const boss = all.lines.filter((l) => l.startsWith("boss|")).map((l) => ({ k: Number(field(l, "k")), mid: Number(field(l, "mid")), top: Number(field(l, "top")), bottom: Number(field(l, "bottom")), lines: Number(field(l, "lines")) }));
              const stack = all.lines.find((l) => l.startsWith("stack|"));
              const s = Math.min(W / 1280, H / 720), ox = (W - 1280 * s) / 2;
              const one = await run(browser, W, H, Object.assign({}, vars, { only: "0", ground: "0" }), { rows: [Math.floor(ox + 100 * s), Math.ceil(ox + 1180 * s)] });
              check(() => {
                assert.equal(boss.length, count);
                for (const b of boss) assert.equal(b.lines, full === "1" ? 0 : 2, "lower lines");
                // Two or three are drawn smaller than one, never under 0.45 TrueHUD units a HUD unit (TrueHUD_BossBar DOV_CROWD, DOV_LEAST)
                const one1 = Math.min(scale, 1), bk = one1 * Math.max([1, 0.8, 0.65][count - 1], Math.min(1, 0.45 / one1)), gap = 4 * bk;
                for (const b of boss) assert.ok(Math.abs(b.k - bk) < 0.001, `drawn at ${b.k}, not ${bk}`);
                assert.ok(Math.abs(boss[0].top - (compass + gap)) < 0.05, `the first bar's top ${boss[0].top}, not the compass foot ${compass} + ${gap}`);
                // Each bar takes the room of what it shows and 5 units to the next one's name (Chris 13/12/2026: "look how much room it takes up")
                const foot = (full === "1" ? 8 : 23) * bk;
                for (let i = 0; i + 1 < boss.length; i++) {
                  assert.ok(boss[i].bottom < boss[i + 1].top, `bar ${i} foot ${boss[i].bottom} above bar ${i + 1} top ${boss[i + 1].top}`);
                  assert.ok(Math.abs(boss[i + 1].mid - boss[i].mid - foot - (5 + 36.7) * bk) < 0.1, `bar ${i + 1} stands ${boss[i + 1].mid - boss[i].mid} under bar ${i}`);
                }
                // (the foot keeps the room of both lower lines, shown or not)
                const lowest = boss[boss.length - 1].mid + 23 * bk;
                assert.ok(stack && Math.abs(Number(field(stack, "foot")) - lowest) < 0.1, `the stack's foot ${stack && field(stack, "foot")}, not ${lowest}`);
                assert.ok(one.rows && one.rows[0] > compass * s, `the first bar inks from row ${one.rows && one.rows[0]}, the compass ends at ${Math.round(compass * s)}`);
              }, `${tag}: first bar's top ${boss[0] && boss[0].top}, ink from row ${one.rows ? one.rows[0] : "none"} (compass at ${Math.round(compass * s)}), foot ${stack && field(stack, "foot")}`);
            }
          }
        }
      }
    }
    // 2c. A row of effect icons under a boss bar (Chris 12/12/2026): the client says who has one and how tall it is (_root.dovBossRows);
    // only the bars below such a bar move, by exactly a row each; the row's place (dovRowY) is the bar's foot, the next bar starts
    // under the row, and the stack's foot counts a row under the last bar
    if (opt["perf-only"] === undefined) {
      const ROW = 22.5;
      for (const [W, H] of SCREENS) for (const ui of [1, 1.4]) {
        const scale = lootScale(W, H, ui), compass = Math.round((36 + 21 * scale) * 100) / 100;
        const vars = { scene: "stack", scale: String(scale), offset: String(OFFSET), anchor: ANCHOR, compass: String(compass), shout: "0", special: "0" };
        const read = async (rows, shot) => {
          const r = await run(browser, W, H, rows === null ? vars : Object.assign({ rows }, vars), shot);
          return { boss: r.lines.filter((l) => l.startsWith("boss|")).map((l) => ({ top: Number(field(l, "top")), bottom: Number(field(l, "bottom")), row: Number(field(l, "row")) })), foot: Number(field(r.lines.find((l) => l.startsWith("stack|")), "foot")) };
        };
        const none = await read(null);
        for (const have of [[], [0], [1], [2], [0, 2], [0, 1, 2]]) {
          const shot = OUT && have.length === 3 ? { bg: opt.bg, shot: path.join(OUT, `rows-${W}x${H}-ui${Math.round(ui * 100)}.png`) } : null;
          const now = await read(have.length ? [ROW, ...have].join("|") : "", shot);
          check(() => {
            for (let i = 0; i < 3; i++) {
              const push = have.filter((h) => h < i).length * ROW;
              assert.ok(Math.abs(now.boss[i].top - none.boss[i].top - push) < 0.05, `bar ${i} moved ${now.boss[i].top - none.boss[i].top}, not ${push}`);
              assert.ok(Math.abs(now.boss[i].row - none.boss[i].row - push) < 0.05, `bar ${i}'s row moved ${now.boss[i].row - none.boss[i].row}, not ${push}`);
              assert.ok(now.boss[i].row >= now.boss[i].bottom - 0.1, `bar ${i}'s row at ${now.boss[i].row}, the bar ends at ${now.boss[i].bottom}`);
              if (i < 2) assert.ok(now.boss[i].row + (have.includes(i) ? ROW : 0) < now.boss[i + 1].top, `bar ${i}'s row ends at ${now.boss[i].row + ROW}, bar ${i + 1} starts at ${now.boss[i + 1].top}`);
            }
            const foot = now.boss[2].row + (have.includes(2) ? ROW : 0);
            assert.ok(Math.abs(now.foot - foot) < 0.1, `the stack's foot ${now.foot}, not ${foot}`);
          }, `icon rows under ${have.length ? have.join(", ") : "none"}: ${W}x${H} UI ${Math.round(ui * 100)}%`);
        }
      }
    }
    // 3. Frame cost
    if (opt.perf) {
      console.log("frame cost (scene=perf, 1920x1080)");
      for (let n = 0; n < 3; n++) {
        const p = await run(browser, 1920, 1080, { scene: "perf", scale: "0.72", offset: String(OFFSET) });
        for (const l of p.lines.filter((x) => x.startsWith("perf|"))) console.log("  " + l);
      }
    }
  } finally {
    await browser.close();
    server.close();
  }
  console.log(failures ? `${failures} check(s) failed` : "all checks passed");
  process.exit(failures ? 1 : 0);
})().catch((e) => { console.error(e); process.exit(1); });
