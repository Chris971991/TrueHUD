import com.greensock.TimelineLite;
import com.greensock.easing.*;

class Widgets.TrueHUD_ShoutIndicator extends MovieClip
{
	public var Glow: MovieClip;
	public var GlowRing: MovieClip;
	public var InitialRing: MovieClip;
	public var OutlineFlash: MovieClip;
	public var FrameFlash: MovieClip;

	var progressTimeline: TimelineLite;
	var cooldownStartTimeline: TimelineLite;
	var cooldownCompleteFlashTimeline: TimelineLite;
	var flashTimeline: TimelineLite;
	var fadeOutTimeline: TimelineLite;

	var fOpacity: Number;

	var bStandalone = false;
	var bInitialized = false;

	// Dovakarn (swf/ffdec/BUILD.md step 7)
   var dovView;
   var dovFill;
   var dovFillMask;
   var dovEdge;
   var dovEdgeKey = "";
   var dovReadyAt = 0;
   var dovRefusedAt = 0;
   var dovOn;
   var dovK;
   var dovX;
   var dovY;
   var dovA;
   var dovFillT;
   static var DOV_S = 24;

	public function TrueHUD_ShoutIndicator() 
	{
		// constructor code
		this.stop();
		
		progressTimeline = new TimelineLite({paused:true});
		cooldownStartTimeline = new TimelineLite({paused:true});
		cooldownCompleteFlashTimeline = new TimelineLite({paused:true});
		flashTimeline = new TimelineLite({paused:true});
	}

	public function init()
	{
		Glow._visible = false;
		Glow.Background._xscale = 0;
		Glow.Background._yscale = 0;
		Glow.Mask._xscale = 15
		Glow.Mask._yscale = 15;
		GlowRing._xscale = 15;
		GlowRing._yscale = 15;
		InitialRing._xscale = 0;
		InitialRing._yscale = 0;
		OutlineFlash._alpha = 0;
		FrameFlash._alpha = 0;

		progressTimeline.clear();

		progressTimeline.set(Glow.Mask, {_xscale:15, _yscale:15}, 0);
		progressTimeline.set(GlowRing, {_xscale:15, _yscale:15}, 0);
		progressTimeline.set(FrameFlash, {_alpha:0}, 0);
		progressTimeline.to(Glow.Mask, 80, {_xscale:75, _yscale:75}, 0);
		progressTimeline.to(Glow.Mask, 20, {_xscale:100, _yscale:100}, 80);
		progressTimeline.to(GlowRing, 80, {_xscale:75, _yscale:75}, 0);
		progressTimeline.to(GlowRing, 20, {_xscale:100, _yscale:100}, 80);
		progressTimeline.to(FrameFlash, 20, {_alpha:100}, 80);

		progressTimeline.set(Glow.Mask, {_xscale:15, _yscale:15}, 100);
		progressTimeline.set(GlowRing, {_xscale:15, _yscale:15}, 100);
		progressTimeline.set(GlowRing, {_xscale:15, _yscale:15}, 100);
		progressTimeline.set(FrameFlash, {_alpha:0}, 100);
		progressTimeline.set(Glow, {_visible:false}, 100);

		progressTimeline.eventCallback("onStart", playCooldownStart, null, this);
		progressTimeline.eventCallback("onComplete", playCooldownFinishedFlash, null, this);
		progressTimeline.progress(1, true);


		cooldownStartTimeline.clear();
		cooldownStartTimeline.set(Glow, {_visible:true}, 0);
		cooldownStartTimeline.set(Glow.Background, {_xscale:0, _yscale:0}, 0);
		cooldownStartTimeline.set(InitialRing, {_xscale:0, _yscale:0}, 0);
		cooldownStartTimeline.to(Glow.Background, 0.5, {_xscale:100, _yscale:100}, 0);
		cooldownStartTimeline.to(InitialRing, 0.5, {_xscale:100, _yscale:100}, 0);
		cooldownStartTimeline.to(InitialRing, 0.25, {_xscale:150, _yscale:150}, 0.5);
		cooldownStartTimeline.set(InitialRing, {_xscale:0, _yscale:0}, 0.75);
		cooldownStartTimeline.set(Glow, {_visible:false}, 0.75);

		cooldownCompleteFlashTimeline.clear();
		cooldownCompleteFlashTimeline.set(Glow, {_visible:false}, 0);
		cooldownCompleteFlashTimeline.set(OutlineFlash, {_alpha:0}, 0);
		cooldownCompleteFlashTimeline.set(FrameFlash, {_alpha:100}, 0);
		cooldownCompleteFlashTimeline.to(OutlineFlash, 0.25, {_alpha:100}, 0);
		cooldownCompleteFlashTimeline.to(OutlineFlash, 0.5, {_alpha:0}, 0.25);
		cooldownCompleteFlashTimeline.to(FrameFlash, 0.5, {_alpha:0}, 0.25);

		flashTimeline.clear();
		flashTimeline.set(FrameFlash, {_alpha:0}, 0);
		flashTimeline.to(FrameFlash, 0.30, {_alpha:100}, 0);
		flashTimeline.to(FrameFlash, 0.30, {_alpha:0}, 0.30);
		flashTimeline.to(FrameFlash, 0.30, {_alpha:100}, 0.60);
		flashTimeline.to(FrameFlash, 0.30, {_alpha:0}, 0.90);

		if (bStandalone)
		{
			this._alpha = 0;

			if (fadeOutTimeline == undefined)
			{
				fadeOutTimeline = new TimelineLite({paused:true});
			}

			fadeOutTimeline.clear();
			fadeOutTimeline.set(this, {_alpha: fOpacity}, 0);
			fadeOutTimeline.to(this, 1, {_alpha: 0}, 3);

			dovBuild();
		}

		//bInitialized = true;
	}

