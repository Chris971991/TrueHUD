// Offline stage for TrueHUD's boss bar, floating info bars and standalone shout indicator in Dovakarn's look
// (swf/ffdec/BUILD.md step 7). Loads a TrueHUD_Widgets.swf beside it (FlashVar "widgets"), places the widgets as
// TrueHUD.dll does (the boss bar at its anchor, the shout indicator at the boss bar's end at 50%), feeds them the DLL's
// calls each frame (loadConfig, updateData with the 19th value, updateSpecial, setProgress, playFlash), drops health part
// way through so the trail shows (the phantom held 30 s here), and says "ready" through ExternalInterface "dovTrace".
// FlashVars: scene = "sheet" (every state) or "scene" (one fight as it stands in the game); scale = _root.dovLootScale.
var file = _root.widgets != undefined ? String(_root.widgets) : "TrueHUD_Widgets.swf";
if (_root.scale != undefined) {
  _root.dovLootScale = Number(_root.scale);
}
var scene = _root.scene != undefined ? String(_root.scene) : "sheet";
var holder = this.createEmptyMovieClip("holder", 1);
var loader = new MovieClipLoader();
var listener = new Object();
var COLOURS = [0xDF2020, 0xCBCBCB, 0x4D0F0F, 0x5F0000, 0xDF2020,
  0x284BD7, 0xCBCBCB, 0x0E1A4D, 0x5F0000, 0x284BD7,
  0x007E00, 0xCBCBCB, 0x004D00, 0x5F0000, 0x007E00,
  0xFFA600, 0xCBCBCB, 0x805300, 0x5F0000, 0xFFA600];
// boss: name, x, y, health from, health to, magicka %, stamina %, pools, special % (-1 none)
// info: name, x, y, targetType, health from, health to, magicka %, stamina %, pools
var bosses;
var infos;
var shout;
if (scene == "scene") {
  bosses = [["Mirmulnir", 640, 57.6, 1, 0.46, 0.55, 0.62, 3, -1]];
  infos = [["a", 520, 330, 0, 1, 0.64, 0.8, 0.45, 3], ["b", 700, 300, 1, 1, 0.3, 1, 0.7, 2], ["c", 830, 365, 3, 1, 1, 1, 1, 3]];
  shout = [640 + 200 + 50, 57.6, 0.55];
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
  var a = [1, true, false, true, true, 2, 1, 1, true, 1, 0, 0, 30, 60, 100, 400, 100].concat(COLOURS);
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
function feedInfo(w, c, after) {
  var h = after ? c[5] : c[4];
  var state = (after && c[0] == "killed") ? 4 : 0;
  w.updateData(c[3], 0, 0, state, c[0], 10, 0xCBCBCB, 0xCBCBCB, 2, 100, 100 * h, h, 100, 100 * c[6], c[6], 100, 100 * c[7], c[7], c[8]);
}
listener.onLoadInit = function(t) {
  var i;
  for (i = 0; i < bosses.length; i++) {
    var b = holder.attachMovie("TrueHUD_BossBar", "boss" + i, 10 + i);
    b._x = bosses[i][1];
    b._y = bosses[i][2];
    bossConfig(b);
    bossClips.push(b);
  }
  for (i = 0; i < infos.length; i++) {
    var f = holder.attachMovie("TrueHUD_InfoBar", "info" + i, 30 + i);
    f._x = infos[i][1];
    f._y = infos[i][2];
    infoConfig(f);
    infoClips.push(f);
  }
  shoutClip = holder.attachMovie("TrueHUD_ShoutIndicator", "TrueHUD_ShoutIndicator", 60);
  shoutClip._x = shout[0];
  shoutClip._y = shout[1];
  shoutClip._xscale = 50;
  shoutClip._yscale = 50;
  shoutClip.loadConfig(100);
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
    }
    for (var k = 0; k < infoClips.length; k++) {
      feedInfo(infoClips[k], infos[k], after);
    }
    shoutClip.setProgress(frames < 6 ? 0.2 : shout[2]);
    // The sheet shows a flash: Mirmulnir's health bar (TrueHUD's flashAV on a refused cost) and a refused shout
    if (scene != "scene" && frames == 42) {
      bossClips[0].flashAV(24, true);
      shoutClip.playFlash(true);
    }
    if (frames == 49) {
      // What the DLL and the name plates rely on: uDisplayedResources (dovLines), the lift (Bars._y: 0, -6, -9) and where
      // the drawn bar's top edge and lowest line end, in TrueHUD units from the anchor
      for (var m = 0; m < infoClips.length; m++) {
        var w = infoClips[m];
        var bottom = w.dovView._y + (w.dovHealth._y + 5) * w.dovK;
        if (w.dovPanel._visible) {
          bottom = w.dovView._y + (w.dovPanel._y + w.dovL2) * w.dovK;
        }
        flash.external.ExternalInterface.call("dovTrace", infos[m][0] + "|lines=" + w.uDisplayedResources + "|lift=" + Math.round(w.Bars._y * 100) / 100 +
          "|top=" + Math.round((w.dovView._y - 5 * w.dovK) * 100) / 100 + "|bottom=" + Math.round(bottom * 100) / 100 + "|alpha=" + Math.round(w._alpha));
      }
      for (var n = 0; n < bossClips.length; n++) {
        var bb = bossClips[n];
        flash.external.ExternalInterface.call("dovTrace", bosses[n][0].substr(0, 12) + "|lines=" + bb.uDisplayedResources + "|special=" + bb.bDisplayedSpecial +
          "|name=" + bb.dovName.text + "|size=" + bb.dovNameSize + "|halfOuter=" + Math.round(bb.dovHalfOuter * 100) / 100);
      }
    }
    if (frames == 50) {
      flash.external.ExternalInterface.call("dovTrace", "ready");
    }
  };
};
loader.addListener(listener);
loader.loadClip(file, holder);
