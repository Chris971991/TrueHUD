// Offline stage for TrueHUD's boss bar, floating info bars and standalone shout indicator in Dovakarn's look
// (swf/ffdec/BUILD.md step 7). Loads a TrueHUD_Widgets.swf beside it (FlashVar "widgets"), places the widgets as
// TrueHUD.dll does (BossInfoBar.cpp: the boss bars at fBossBarAnchorX/Y, 0.5 and 0.08 of the stage, each further one
// fMultipleBossBarsOffset lower; ShoutIndicator.cpp: the shout indicator at the first one's end at 50%), feeds them the
// DLL's calls each frame (loadConfig, updateData with the 19th value, updateSpecial, setProgress, playFlash), drops health
// part way through so the trail shows (the phantom held 30 s here), and says "ready" through ExternalInterface "dovTrace".
// FlashVars:
//   scene  = "sheet" (every state), "scene" (one fight as it stands in the game), "stack" (three boss bars stacked at
//            the game's offset, every one with both lower lines and its damage counter) or "perf" (frame cost, below)
//   scale  = _root.dovLootScale (the player's UI Scale in TrueHUD units)
//   offset = fMultipleBossBarsOffset (stage units, TrueHUD's default 50; Dovakarn serves its own, MCM/Settings/TrueHUD.ini)
//   special = "1": the stacked boss bars also show a special bar (it lifts the name a line)
//   only   = stack: draw only the boss bar at this index (the others are fed but hidden), for a pixel read-back
//   ground = "0": no soft night behind boss names (a pixel read-back measures the bar, not its shadow)
//   anchor = fBossBarAnchorY (0.08 by default, TrueHUD's and the fork's own)
//   compass = _root.dovCompassFoot: where the HUD Menu's compass ends (stage units), as Dovakarn's client hands it over;
//            left out, the widget takes the HUD Menu's place on a 16:9 screen (TrueHUD_BossBar.dovStack)
//   count  = stack: how many boss bars (1 to 4, default 3)
//   full   = "1": stack: every boss's magicka and stamina full, so no lower lines show
//   shout  = "0": no standalone shout indicator (Dovakarn serves uBossBarModifyHUD 0: the DLL never adds it)
//   bars   = perf: how many floating bars (default 40)
//   reps   = perf: how many frames to time (default 20; Ruffle stops a script after about 15 s, which the widget before
//            its review, c35609a, passed at 100)
// Read-backs (before "ready"), one dovTrace line each:
//   "float|<name>|lines=..|lift=..|top=..|bottom=..|alpha=.."    a floating bar, in stage units from its anchor
//   "boss|<i>|<name>|lines=..|special=..|k=..|top=..|bottom=..|name=..|size=..|halfOuter=..|shift=.."   a boss bar, top
//                                                                  and bottom in stage units on the stage (every drawn
//                                                                  part's box, with the view's shift under the compass); k: the
//                                                                  stage units a HUD unit takes, mid: the bar's middle
//   "stack|foot=..|shift=.."                                       _root.dovBossFoot and the boss bars' shift
//   "perf|..."                                                     ms of script per frame (perf scene)
var file = _root.widgets != undefined ? String(_root.widgets) : "TrueHUD_Widgets.swf";
if (_root.scale != undefined) {
  _root.dovLootScale = Number(_root.scale);
}
var scene = _root.scene != undefined ? String(_root.scene) : "sheet";
var offset = _root.offset != undefined ? Number(_root.offset) : 50;
var only = _root.only != undefined ? Number(_root.only) : -1;
var ground = _root.ground != "0";
var perfBars = _root.bars != undefined ? Number(_root.bars) : 40;
var count = _root.count != undefined ? Number(_root.count) : 3;
var full = _root.full == "1";
var withShout = _root.shout != "0";
// rows = "<stage units>|<boss index>|...": the bosses with a row of effect icons, as the client writes it (_root.dovBossRows; a
//        boss's dovId here is its index)
if (_root.rows != undefined) {
  _root.dovBossRows = String(_root.rows);
}
if (_root.compass != undefined) {
  _root.dovCompassFoot = Number(_root.compass);
}
var holder = this.createEmptyMovieClip("holder", 1);
var loader = new MovieClipLoader();
var listener = new Object();
var COLOURS = [0xDF2020, 0xCBCBCB, 0x4D0F0F, 0x5F0000, 0xDF2020,
  0x284BD7, 0xCBCBCB, 0x0E1A4D, 0x5F0000, 0x284BD7,
  0x007E00, 0xCBCBCB, 0x004D00, 0x5F0000, 0x007E00,
  0xFFA600, 0xCBCBCB, 0x805300, 0x5F0000, 0xFFA600];