	// only called in the standalone bossbar variant
	public function loadConfig(a_fOpacity: Number)
	{
		fOpacity = a_fOpacity;

		bStandalone = true;

		// delay init till everything's ready
		this.onEnterFrame = function(): Void {
			init();
			delete this.onEnterFrame;
		}
	}

	public function cleanUp()
	{
		dovDispose();
		progressTimeline.eventCallback("onStart", null);
		progressTimeline.eventCallback("onComplete", null);
		progressTimeline.clear();
		progressTimeline.kill();
		progressTimeline = null;

		cooldownStartTimeline.clear();
		cooldownStartTimeline.kill();
		cooldownStartTimeline = null;

		cooldownCompleteFlashTimeline.clear();
		cooldownCompleteFlashTimeline.kill();
		cooldownCompleteFlashTimeline = null;

		flashTimeline.clear();
		flashTimeline.kill();
		flashTimeline = null;

		if (bStandalone)
		{
			fadeOutTimeline.clear();
			fadeOutTimeline.kill();
			fadeOutTimeline = null;
		}
	}

	public function setProgress(a_progress: Number)
	{
		if (bInitialized == false)
		{
			progressTimeline.progress(a_progress, true);
			if (a_progress != 1)
			{
				playCooldownStart();
			}
			bInitialized = true;
		}
		progressTimeline.progress(a_progress);

		if (bStandalone && a_progress < 1)
		{
			fadeOutTimeline.restart();
		}
	}

	public function playCooldownStart()
	{
		cooldownStartTimeline.restart();
	}

	public function playCooldownFinishedFlash()
	{
		cooldownCompleteFlashTimeline.restart();
		dovReadyAt = getTimer();
	}

	public function playFlash(a_bLong: Boolean)
	{
		flashTimeline.restart();
		dovRefusedAt = getTimer();
	}

