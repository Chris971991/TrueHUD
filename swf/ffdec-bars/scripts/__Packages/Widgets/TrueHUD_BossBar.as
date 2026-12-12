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
   // 0). The DLL places them at fBossBarAnchorY and fMultipleBossBarsOffset apart; every boss bar's view moves by one
   // shift so the first one's name stands DOV_COMPASS_GAP HUD units under the compass's foot, wherever the screen and the
   // UI Scale put it: the HUD Menu says that foot (_root.dovCompassFoot, stage units, handed over by Dovakarn's client,
   // nativeHud.ts); without it the HUD Menu's own place on a 16:9 or wider screen (its band's middle 36 stage units
   // down, the shout meter's foot 21 HUD units under it). The lowest foot of the boss bars on screen goes back the
   // same way (_root.dovBossFoot, stage units, -1 for none): the HUD Menu's quest and skill notes and the HUD's toast
   // stand under it. DOV_TOP: the name's box above the bar's middle (46.7 with a special bar); DOV_FOOT: the lower
   // lines' foot with their halo under it (TrueHUD_InfoBarBase.dovDraw, BUILD.md step 7)
   static var DOV_COMPASS_GAP = 4;
   static var DOV_TOP = 36.7;
   static var DOV_SPECIAL_LIFT = 10;
   static var DOV_FOOT = 23;
   static var DOV_COMPASS_MID = 36;
   static var DOV_COMPASS_FOOT = 21;
   static var dovShift = 0;
   // Dovakarn: a boss's effect icons stand in a row under its lower lines (Chris 12/12/2026), drawn by Dovakarn's client, not here.
   // The client says who has one and how tall it is (_root.dovBossRows: "<stage units>|<form id, hex>|..."); every bar below such a bar
   // moves down by it (dovPush). Where a bar's row goes is its dovRowY, which the DLL sends out with the actor it put in dovId
   // (TrueHUDMenu::UpdateDrawnLines, _root.dovBossBars)
   var dovId;
   var dovPush;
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
   // Dovakarn: each frame, hidden or not, after TrueHUD's values reached the view: the first listed boss bar works out the
   // stack's shift and foot, and every boss bar's view takes the shift (written only when it changes)
   function dovTick()
   {
      super.dovTick();
      var _loc2_ = Widgets.TrueHUD_InfoBarBase.dovBosses;
      if(_loc2_[0] == this)
      {
         this.dovStack(_loc2_);
      }
      var _loc3_ = Widgets.TrueHUD_BossBar.dovShift;
      if(this.dovPush > 0)
      {
         _loc3_ += this.dovPush;
      }
      if(this.dovView != undefined && this.dovView._y != _loc3_)
      {
         this.dovView._y = _loc3_;
      }
   }
   function dovStack(a_list)
   {
      var _loc8_ = this.dovScale();
      var _loc5_ = Number(_root.dovCompassFoot);
      if(isNaN(_loc5_) || _loc5_ <= 0 || _loc5_ > 360)
      {
         var _loc9_ = Number(_root.dovLootScale);
         if(isNaN(_loc9_) || _loc9_ < 0.2 || _loc9_ > 4)
         {
            _loc9_ = Widgets.TrueHUD_InfoBarBase.DOV_UNIT;
         }
         _loc5_ = Widgets.TrueHUD_BossBar.DOV_COMPASS_MID + Widgets.TrueHUD_BossBar.DOV_COMPASS_FOOT * _loc9_;
      }
      var _loc6_ = undefined;
      var _loc7_ = 0;
      var _loc2_;
      var _loc3_;
      _loc3_ = 0;
      while(_loc3_ < a_list.length)
      {
         _loc2_ = a_list[_loc3_];
         if(_loc2_._parent != undefined)
         {
            if(_loc6_ == undefined || _loc2_._y < _loc6_)
            {
               _loc6_ = _loc2_._y;
            }
            if(_loc2_.dovC.st > _loc7_)
            {
               _loc7_ = _loc2_.dovC.st;
            }
         }
         _loc3_ = _loc3_ + 1;
      }
      if(_loc6_ == undefined)
      {
         return undefined;
      }
      var _loc10_ = Widgets.TrueHUD_BossBar.DOV_TOP + _loc7_ * Widgets.TrueHUD_BossBar.DOV_SPECIAL_LIFT;
      var _loc11_ = Math.round((_loc5_ + (Widgets.TrueHUD_BossBar.DOV_COMPASS_GAP + _loc10_) * _loc8_ - _loc6_) * 100) / 100;
      Widgets.TrueHUD_BossBar.dovShift = _loc11_;
      var _loc4_ = -1;
      var _loc12_ = _root.dovBossRows != undefined ? String(_root.dovBossRows) : "";
      var _loc13_ = _loc12_ != "" ? parseFloat(_loc12_) : 0;
      if(isNaN(_loc13_) || _loc13_ < 0 || _loc13_ > 100)
      {
         _loc13_ = 0;
      }
      _loc12_ += "|";
      var _loc14_;
      var _loc15_;
      _loc3_ = 0;
      while(_loc3_ < a_list.length)
      {
         _loc2_ = a_list[_loc3_];
         _loc14_ = 0;
         if(_loc13_ > 0)
         {
            _loc15_ = 0;
            while(_loc15_ < a_list.length)
            {
               if(a_list[_loc15_]._parent != undefined && a_list[_loc15_]._y < _loc2_._y && a_list[_loc15_].dovHasRow(_loc12_))
               {
                  _loc14_ += _loc13_;
               }
               _loc15_ = _loc15_ + 1;
            }
         }
         _loc2_.dovPush = _loc14_;
         _loc2_.dovRowY = Math.round((_loc2_._y + _loc11_ + _loc14_ + Widgets.TrueHUD_BossBar.DOV_FOOT * _loc8_) * 100) / 100;
         if(_loc2_._parent != undefined && _loc2_._visible && _loc2_._alpha > 0)
         {
            _loc4_ = Math.max(_loc4_,_loc2_.dovRowY + (_loc13_ > 0 && _loc2_.dovHasRow(_loc12_) ? _loc13_ : 0));
         }
         _loc3_ = _loc3_ + 1;
      }
      _loc4_ = Math.round(_loc4_ * 100) / 100;
      if(_root.dovBossFoot != _loc4_)
      {
         _root.dovBossFoot = _loc4_;
      }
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
