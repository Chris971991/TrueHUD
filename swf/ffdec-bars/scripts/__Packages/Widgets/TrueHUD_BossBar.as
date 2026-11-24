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
   var resourcesXOffset = 15;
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
}