var ANCHOR_X = 1280 * 0.5;
var ANCHOR_Y = 720 * (_root.anchor != undefined ? Number(_root.anchor) : 0.08);
// boss: name, x, y, health from, health to, magicka %, stamina %, pools, special % (-1 none)
// info: name, x, y, targetType, health from, health to, magicka %, stamina %, pools
var bosses;
var infos;
var shout;
if (scene == "scene") {
  bosses = [["Mirmulnir", ANCHOR_X, ANCHOR_Y, 1, 0.46, 0.55, 0.62, 3, -1]];
  infos = [["a", 520, 330, 0, 1, 0.64, 0.8, 0.45, 3], ["b", 700, 300, 1, 1, 0.3, 1, 0.7, 2], ["c", 830, 365, 3, 1, 1, 1, 1, 3]];
  shout = [ANCHOR_X + 200 + 50, ANCHOR_Y, 0.55];
} else if (scene == "stack") {
  var sp = _root.special == "1" ? 0.4 : -1;
  bosses = [
    ["Mirmulnir", ANCHOR_X, ANCHOR_Y, 1, 0.5, 0.4, 0.7, 3, sp],
    ["Konahrik, the Dragon Priest of the Forgotten Vale under Bleak Falls", ANCHOR_X, ANCHOR_Y + offset, 0.8, 0.3, 0.6, 0.5, 3, sp],
    ["Frost Troll", ANCHOR_X, ANCHOR_Y + 2 * offset, 1, 0.75, 0.5, 0.3, 3, sp],
    ["Alduin", ANCHOR_X, ANCHOR_Y + 3 * offset, 0.9, 0.6, 0.8, 0.2, 3, sp]
  ];
  bosses = bosses.slice(0, Math.max(1, Math.min(4, count)));
  if (full) {
    for (var fb = 0; fb < bosses.length; fb++) {
      bosses[fb][5] = 1;
      bosses[fb][6] = 1;
    }
  }
  infos = [];
  shout = [ANCHOR_X + 200 + 50, ANCHOR_Y, 0.45];
} else if (scene == "perf") {
  bosses = [["Mirmulnir", ANCHOR_X, ANCHOR_Y, 1, 0.5, 0.4, 0.7, 3, -1],
    ["Alduin", ANCHOR_X, ANCHOR_Y + offset, 1, 0.5, 0.4, 0.7, 3, -1],
    ["Frost Troll", ANCHOR_X, ANCHOR_Y + 2 * offset, 1, 0.5, 0.4, 0.7, 3, -1]];
  infos = [];
  for (var q = 0; q < perfBars; q++) {
    // Three in four on screen (a fight's bars: the target, hostiles, others); one in four hidden as TrueHUD hides one
    // off screen or faded out (its _visible false or _alpha 0)
    infos.push(["bar " + q, 80 + (q % 10) * 120, 300 + Math.floor(q / 10) * 90, q == 0 ? 0 : 1, 1, 0.4 + (q % 5) * 0.1, 0.8, 0.6, 3]);
  }
  shout = [ANCHOR_X + 200 + 50, ANCHOR_Y, 0.45];
} else {
  bosses = [
    ["Mirmulnir", 640, 64, 1, 1, 1, 1, 3, -1],
    ["Alduin", 640, 176, 1, 0.5, 0.4, 0.7, 3, -1],
    ["Konahrik, the Dragon Priest of the Forgotten Vale under Bleak Falls", 640, 288, 0.6, 0.12, 1, 0.3, 2, -1],
    ["Frost Troll", 640, 400, 1, 0.35, 0.5, 1, 1, 0.4]
  ];
  infos = [
    ["target both", 200, 560, 0, 1, 0.64, 0.55, 0.45, 3],
    ["hostile stamina", 420, 560, 1, 1, 0.82, 1, 0.5, 2],
    ["other full", 600, 560, 3, 1, 1, 1, 1, 3],
    ["seeker magicka", 780, 560, 1, 1, 0.5, 0.45, 1, 1],
    ["low with trail", 960, 560, 1, 0.9, 0.18, 1, 1, 3],
    ["target full", 1120, 560, 0, 1, 1, 1, 1, 3],
    ["killed", 200, 660, 1, 1, 0, 1, 1, 3]
  ];
  shout = [640 + 200 + 50, 64, 0.45];
}
var bossClips = [];
var infoClips = [];
var shoutClip;
function bossConfig(w) {
  // (as the DLL calls it with Dovakarn's settings: the lower lines centred, uBossBarResourceAlignment 0, skyrp player-settings TrueHUD.ini)
  var a = [1, true, false, true, true, 2, 1, 1, true, 0, 0, 0, 30, 60, 100, 400, 100].concat(COLOURS);
  w.loadConfig.apply(w, a);
}
function infoConfig(w) {
  var a = [0, 0, true, false, 0, 1, 0, 2, 1, 1, 1, 1, 0, 0, 0, true, 0, 30, 2, 100, 60, 30, 100, 70].concat(COLOURS);
  w.loadConfig.apply(w, a);
}
function feedBoss(w, c, after) {
  var h = after ? c[4] : c[3];
  w.updateData(1, 0, 0, 0, c[0], 40, 0xCC2929, 0xCC2929, 7, 2000, 2000 * h, h, 300, 300 * c[5], c[5], 400, 400 * c[6], c[6], c[7]);
  if (c[8] >= 0) {
    w.updateSpecial(100, 100 * c[8], c[8]);
  }
}
function feedInfo(w, c, after, i) {
  var h = after ? c[5] : c[4];
  var state = (after && c[0] == "killed") ? 4 : 0;
  var shown = 0;
  if (scene == "perf" && after && i % 4 == 3) {
    shown = 1;
  }
  w.updateData(c[3], shown, 0, state, c[0], 10, 0xCBCBCB, 0xCBCBCB, 2, 100, 100 * h, h, 100, 100 * c[6], c[6], 100, 100 * c[7], c[7], c[8]);
}
function r2(v) {
  return Math.round(v * 100) / 100;
}
// A boss bar's drawn extent on the stage: the top of the highest drawn part's box (name, special line, health bar with its
// halo, end marks) and the foot of the lowest (lower lines with their halo, damage counter). Text boxes are the fields'
// own, so the extent is a little more than the ink
function bossExtent(b) {
  var k = b.dovK * b.dovView._yscale / 100;
  var g = b.dovGeom();
  var top = -(g.h / 2 + g.halo);
  var bottom = g.h / 2 + g.halo;
  top = Math.min(top, -5.5);
  if (b.dovSpecial._visible) {
    top = Math.min(top, b.dovSpecial._y - b.dovL1 / 2 - g.halo);
  }
  if (b.dovName._visible) {
    top = Math.min(top, b.dovName._y + 2);
    bottom = Math.max(bottom, b.dovName._y + b.dovName._height);
  }
  if (b.dovPanel._visible) {
    bottom = Math.max(bottom, b.dovPanel._y + b.dovL2 + g.halo);
  }
  if (b.dovDamage._visible) {
    top = Math.min(top, b.dovDamage._y + 2);
    bottom = Math.max(bottom, b.dovDamage._y + b.dovDamage._height);
  }
  var dy = b.dovView._y;
  return [b._y + dy + top * k, b._y + dy + bottom * k];
}
function readBack() {
  for (var m = 0; m < infoClips.length && scene != "perf"; m++) {
    var w = infoClips[m];
    var bottom = w.dovView._y + (w.dovHealth._y + 5) * w.dovK;
    if (w.dovPanel._visible) {
      bottom = w.dovView._y + (w.dovPanel._y + w.dovL2) * w.dovK;
    }
    flash.external.ExternalInterface.call("dovTrace", "float|" + infos[m][0] + "|lines=" + w.uDisplayedResources + "|lift=" + r2(w.Bars._y) +
      "|top=" + r2(w.dovView._y - 5 * w.dovK) + "|bottom=" + r2(bottom) + "|alpha=" + Math.round(w._alpha));
  }
  for (var n = 0; n < bossClips.length; n++) {
    var bb = bossClips[n];
    var e = bossExtent(bb);
    flash.external.ExternalInterface.call("dovTrace", "boss|" + n + "|" + bosses[n][0].substr(0, 12) + "|row=" + bb.dovRowY + "|lines=" + bb.uDisplayedResources + "|special=" + bb.bDisplayedSpecial +
      "|k=" + Math.round(bb.dovK * bb.dovView._yscale * 100) / 10000 + "|mid=" + r2(bb._y + bb.dovView._y) + "|x=" + r2(bb._x + bb.dovView._x) + "|top=" + r2(e[0]) + "|bottom=" + r2(e[1]) + "|name=" + bb.dovName.text + "|size=" + bb.dovNameSize + "|halfOuter=" + r2(bb.dovHalfOuter) + "|shift=" + r2(bb.dovView._y));
  }
  if (bossClips.length > 0) {
    flash.external.ExternalInterface.call("dovTrace", "stack|foot=" + _root.dovBossFoot + "|shift=" + r2(bossClips[0].dovView._y));
  }
  if (shoutClip != null && shoutClip.dovView != undefined) {
    flash.external.ExternalInterface.call("dovTrace", "shout|x=" + r2(shoutClip.dovView._x) + "|y=" + r2(shoutClip.dovView._y) + "|k=" + r2(shoutClip.dovView._xscale / 100) + "|visible=" + shoutClip.dovView._visible);
  }
}
// What a frame of TrueHUD's costs in script: the DLL's updateData on every bar (InfoBarBase.cpp, each frame) and our view's
// tick on every bar, R times over, and the standalone shout view's tick
function perf() {
  var R = _root.reps != undefined ? Number(_root.reps) : 20;
  var t0 = getTimer();
  for (var r = 0; r < R; r++) {
    for (var i = 0; i < infoClips.length; i++) {
      infoClips[i].dovTick();
    }
    for (var j = 0; j < bossClips.length; j++) {
      bossClips[j].dovTick();
    }
  }
  var tTick = (getTimer() - t0) / R;
  t0 = getTimer();
  for (r = 0; r < R; r++) {
    for (i = 0; i < infoClips.length; i++) {
      feedInfo(infoClips[i], infos[i], true, i);
      infoClips[i].dovTick();
    }
    for (j = 0; j < bossClips.length; j++) {
      feedBoss(bossClips[j], bosses[j], true);
      bossClips[j].dovTick();
    }
  }
  var tFrame = (getTimer() - t0) / R;
  t0 = getTimer();
  for (r = 0; r < R * 5; r++) {
    if (shoutClip != null) {
      shoutClip.dovTick();
    }
  }
  var tShout = (getTimer() - t0) / (R * 5);
  var hidden = 0;
  for (i = 0; i < infoClips.length; i++) {
    if (!infoClips[i]._visible || infoClips[i]._alpha <= 0) {
      hidden++;
    }
  }
  flash.external.ExternalInterface.call("dovTrace", "perf|bars=" + infoClips.length + "|hidden=" + hidden + "|bosses=" + bossClips.length +
    "|tickMs=" + Math.round(tTick * 1000) / 1000 + "|frameMs=" + Math.round(tFrame * 1000) / 1000 + "|shoutMs=" + Math.round(tShout * 10000) / 10000);
}
listener.onLoadInit = function(t) {
  var i;
  for (i = 0; i < bosses.length; i++) {
    var b = holder.attachMovie("TrueHUD_BossBar", "boss" + i, 10 + i);
    b._x = bosses[i][1];
    b._y = bosses[i][2];
    bossConfig(b);
    b.dovId = String(i);
    bossClips.push(b);
  }
  for (i = 0; i < infos.length; i++) {
    var f = holder.attachMovie("TrueHUD_InfoBar", "info" + i, 100 + i);
    f._x = infos[i][1];
    f._y = infos[i][2];
    infoConfig(f);
    infoClips.push(f);
  }
  shoutClip = withShout ? holder.attachMovie("TrueHUD_ShoutIndicator", "TrueHUD_ShoutIndicator", 60) : null;
  if (shoutClip != null) {
    shoutClip._x = shout[0];
    shoutClip._y = shout[1];
    shoutClip._xscale = 50;
    shoutClip._yscale = 50;
    shoutClip.loadConfig(100);
  }
  var frames = 0;
  var tick = holder.createEmptyMovieClip("tick", 9999);
  tick.onEnterFrame = function() {
    frames++;
    if (frames < 3) {
      return;
    }
    var after = frames > 12;
    for (var j = 0; j < bossClips.length; j++) {
      feedBoss(bossClips[j], bosses[j], after);
      if (only >= 0 && j != only) {
        // (its view alone: a bar TrueHUD hides gives its room to the others)
        bossClips[j].dovView._visible = false;
      }
      if (!ground && bossClips[j].dovGround != undefined) {
        bossClips[j].dovGround._visible = false;
      }
    }
    for (var k = 0; k < infoClips.length; k++) {
      feedInfo(infoClips[k], infos[k], after, k);
    }
    if (shoutClip != null) {
      shoutClip.setProgress(frames < 6 ? 0.2 : shout[2]);
    }
    if (only >= 0 && shoutClip != null && shoutClip.dovView != undefined) {
      shoutClip.dovView._visible = false;
    }
    // The sheet shows a flash: Mirmulnir's health bar (TrueHUD's flashAV on a refused cost) and a refused shout
    if (scene == "sheet" && frames == 42) {
      bossClips[0].flashAV(24, true);
      if (shoutClip != null) {
        shoutClip.playFlash(true);
      }
    }
    if (frames == 49) {
      readBack();
      if (scene == "perf") {
        perf();
      }
    }
    if (frames == 50) {
      flash.external.ExternalInterface.call("dovTrace", "ready");
    }
  };
};
loader.addListener(listener);
loader.loadClip(file, holder);
