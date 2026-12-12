class Widgets.TrueHUD_BossBar extends Widgets.TrueHUD_InfoBarBase
{
   var Bars;
   var DamageCounter;
   var Indicator;
   var IndicatorMask;
   var TargetName;
   var bDisplayDamageCounter;
   var bDisplayIndicator;
   var bDisplayPhantomBars;
   var bDisplaySpecialPhantomBar;
   var bDisplayedSpecial;
   var bHealthBarHasFlash;
   var bHealthBarHasShadow;
   var bHealthBarHasShapeMask;
   var bSpecialDefaultMode;
   var damageCounterY;
   var fCurrentResourceWidth;
   var fCurrentWidth;
   var fDamageCounterDuration;
   var fOpacity;
   var fPhantomDuration;
   var fResourceWidth;
   var fWidth;
   var healthXOffset;
   var killDelay;
   var nameY;
   var onEnterFrame;
   var resourcesXOffsetOne;
   var resourcesXOffsetTwo;
   var resourcesYBoth;
   var resourcesYNone;
   var resourcesYStamina;
   var specialNameOffset;
   var specialYHidden;
   var specialYShown;
   var toggleResources;
   var toggleSpecial;
   var uBarDirection;
   var uBossResourcesMode;
   var uBossSpecialMode;
   var uDamageCounterAlignment;
   var uDisplayedResources;
   var uHealthBackgroundColor;
   var uHealthColor;
   var uHealthFlashColor;
   var uHealthPenaltyColor;
   var uHealthPhantomColor;
   var uIndicatorMode;
   var uMagickaBackgroundColor;
   var uMagickaColor;
   var uMagickaFlashColor;
   var uMagickaPenaltyColor;
   var uMagickaPhantomColor;
   var uNameAlignment;
   var uResourceAlignment;
   var uSpecialBackgroundColor;
   var uSpecialColor;
   var uSpecialFlashColor;
   var uSpecialPenaltyColor;
   var uSpecialPhantomColor;
   var uStaminaBackgroundColor;
   var uStaminaColor;
   var uStaminaFlashColor;
   var uStaminaPenaltyColor;
   var uStaminaPhantomColor;
   var bDovBoss;
   var dovView;
   var dovC;
   var resourcesXOffset = 15;
   // Dovakarn: the boss bars stand under Dovakarn's compass, which stays on screen (Chris 28/11/2026: "can you not have
   // their health/details bar below the compass instead of replacing the compass?"; served [BossBars] uBossBarModifyHUD
   // 0). The DLL places them fMultipleBossBarsOffset apart, which only says their order here: this class stacks them itself
   // (Chris 13/12/2026, on three of them: "look how much room it takes up"): one alone in the middle at its full width; two or
   // more in two columns of narrower bars, an odd last one in the middle under them ("2 columns, but if there is a third enemy
   // its in the middle, 4th enemy then full 2 columns"). Each row takes the room of what it shows and no more. The first row's name stands DOV_COMPASS_GAP HUD units under the compass's foot, wherever the screen and the UI
   // Scale put it: the HUD Menu says that foot (_root.dovCompassFoot, stage units, handed over by Dovakarn's client,
   // nativeHud.ts); without it the HUD Menu's own place on a 16:9 or wider screen (its band's middle 36 stage units
   // down, the shout meter's foot 21 HUD units under it). The lowest foot of the boss bars on screen goes back the
   // same way (_root.dovBossFoot, stage units, -1 for none): the HUD Menu's quest and skill notes and the HUD's toast
   // stand under it. In HUD units from a bar's middle, DOV_TOP: the name's box above it (46.7 with a special bar); DOV_BARE: the
   // bar's own foot with its halo; DOV_LINES: the lower lines' foot with theirs, less what of them is out (dovReveal); DOV_FOOT:
   // the foot with both lines out; DOV_APART: clear room between a bar's foot and the next one's name
   static var DOV_COMPASS_GAP = 4;
   static var DOV_TOP = 36.7;
   static var DOV_SPECIAL_LIFT = 10;
   static var DOV_BARE = 8;
   static var DOV_LINES = 12;
   static var DOV_FOOT = 23;
   static var DOV_APART = 5;
   static var DOV_COMPASS_MID = 36;
   static var DOV_COMPASS_FOOT = 21;
   // In two columns the bars are DOV_SLIM of one's width and drawn at DOV_PAIR of its size, never under DOV_LEAST TrueHUD units a HUD
   // unit (a name still reads); Dovakarn's client draws their effect icons by the same share (plateFx.ts BOSS_PAIR). DOV_ENDS: a
   // bar's end mark past its end; DOV_BESIDE: clear room between the end marks of two columns. DOV_MIDDLE: the stage's middle, where
   // the DLL puts every boss bar. dovCrowd: the size share now, on its way to the one wanted
   static var DOV_SLIM = 0.6;
   static var DOV_PAIR = 0.8;
   static var DOV_LEAST = 0.45;
   static var DOV_ENDS = 19;
   static var DOV_BESIDE = 14;
   static var DOV_MIDDLE = 640;
   static var DOV_EASE_MS = 70;
   static var dovCrowd = 1;
   static var dovWhen = 0;
   // Dovakarn: a boss's effect icons stand in a row under its lower lines (Chris 12/12/2026), drawn by Dovakarn's client, not here.
   // The client says who has one and how tall it is (_root.dovBossRows: "<stage units>|<form id, hex>|..."); the bars below such a bar
   // stand under the row. Where a bar's row goes is its dovRowY, which the DLL sends out with the actor it put in dovId
   // (TrueHUDMenu::UpdateDrawnBosses, _root.dovBossBars), beside the clip's own _x: the column is the clip's place, not the view's.
   // dovAt, dovAcross: where the bar's middle stands now (stage units) and dovWide its width share, eased to their places;
   // dovIn: it was shown last frame (one that comes takes its place at once)
   var dovId;
   var dovAt;
   var dovAcross;
   var dovWide;
   var dovIn;
   var dovRowY;
   function TrueHUD_BossBar()
   {
      super();
      this.bDovBoss = true;
      this.bHealthBarHasShadow = true;
      this.bHealthBarHasShapeMask = true;
      this.bHealthBarHasFlash = true;
      this.healthXOffset = 6;
      this.killDelay = 4;
      this.nameY = -35;
      this.damageCounterY = 4;
      this.resourcesYNone = 5;
      this.resourcesYStamina = 11;
      this.resourcesYBoth = 14;
      this.specialYHidden = -6;
      this.specialYShown = -12;
      this.Bars.Resources._y = this.resourcesYNone;
      this.Bars.Special._y = this.specialYHidden;
      this.TargetName._alpha = 100;
   }
   function init()
   {
      super.init();
      // Dovakarn: TrueHUD's damage counter stays hidden (dovBuild); dovDamage draws it when bDisplayDamageCounter
      this.toggleResources(this.uBossResourcesMode);
      this.toggleSpecial(this.uBossSpecialMode);
      if(this.uNameAlignment == 1 && this.uResourceAlignment == 2 || this.uNameAlignment == 2 && this.uResourceAlignment == 1)
      {
         this.specialNameOffset = 0;
      }
      var _loc3_ = new TextFormat();
      switch(this.uNameAlignment)
      {
         case 0:
            _loc3_.align = "center";
            break;
         case 1:
            _loc3_.align = "left";
            break;
         case 2:
            _loc3_.align = "right";
      }
      // Dovakarn: no level or soul indicator (TrueHUD's dragon in a diamond); the bar's ends carry our turned squares
      this.toggleIndicator(false);
      this.TargetName.setTextFormat(_loc3_);
      this.TargetName.setNewTextFormat(_loc3_);
      this.setWidth(this.fWidth,this.fResourceWidth);
   }
   function loadConfig(a_uBossBarDirection, a_bDisplayBossPhantomBars, a_bDisplayBossSpecialPhantomBar, a_bDisplayBossDamageCounter, a_bDisplayBossIndicator, a_uBossDamageCounterAlignment, a_uBossResourcesMode, a_uBossSpecialMode, a_bBossSpecialDefaultMode, a_uBossResourceAlignment, a_uBossNameAlignment, a_uBossIndicatorMode, a_fBossPhantomDuration, a_fBossDamageCounterDuration, a_fBossBarOpacity, a_fBossBarWidth, a_fBossBarResourceWidth, a_uHealthColor, a_uHealthPhantomColor, a_uHealthBackgroundColor, a_uHealthPenaltyColor, a_uHealthFlashColor, a_uMagickaColor, a_uMagickaPhantomColor, a_uMagickaBackgroundColor, a_uMagickaPenaltyColor, a_uMagickaFlashColor, a_uStaminaColor, a_uStaminaPhantomColor, a_uStaminaBackgroundColor, a_uStaminaPenaltyColor, a_uStaminaFlashColor, a_uSpecialColor, a_uSpecialPhantomColor, a_uSpecialBackgroundColor, a_uSpecialPenaltyColor, a_uSpecialFlashColor)
   {
      this.uBarDirection = a_uBossBarDirection;
      this.bDisplayPhantomBars = a_bDisplayBossPhantomBars;
      this.bDisplaySpecialPhantomBar = a_bDisplayBossSpecialPhantomBar;
      this.bDisplayDamageCounter = a_bDisplayBossDamageCounter;
      this.bDisplayIndicator = a_bDisplayBossIndicator;
      this.uDamageCounterAlignment = a_uBossDamageCounterAlignment;
      this.uBossResourcesMode = a_uBossResourcesMode;
      this.uBossSpecialMode = a_uBossSpecialMode;
      this.bSpecialDefaultMode = a_bBossSpecialDefaultMode;
      this.uResourceAlignment = a_uBossResourceAlignment;
      this.uNameAlignment = a_uBossNameAlignment;
      this.uIndicatorMode = a_uBossIndicatorMode;
      this.fPhantomDuration = a_fBossPhantomDuration;
      this.fDamageCounterDuration = a_fBossDamageCounterDuration;
      this.fOpacity = a_fBossBarOpacity;
      this.fWidth = a_fBossBarWidth;
      this.fResourceWidth = a_fBossBarResourceWidth;
      this.uHealthColor = a_uHealthColor;
      this.uHealthPhantomColor = a_uHealthPhantomColor;
      this.uHealthBackgroundColor = a_uHealthBackgroundColor;
      this.uHealthPenaltyColor = a_uHealthPenaltyColor;
      this.uHealthFlashColor = a_uHealthFlashColor;
      this.uMagickaColor = a_uMagickaColor;
      this.uMagickaPhantomColor = a_uMagickaPhantomColor;
      this.uMagickaBackgroundColor = a_uMagickaBackgroundColor;
      this.uMagickaPenaltyColor = a_uMagickaPenaltyColor;
      this.uMagickaFlashColor = a_uMagickaFlashColor;
      this.uStaminaColor = a_uStaminaColor;
      this.uStaminaPhantomColor = a_uStaminaPhantomColor;
      this.uStaminaBackgroundColor = a_uStaminaBackgroundColor;
      this.uStaminaPenaltyColor = a_uStaminaPenaltyColor;
      this.uStaminaFlashColor = a_uStaminaFlashColor;
      this.uSpecialColor = a_uSpecialColor;
      this.uSpecialPhantomColor = a_uSpecialPhantomColor;
      this.uSpecialBackgroundColor = a_uSpecialBackgroundColor;
      this.uSpecialPenaltyColor = a_uSpecialPenaltyColor;
      this.uSpecialFlashColor = a_uSpecialFlashColor;
      this.onEnterFrame = function()
      {
         this.init();
         delete this.onEnterFrame;
      };
   }
   function toggleIndicator(a_enable)
   {
      super.toggleIndicator(a_enable);
      this.Indicator._visible = a_enable;
      this.Bars.HealthBar.Outline.Left._visible = !a_enable;
      this.Bars.HealthBar.Frame.Left._visible = !a_enable;
      if(a_enable)
      {
         this.Bars.setMask(this.IndicatorMask);
      }
      else
      {
         this.Bars.setMask(null);
      }
   }
   function calculateDamageCounterY()
   {
      if(this.uDamageCounterAlignment == 1 && this.uResourceAlignment == 1 || this.uDamageCounterAlignment == 2 && this.uResourceAlignment == 2)
      {
         return super.calculateDamageCounterY();
      }
      var _loc3_ = 0;
      switch(this.uDisplayedResources)
      {
         case 0:
            break;
         case 1:
            _loc3_ = this.resourcesXOffsetOne;
            break;
         case 2:
            _loc3_ = this.resourcesXOffsetTwo;
      }
      var _loc4_ = this.fCurrentWidth + this.healthXOffset;
      if(this.uResourceAlignment == 0)
      {
         if((_loc4_ - (this.fCurrentResourceWidth + _loc3_)) / 2 > this.DamageCounter.textWidth)
         {
            return this.damageCounterY;
         }
         return super.calculateDamageCounterY();
      }
      if(_loc4_ - (this.fCurrentResourceWidth + _loc3_) > this.DamageCounter.textWidth)
      {
         return this.damageCounterY;
      }
      return super.calculateDamageCounterY();
   }
   function calculateNameY()
   {
      if(this.uNameAlignment == 1 && this.uResourceAlignment == 1 || this.uNameAlignment == 2 && this.uResourceAlignment == 2)
      {
         return super.calculateNameY();
      }
      var _loc3_ = 0;
      if(this.bDisplayedSpecial)
      {
         _loc3_ = this.resourcesXOffsetOne;
      }
      if(this.uResourceAlignment == 0)
      {
         if((this.fCurrentWidth - (this.fCurrentResourceWidth + _loc3_)) / 2 > this.TargetName.textWidth)
         {
            return this.nameY;
         }
         return super.calculateNameY();
      }
      if(this.fCurrentWidth - (this.fCurrentResourceWidth + _loc3_) > this.TargetName.textWidth)
      {
         return this.nameY;
      }
      return super.calculateNameY();
   }
   function setWidth(a_width, a_resourceWidth)
   {
      super.setWidth(a_width,a_resourceWidth);
      this.TargetName._width = a_width;
      this.TargetName._x = (- a_width) / 2;
      this.Bars.ResourceMask._width = a_width;
      switch(this.uResourceAlignment)
      {
         case 0:
            this.Bars.Resources._x = 0;
            this.Bars.Special._x = 0;
            break;
         case 1:
            this.Bars.Resources._x = (- a_width) / 2 + a_resourceWidth / 2 + this.resourcesXOffset;
            this.Bars.Special._x = (- a_width) / 2 + a_resourceWidth / 2 + this.resourcesXOffset;
            break;
         case 2:
            this.Bars.Resources._x = a_width / 2 - a_resourceWidth / 2 - this.resourcesXOffset;
            this.Bars.Special._x = a_width / 2 - a_resourceWidth / 2 - this.resourcesXOffset;
      }
      var _loc5_ = - (a_width - 100) / 2;
      var _loc7_ = -50 + _loc5_;
      var _loc6_ = a_width + 100;
      var _loc8_ = _loc5_ - 104 + 0.32 * _loc6_;
      this.Indicator._x = _loc7_;
      this.IndicatorMask._width = _loc6_;
      this.IndicatorMask._x = _loc8_;
   }
   // Dovakarn: each frame, hidden or not: the bar's width share onto TrueHUD's own (hidden) health bar, whose width the view is drawn
   // from; then, after TrueHUD's values reached the view, the first listed boss bar lays them all out, and every boss bar goes to
   // its place (written only when it changes)
   function dovTick()
   {
      var bar = this.Bars.HealthBar.Bar;
      var wide;
      if(this.dovWide != undefined && this.fWidth > 0)
      {
         wide = this.fWidth * this.dovWide;
         if(Math.abs(bar._xscale - wide) > 0.5)
         {
            bar._xscale = wide;
         }
      }
      super.dovTick();
      var list = Widgets.TrueHUD_InfoBarBase.dovBosses;
      if(list[0] == this)
      {
         this.dovStack(list);
      }
      if(this.dovView == undefined || this.dovAt == undefined)
      {
         return undefined;
      }
      if(Math.abs(this._x - this.dovAcross) > 0.06)
      {
         this._x = this.dovAcross;
      }
      var y = Math.round((this.dovAt - this._y) * 20) / 20;
      if(this.dovView._y != y)
      {
         this.dovView._y = y;
      }
      var size = Widgets.TrueHUD_BossBar.dovCrowd * 100;
      if(this.dovView.dovScaled != size)
      {
         this.dovView.dovScaled = size;
         this.dovView._xscale = size;
         this.dovView._yscale = size;
      }
   }
   function dovShows()
   {
      return this._parent != undefined && this._visible && this._alpha > 0;
   }
   function dovStack(a_list)
   {
      // The compass's foot
      var _loc5_ = Number(_root.dovCompassFoot);
      var _loc2_;
      if(isNaN(_loc5_) || _loc5_ <= 0 || _loc5_ > 360)
      {
         _loc2_ = Number(_root.dovLootScale);
         if(isNaN(_loc2_) || _loc2_ < 0.2 || _loc2_ > 4)
         {
            _loc2_ = Widgets.TrueHUD_InfoBarBase.DOV_UNIT;
         }
         _loc5_ = Widgets.TrueHUD_BossBar.DOV_COMPASS_MID + Widgets.TrueHUD_BossBar.DOV_COMPASS_FOOT * _loc2_;
      }
      // Those that show, in the DLL's order
      var shown = [];
      var i = 0;
      var at;
      var bar;
      while(i < a_list.length)
      {
         bar = a_list[i];
         if(bar._parent != undefined && bar.dovShows())
         {
            at = shown.length;
            while(at > 0 && shown[at - 1]._y > bar._y)
            {
               at = at - 1;
            }
            shown.splice(at,0,bar);
         }
         else
         {
            bar.dovIn = false;
         }
         i = i + 1;
      }
      var count = shown.length;
      if(count == 0)
      {
         if(_root.dovBossFoot != -1)
         {
            _root.dovBossFoot = -1;
         }
         return undefined;
      }
      // How far what moves gets this frame: all the way when none of them was on screen a moment ago
      var now = getTimer();
      var share = now - Widgets.TrueHUD_BossBar.dovWhen;
      Widgets.TrueHUD_BossBar.dovWhen = now;
      share = share >= 0 && share < 500 ? 1 - Math.exp((- share) / Widgets.TrueHUD_BossBar.DOV_EASE_MS) : 1;
      // The size and the width they share
      var k = this.dovScale();
      var size = count > 1 ? Widgets.TrueHUD_BossBar.DOV_PAIR : 1;
      size = Math.max(size,Math.min(1,Widgets.TrueHUD_BossBar.DOV_LEAST / k));
      Widgets.TrueHUD_BossBar.dovCrowd = this.dovToward(Widgets.TrueHUD_BossBar.dovCrowd,size,share,0.004);
      var wide = count > 1 ? Widgets.TrueHUD_BossBar.DOV_SLIM : 1;
      // (from the size they are going to, so the columns do not wander as it eases)
      var half = (this.fWidth * wide / (2 * Widgets.TrueHUD_InfoBarBase.DOV_UNIT) + Widgets.TrueHUD_BossBar.DOV_ENDS + Widgets.TrueHUD_BossBar.DOV_BESIDE / 2) * k * size;
      k = k * Widgets.TrueHUD_BossBar.dovCrowd;
      // Who has a row of icons, and how tall one is
      var rows = _root.dovBossRows != undefined ? String(_root.dovBossRows) : "";
      var tall = rows != "" ? parseFloat(rows) : 0;
      if(isNaN(tall) || tall < 0 || tall > 100)
      {
         tall = 0;
      }
      rows += "|";
      // Row by row: the two of a row stand on one line, and the next row under the longer of them. The foot told to the HUD Menu keeps
      // the room of both lower lines, so the notes under it stand still as the lines come and go
      var top = _loc5_ + Widgets.TrueHUD_BossBar.DOV_COMPASS_GAP * k;
      var foot = -1;
      var next;
      var lift;
      var place;
      var across;
      var lines;
      var icons;
      var j;
      var pair;
      i = 0;
      while(i < count)
      {
         pair = i + 1 < count ? 2 : 1;
         lift = 0;
         j = i;
         while(j < i + pair)
         {
            lift = Math.max(lift,shown[j].dovC.st > 0 ? shown[j].dovC.st : 0);
            j = j + 1;
         }
         place = top + (Widgets.TrueHUD_BossBar.DOV_TOP + lift * Widgets.TrueHUD_BossBar.DOV_SPECIAL_LIFT) * k;
         next = top;
         j = i;
         while(j < i + pair)
         {
            bar = shown[j];
            across = Widgets.TrueHUD_BossBar.DOV_MIDDLE + (pair == 1 ? 0 : (j == i ? - half : half));
            if(bar.dovIn)
            {
               bar.dovAt = this.dovToward(bar.dovAt,place,share,0.2);
               bar.dovAcross = this.dovToward(bar.dovAcross,across,share,0.2);
               bar.dovWide = this.dovToward(bar.dovWide,wide,share,0.01);
            }
            else
            {
               bar.dovIn = true;
               bar.dovAt = place;
               bar.dovAcross = across;
               bar.dovWide = wide;
            }
            lines = bar.dovReveal(bar.Bars.Resources._y);
            lines = lines > 0.05 ? lines : 0;
            lines = (Widgets.TrueHUD_BossBar.DOV_BARE + (Widgets.TrueHUD_BossBar.DOV_LINES - Widgets.TrueHUD_BossBar.DOV_BARE) * Math.min(1,lines / 6) + lines) * k;
            bar.dovRowY = Math.round((bar.dovAt + lines) * 100) / 100;
            icons = tall > 0 && bar.dovHasRow(rows) ? tall : 0;
            foot = Math.max(foot,place + Widgets.TrueHUD_BossBar.DOV_FOOT * k + icons);
            next = Math.max(next,place + lines + icons + Widgets.TrueHUD_BossBar.DOV_APART * k);
            j = j + 1;
         }
         top = next;
         i = i + pair;
      }
      foot = Math.round(foot * 100) / 100;
      if(_root.dovBossFoot != foot)
      {
         _root.dovBossFoot = foot;
      }
   }
   function dovToward(a_now, a_to, a_share, a_near)
   {
      var _loc1_ = a_now + (a_to - a_now) * a_share;
      return Math.abs(a_to - _loc1_) < a_near ? a_to : _loc1_;
   }
   function dovHasRow(a_rows)
   {
      return this.dovId != undefined && a_rows.indexOf("|" + this.dovId + "|") >= 0;
   }
   // The last boss bar gone: no foot (while others stay, the first of them says theirs next frame)
   function dovDispose()
   {
      super.dovDispose();
      if(Widgets.TrueHUD_InfoBarBase.dovBosses.length == 0)
      {
         _root.dovBossFoot = -1;
      }
   }
}