   // Dovakarn: the shout's recovery while the boss bar holds the compass's place, in the look of Dovakarn's HUD (swf/ffdec/
   // BUILD.md step 7): a turned square on a soft night (the compass's mark) that fills with gold from the bottom as the
   // voice comes back, its edge gold-bright for a moment when it is ready and ember when a shout is refused. TrueHUD's own
   // clips keep their timelines but are not drawn (this widget is hidden); dovShoutView stands beside it in the same
   // container, at the boss bar's right end past its turned square, and follows its position and fade every frame
   function dovBuild()
   {
      this._visible = false;
      if(this.dovView != undefined)
      {
         return undefined;
      }
      var _loc3_ = this._parent.createEmptyMovieClip("dovShoutView",1048000);
      this.dovView = _loc3_;
      var _loc4_ = Widgets.TrueHUD_ShoutIndicator.DOV_S;
      var _loc2_ = _loc3_.createEmptyMovieClip("ground",1);
      var _loc5_ = _loc4_ * 1.7;
      _loc2_.beginGradientFill("radial",[0x0A0E13,0x0A0E13],[60,0],[0,255],{matrixType:"box",x:(- _loc5_) / 2,y:(- _loc5_) / 2,w:_loc5_,h:_loc5_,r:0});
      _loc2_.moveTo((- _loc5_) / 2,(- _loc5_) / 2);
      _loc2_.lineTo(_loc5_ / 2,(- _loc5_) / 2);
      _loc2_.lineTo(_loc5_ / 2,_loc5_ / 2);
      _loc2_.lineTo((- _loc5_) / 2,_loc5_ / 2);
      _loc2_.lineTo((- _loc5_) / 2,(- _loc5_) / 2);
      _loc2_.endFill();
      this.dovDiamond(_loc2_,_loc4_,0x0A0E13,90);
      this.dovFill = _loc3_.createEmptyMovieClip("fill",2);
      this.dovDiamond(this.dovFill,_loc4_ - 5,0xD9B25F,100);
      this.dovFillMask = _loc3_.createEmptyMovieClip("fillMask",3);
      this.dovFillMask.beginFill(0,100);
      this.dovFillMask.moveTo((- _loc4_) / 2,0);
      this.dovFillMask.lineTo(_loc4_ / 2,0);
      this.dovFillMask.lineTo(_loc4_ / 2,- _loc4_);
      this.dovFillMask.lineTo((- _loc4_) / 2,- _loc4_);
      this.dovFillMask.lineTo((- _loc4_) / 2,0);
      this.dovFillMask.endFill();
      this.dovFillMask._y = _loc4_ / 2;
      this.dovFill.setMask(this.dovFillMask);
      this.dovEdge = _loc3_.createEmptyMovieClip("edge",4);
      this.dovEdgeKey = "";
      var self = this;
      _loc3_.onEnterFrame = function()
      {
         if(self._parent == undefined || self.dovTick == undefined)
         {
            delete this.onEnterFrame;
            this.removeMovieClip();
            return undefined;
         }
         self.dovTick();
      };
      this.dovTick();
   }
   function dovDispose()
   {
      if(this.dovView != undefined)
      {
         delete this.dovView.onEnterFrame;
         this.dovView.removeMovieClip();
         this.dovView = undefined;
      }
   }
   function dovDiamond(a_mc, a_s, a_rgb, a_alpha)
   {
      var _loc1_ = a_s / 2;
      a_mc.beginFill(a_rgb,a_alpha);
      a_mc.moveTo(0,- _loc1_);
      a_mc.lineTo(_loc1_,0);
      a_mc.lineTo(0,_loc1_);
      a_mc.lineTo(- _loc1_,0);
      a_mc.lineTo(0,- _loc1_);
      a_mc.endFill();
   }
   // The boss bar to stand beside: the nearest one in TrueHUD_InfoBarBase.dovBosses (the boss bars on screen, at most
   // uBossBarMaxCount), never a walk over the widgets' container
   function dovNearestBoss()
   {
      var _loc5_ = _global.Widgets.TrueHUD_InfoBarBase.dovBosses;
      var _loc4_ = undefined;
      var _loc6_ = 0;
      var _loc3_ = 0;
      while(_loc3_ < _loc5_.length)
      {
         var _loc2_ = _loc5_[_loc3_];
         if(_loc2_._parent != undefined && _loc2_.dovHalfOuter > 0)
         {
            var _loc7_ = Math.abs(_loc2_._y - this._y);
            if(_loc4_ == undefined || _loc7_ < _loc6_)
            {
               _loc4_ = _loc2_;
               _loc6_ = _loc7_;
            }
         }
         _loc3_ = _loc3_ + 1;
      }
      return _loc4_;
   }
   function dovTick()
   {
      var _loc3_ = this.dovView;
      var _loc13_ = this._alpha;
      if(_loc13_ <= 0.5)
      {
         if(this.dovOn != false)
         {
            this.dovOn = false;
            _loc3_._visible = false;
         }
         return undefined;
      }
      var _loc4_ = this.dovNearestBoss();
      var _loc8_;
      var _loc14_;
      var _loc15_;
      if(_loc4_ != undefined)
      {
         _loc8_ = _loc4_.dovK;
         _loc14_ = _loc4_._x + _loc4_.dovHalfOuter + (Widgets.TrueHUD_ShoutIndicator.DOV_S / 2 + 12) * _loc8_;
         _loc15_ = _loc4_._y;
      }
      else
      {
         _loc8_ = Number(_root.dovLootScale);
         if(isNaN(_loc8_) || _loc8_ < 0.2 || _loc8_ > 4)
         {
            _loc8_ = 0.72;
         }
         _loc14_ = this._x;
         _loc15_ = this._y;
      }
      if(_loc8_ != this.dovK)
      {
         this.dovK = _loc8_;
         _loc3_._xscale = _loc8_ * 100;
         _loc3_._yscale = _loc8_ * 100;
      }
      if(_loc14_ != this.dovX)
      {
         this.dovX = _loc14_;
         _loc3_._x = _loc14_;
      }
      if(_loc15_ != this.dovY)
      {
         this.dovY = _loc15_;
         _loc3_._y = _loc15_;
      }
      if(_loc13_ != this.dovA)
      {
         this.dovA = _loc13_;
         _loc3_._alpha = _loc13_;
      }
      if(this.dovOn != true)
      {
         this.dovOn = true;
         _loc3_._visible = true;
      }
      var _loc6_ = Number(this.progressTimeline.progress());
      if(isNaN(_loc6_))
      {
         _loc6_ = 1;
      }
      _loc6_ = Math.max(0,Math.min(1,_loc6_));
      if(_loc6_ != this.dovFillT)
      {
         this.dovFillT = _loc6_;
         this.dovFillMask._yscale = _loc6_ * 100;
      }
      var _loc7_ = getTimer();
      var _loc11_ = "rest";
      var _loc12_ = 100;
      if(this.dovRefusedAt > 0 && _loc7_ - this.dovRefusedAt < 1200)
      {
         _loc11_ = "refused";
         _loc12_ = Math.round(100 * Math.abs(Math.sin((_loc7_ - this.dovRefusedAt) / 1200 * 2 * 3.141592653589793)));
      }
      else if(this.dovReadyAt > 0 && _loc7_ - this.dovReadyAt < 750)
      {
         _loc11_ = "ready";
         _loc12_ = Math.round(100 * (1 - (_loc7_ - this.dovReadyAt) / 750));
      }
      else if(_loc6_ >= 1)
      {
         _loc11_ = "full";
      }
      if(_loc11_ != this.dovEdgeKey)
      {
         this.dovEdgeKey = _loc11_;
         this.dovDrawEdge(_loc11_);
      }
      if(_loc11_ == "refused" || _loc11_ == "ready")
      {
         this.dovEdge.glow._alpha = _loc12_;
      }
   }
   function dovDrawEdge(a_key)
   {
      var _loc2_ = this.dovEdge;
      _loc2_.clear();
      var _loc4_ = Widgets.TrueHUD_ShoutIndicator.DOV_S;
      var _loc3_ = a_key != "refused" ? (a_key != "ready" ? (a_key != "full" ? 0x9C8757 : 0xD9B25F) : 0xFFDF85) : 0xF0624F;
      _loc2_.lineStyle(1.2,_loc3_,100,true,"normal","square","miter");
      _loc2_.moveTo(0,(- _loc4_) / 2);
      _loc2_.lineTo(_loc4_ / 2,0);
      _loc2_.lineTo(0,_loc4_ / 2);
      _loc2_.lineTo((- _loc4_) / 2,0);
      _loc2_.lineTo(0,(- _loc4_) / 2);
      _loc2_.lineStyle();
      var _loc5_ = _loc2_.createEmptyMovieClip("glow",1);
      if(a_key == "refused" || a_key == "ready")
      {
         _loc5_.lineStyle(3,_loc3_,45,true,"normal","square","miter");
         _loc5_.moveTo(0,(- _loc4_) / 2 - 3);
         _loc5_.lineTo(_loc4_ / 2 + 3,0);
         _loc5_.lineTo(0,_loc4_ / 2 + 3);
         _loc5_.lineTo((- _loc4_) / 2 - 3,0);
         _loc5_.lineTo(0,(- _loc4_) / 2 - 3);
         _loc5_.lineStyle();
      }
   }
}
