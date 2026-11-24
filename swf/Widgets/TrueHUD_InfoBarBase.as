import com.greensock.TweenLite;
import com.greensock.TimelineLite;
import com.greensock.easing.*;

class Widgets.TrueHUD_InfoBarBase extends MovieClip
{
	public var Bars: MovieClip;
	public var TargetName: TextField;
	public var DamageCounter: TextField;
	public var Indicator: MovieClip;
	public var IndicatorMask: MovieClip;

	var showHideTimeline: TimelineLite;
	var toggleWidgetTimeline: TimelineLite;
	var targetKilledTimeline: TimelineLite;
	var damageTimeline: TimelineLite;	
	var resourcesTween: TweenLite;
	var specialTween: TweenLite;
	var nameYTween: TweenLite;
	// Lifting the bar by the resource bars shown under it (updateLiftY): on for the floating info bar, off for the boss bar
	var bLiftWithResources = false;
	var fDesiredLiftY = 0;
	var liftTweenBars: TweenLite;
	var liftTweenIndicator: TweenLite;
	var liftTweenIndicatorMask: TweenLite;
	var damageYTween: TweenLite;

	var targetType: Number;
	var widgetState: Number = 2; // hidden
	var depth: Number;
	var targetLevel: Number;
	var levelColor: Number;
	var outlineColor: Number;
	var soulType: Number;
	var maxHealth: Number = -1;
	var health: Number = -1;
	var healthPct: Number = -1;
	var maxMagicka: Number = -1;
	var magicka: Number = -1;
	var magickaPct: Number = -1;
	var maxStamina: Number = -1;
	var stamina: Number = -1;
	var staminaPct: Number = -1;
	var maxSpecial: Number = -1;
	var special: Number = -1;
	var specialPct: Number = -1;
	var damage: Number = 0;

	var bInitialized = false;

	var bHidden = false;
	var bReadyToRemove = false;
	
	var uResourcesMode = 0;
	var uSpecialMode = 0;
	var fCurrentWidth = 0;
	var fCurrentResourceWidth = 0;
	var uDisplayedResources = 0;
	var bDisplayedSpecial = false;
	var fDesiredNameY;
	var fDesiredDamageCounterY;
	var bMagickaChangedFromDefault = false;
	var bStaminaChangedFromDefault = false;
	var bSpecialChangedFromDefault = false;
	var bSpecialHitThreshold = false;
	
	var uBarDirection: Number;
	var bDisplayPhantomBars: Boolean = false;
	var bDisplaySpecialPhantomBar: Boolean = false;
	var bDisplayDamageCounter: Boolean = false;
	var bDisplayIndicator: Boolean = false;
	var uDamageCounterAlignment: Number;
	var bSpecialDefaultMode: Boolean;
	var uIndicatorMode: Number;
	var fPhantomDuration: Number;
	var fDamageCounterDuration: Number;
	var fOpacity: Number;
	var fWidth: Number;
	var fResourceWidth: Number;
	var uHealthColor: Number;
	var uHealthPhantomColor: Number;
	var uHealthBackgroundColor: Number;
	var uHealthPenaltyColor: Number;
	var uHealthFlashColor: Number;
	var uMagickaColor: Number;
	var uMagickaPhantomColor: Number;
	var uMagickaBackgroundColor: Number;
	var uMagickaPenaltyColor: Number;
	var uMagickaFlashColor: Number;
	var uStaminaColor: Number;
	var uStaminaPhantomColor: Number;
	var uStaminaBackgroundColor: Number;
	var uStaminaPenaltyColor: Number;
	var uStaminaFlashColor: Number;
	var uSpecialColor: Number;
	var uSpecialPhantomColor: Number;
	var uSpecialBackgroundColor: Number;
	var uSpecialPenaltyColor: Number;
	var uSpecialFlashColor: Number;
	
	var bHealthBarHasShadow = false;
	var bHealthBarHasShapeMask = false;
	var bHealthBarHasFlash = false;
	
	var magickaWidthOffset = 6;
	var	specialNameOffset = -6;
	var	resourcesYOffsetOne = 6;
	var	resourcesYOffsetTwo = 9;
	var resourcesXOffsetOne = 12; //17
	var resourcesXOffsetTwo = 18; //23

	var	resourcesFrameWidthOffset: Number;
	var	resourcesFrameOutlineWidthOffset: Number;
	var	specialFrameWidthOffset: Number;
	var	specialFrameOutlineWidthOffset: Number;
	var specialOutlineFlashWidthOffset: Number;
	var frameWidthOffset: Number;
	var outlineWidthOffset: Number;
	var healthXOffset = 0;
	var killDelay = 0;
	var nameY = 0;
	var damageCounterY = 0;
	var resourcesYNone = 0;
	var resourcesYStamina = 0;
	var resourcesYBoth = 0;

	// Dovakarn (item 44): the lower bars the actor really has, from the DLL (updateData's a_pools: 1 magicka + 2 stamina;
	// absent from an older DLL, then both). A pool the actor does not have never shows; one alone shows in the lower line
	// (bLowerIsMagicka: magicka's value and colours in the stamina bar), so the lift is one line's either way
	var uPools: Number = 3;
	var bLowerIsMagicka: Boolean = false;
	var bResourcesKilled: Boolean = false;
	var specialYHidden = 0;
	var specialYShown = 0;

	// Dovakarn (TrueHUD's bars in our HUD's look, swf/ffdec/BUILD.md step 7)
   var bDovBoss = false;
   var uNameAlignment;
   var uResourceAlignment;
   var dovView;
   var dovInner;
   var dovGround;
   var dovEnds;
   var dovHealth;
   var dovSpecial;
   var dovPanel;
   var dovPanelMask;
   var dovUpper;
   var dovLower;
   var dovName;
   var dovDamage;
   var dovDirty = true;
   var dovNameDirty = true;
   var dovDamageDirty = true;
   var dovC;
   var dovW = 0;
   var dovRW = 0;
   var dovK = 0.72;
   var dovPanelTop = 0;
   var dovL1 = 0;
   var dovL2 = 0;
   var dovGap = 0;
   var dovSpecialY = 0;
   var dovNameY = 0;
   var dovNameSize = 0;
   var dovNameMax = 0;
   var dovHalfOuter = 0;
   static var DOV_FONT = "Dov Sovngarde";
   static var DOV_UNIT = 0.72;
   static var DOV_FLOAT_H = 10;
   static var DOV_BOSS_H = 12;
   static var DOV_BOSS_OFFSET = 74;
   static var DOV_BOSS_REACH = 74;
   static var dovBosses = [];
   static var DOV_NIGHT = 0x0A0E13;
   static var DOV_WELL = 0x1B232D;
   static var DOV_GOLD_BORDER = 0x9C8757;
   static var DOV_GOLD = 0xD9B25F;
   static var DOV_GOLD_BRIGHT = 0xFFDF85;
   static var DOV_GOLD_INK = 0xF2DFAE;
   static var DOV_INK = 0xF0EEE7;
   static var DOV_HEALTH = 0xC8423C;
   static var DOV_MAGICKA = 0x4F7FD8;
   static var DOV_STAMINA = 0x4FA45F;
   static var DOV_AMBER = 0xE9B25A;
   static var DOV_TRUEHUD_SPECIAL = 0xFFA600;

	public function TrueHUD_InfoBarBase() 
	{
		// constructor code
		this.stop();
		
		showHideTimeline = new TimelineLite({paused:true});
		toggleWidgetTimeline = new TimelineLite({paused:true});
		targetKilledTimeline = new TimelineLite({paused:true});
		damageTimeline = new TimelineLite({paused:true});
		
		Indicator._visible = false;
		IndicatorMask._visible = false;

		TargetName._alpha = 0;
		DamageCounter._alpha = 0;

		resourcesFrameWidthOffset = Bars.Resources.Frame._width - 100;
		resourcesFrameOutlineWidthOffset = Bars.Resources.Outline._width - 100;
		specialFrameWidthOffset = Bars.Special.Frame._width - 100;
		specialFrameOutlineWidthOffset = Bars.Special.Outline._width - 100;
		specialOutlineFlashWidthOffset = Bars.Special.SpecialBar.Flash._width - 100;
		frameWidthOffset = Bars.HealthBar.Frame._width - 100;
		outlineWidthOffset = Bars.HealthBar.Outline._width - 100;	

		//Bars.Special.Flash._alpha = 0;
		//Bars.Special.Flash._y = 10;
		targetType = -1;
		fOpacity = 0;
		_alpha = 0;
	}

	public function init()
	{
		//TargetName._visible = bShowName;
		//Bars.PhantomBar._visible = bShowPhantom;
		//DamageCounter._visible = bDisplayDamageCounter;

		Bars.HealthBar.init(bDisplayPhantomBars, fPhantomDuration, uBarDirection, true, bHealthBarHasShadow, bHealthBarHasShapeMask, bHealthBarHasFlash, false);
		Bars.HealthBar.setColor(uHealthColor, uHealthPhantomColor, uHealthBackgroundColor, uHealthPenaltyColor, uHealthFlashColor);

		Bars.Resources.MagickaBar.init(bDisplayPhantomBars, fPhantomDuration, uBarDirection, false, false, true, false, false);
		Bars.Resources.MagickaBar.setColor(uMagickaColor, uMagickaPhantomColor, uMagickaBackgroundColor, uMagickaPenaltyColor, uMagickaFlashColor);

		Bars.Resources.StaminaBar.init(bDisplayPhantomBars, fPhantomDuration, uBarDirection, false, false, true, false, false);
		Bars.Resources.StaminaBar.setColor(uStaminaColor, uStaminaPhantomColor, uStaminaBackgroundColor, uStaminaPenaltyColor, uStaminaFlashColor);

		Bars.Special.SpecialBar.init(bDisplaySpecialPhantomBar, fPhantomDuration, uBarDirection, false, false, true, true, false);
		Bars.Special.SpecialBar.setColor(uSpecialColor, uSpecialPhantomColor, uSpecialBackgroundColor, uSpecialPenaltyColor, uSpecialFlashColor);

		switchIndicatorMode();

		showHideTimeline.clear();
		showHideTimeline.set(this, {_alpha:0}, 0);
		showHideTimeline.to(this, 0.25, {_alpha:fOpacity}, 0);
		showHideTimeline.eventCallback("onStart", setHidden, [false], this);
		showHideTimeline.eventCallback("onReverseComplete", setHidden, [true], this);

		toggleWidgetTimeline.clear();
		toggleWidgetTimeline.set(this, {_alpha:0}, 0);
		toggleWidgetTimeline.to(this, 0.25, {_alpha:fOpacity}, 0);
		toggleWidgetTimeline.eventCallback("onStart", setReadyToRemove, [false], this);
		toggleWidgetTimeline.eventCallback("onReverseComplete", setReadyToRemove, [true], this);

		targetKilledTimeline.clear();
		targetKilledTimeline.to(this, 0.25, {_alpha:0}, killDelay);
		targetKilledTimeline.call(setReadyToRemove, [true], this);

		damageTimeline.clear();
		damageTimeline.set(DamageCounter, {_alpha:100}, 0);
		damageTimeline.to(DamageCounter, 0, {_alpha:0}, fDamageCounterDuration);
		damageTimeline.eventCallback("onComplete", resetDamage, null, this);

		var format = new TextFormat();
		switch (uDamageCounterAlignment) 
		{
		case 0: // center
			format.align = "center";
			break;
		case 1: // left
			format.align = "left";
			break;
		case 2: // right
			format.align = "right";
			break;
		}

		DamageCounter.setTextFormat(format);
		DamageCounter.setNewTextFormat(format);

		bInitialized = true;
		dovBuild();
	}

	public function cleanUp()
	{
		dovDispose();
		Bars.HealthBar.cleanUp();
		Bars.Resources.MagickaBar.cleanUp();
		Bars.Resources.StaminaBar.cleanUp();
		Bars.Special.SpecialBar.cleanUp();

		showHideTimeline.eventCallback("onStart", null);
		showHideTimeline.eventCallback("onReverseComplete", null);
		showHideTimeline.clear();
		showHideTimeline.kill();
		showHideTimeline = null;

		toggleWidgetTimeline.eventCallback("onStart", null);
		toggleWidgetTimeline.eventCallback("onReverseComplete", null);
		toggleWidgetTimeline.clear();
		toggleWidgetTimeline.kill();
		toggleWidgetTimeline = null;

		targetKilledTimeline.clear();
		targetKilledTimeline.kill();
		targetKilledTimeline = null;

		damageTimeline.clear();
		damageTimeline.kill();
		damageTimeline = null;

		resourcesTween.kill();
		resourcesTween = null;

		specialTween.kill();
		specialTween = null;

		nameYTween.kill();
		nameYTween = null;

		damageYTween.kill();
		damageYTween = null;
	}

	public function setHidden(a_hidden: Boolean)
	{
		bHidden = a_hidden;
	}

	public function setReadyToRemove(a_readyToRemove: Boolean)
	{
		bReadyToRemove = a_readyToRemove;
	}

	public function toggleVisibility(a_show: Boolean)
	{
		if (a_show)
		{
			if (showHideTimeline.progress() == 1) {
				showHideTimeline.play(0);
			} else {
				showHideTimeline.play();
			}
		}
		else
		{
			if (showHideTimeline.progress() == 0) {
				showHideTimeline.reverse(0);
			} else {
				showHideTimeline.reverse();
			}
		}
	}

	public function toggleWidget(a_show: Boolean)
	{
		if (a_show)
		{
			if (toggleWidgetTimeline.progress() == 1) {
				toggleWidgetTimeline.play(0);
			} else {
				toggleWidgetTimeline.play();
			}
		}
		else
		{
			if (toggleWidgetTimeline.progress() == 0) {
				toggleWidgetTimeline.reverse(0);
			} else {
				toggleWidgetTimeline.reverse();
			}
		}
	}

	public function targetKilled()
	{
		bResourcesKilled = true;

		if (uDisplayedResources > 0)
		{
			moveResources(0);
		}

		if (bDisplayedSpecial)
		{
			moveSpecial(false);
		}

		targetKilledTimeline.play();
	}

	public function switchIndicatorMode()
	{
		switch(uIndicatorMode)
		{
		case 0: // soul icon
			Indicator.SoulIcon._visible = true;
			Indicator.LevelText._visible = false;
			Indicator.LevelIcon._visible = false;
			break;
		case 1: // level text
			Indicator.SoulIcon._visible = false;
			Indicator.LevelText._visible = true;
			Indicator.LevelIcon._visible = false;
			break;
		case 2: // square icon
			Indicator.SoulIcon._visible = false;
			Indicator.LevelText._visible = false;
			Indicator.LevelIcon._visible = true;
			break;
		}
	}

	public function toggleIndicator(a_enable: Boolean)
	{
		// Do nothing in base class
	}

	public function updateTargetType(a_newTargetType: Number)
	{
		targetType = a_newTargetType;
	}

	public function calculateDamageCounterY() : Number
	{
		switch (uDisplayedResources)
		{
		case 0: // none
			return damageCounterY + calculateLiftY();
			break;
		case 1: // stamina
			return damageCounterY + resourcesYOffsetOne + calculateLiftY();
			break;
		case 2: // both
			return damageCounterY + resourcesYOffsetTwo + calculateLiftY();
			break;
		}
	}

	public function calculateNameY() : Number
	{
		if (bDisplayedSpecial)
		{
			return nameY + specialNameOffset + calculateLiftY();
		}
		else
		{
			return nameY + calculateLiftY();
		}
	}

	// How far the whole bar moves up while resource bars show under the health bar: by exactly their height (the stamina
	// bar alone 6, magicka and stamina 9, the same offsets the damage counter moves down by), so the lowest bar shown keeps
	// the gap above the head that the health bar alone has
	public function calculateLiftY() : Number
	{
		if (!bLiftWithResources)
		{
			return 0;
		}
		switch (uDisplayedResources)
		{
		case 1: // stamina
			return -resourcesYOffsetOne;
		case 2: // both
			return -resourcesYOffsetTwo;
		}
		return 0;
	}

	public function updateLiftY()
	{
		var liftY = calculateLiftY();

		if (fDesiredLiftY != liftY)
		{
			fDesiredLiftY = liftY;
			liftTweenBars = TweenLite.to(Bars, 0.25, {_y:liftY, ease:Sine.easeIn});
			liftTweenIndicator = TweenLite.to(Indicator, 0.25, {_y:liftY, ease:Sine.easeIn});
			liftTweenIndicatorMask = TweenLite.to(IndicatorMask, 0.25, {_y:liftY, ease:Sine.easeIn});
		}
	}

	public function updateDamageY()
	{
		var damageCounterYWithOffset = calculateDamageCounterY();

		if (fDesiredDamageCounterY != damageCounterYWithOffset)
		{
			fDesiredDamageCounterY = damageCounterYWithOffset;
			damageYTween = TweenLite.to(DamageCounter, 0.1, {_y:damageCounterYWithOffset, ease:Sine.easeIn});
		}
	}

	public function updateNameY()
	{
		var nameYWithOffset = calculateNameY();

		if (fDesiredNameY != nameYWithOffset)
		{
			fDesiredNameY = nameYWithOffset;
			nameYTween = TweenLite.to(TargetName, 0.1, {_y:nameYWithOffset, ease:Sine.easeIn});
		}
	}

	public function moveResources(a_mode: Number)
	{
		switch (a_mode)
		{
		case 0: // none
			uDisplayedResources = 0;
			resourcesTween = TweenLite.to(Bars.Resources, 0.25, {_y: resourcesYNone, ease:Sine.easeIn}, 0);
			break;

		case 1: // stamina
			uDisplayedResources = 1;
			resourcesTween = TweenLite.to(Bars.Resources, 0.25, {_y: resourcesYStamina, ease:Sine.easeIn}, 0);
			break;

		case 2: // magicka and stamina
			uDisplayedResources = 2;
			resourcesTween = TweenLite.to(Bars.Resources, 0.25, {_y: resourcesYBoth, ease:Sine.easeIn}, 0);
			break;
		}

		updateLiftY();
		updateDamageY();
		updateNameY();
	}

	public function toggleResources(a_mode: Number)
	{
		if (a_mode == uResourcesMode)
		{
			return;
		}

		uResourcesMode = a_mode;

		applyResources();
	}

	// Dovakarn (item 44): which lower bars show, from the mode (0 never, 1 when changed from max, 2 always) and the pools the
	// actor has. Mode 1 keeps TrueHUD's rule (magicka changed shows both, stamina changed the stamina bar) for the bars it has.
	// Nothing after the target is killed
	public function applyResources()
	{
		var bHasMagicka: Boolean = (uPools & 1) != 0;
		var bHasStamina: Boolean = (uPools & 2) != 0;
		var bMagicka: Boolean = false;
		var bStamina: Boolean = false;

		if (!bResourcesKilled)
		{
			if (uResourcesMode == 1) // when changed from max
			{
				bMagicka = bHasMagicka && bMagickaChangedFromDefault;
				bStamina = bHasStamina && (bStaminaChangedFromDefault || bMagicka);
			}
			else if (uResourcesMode == 2) // always
			{
				bMagicka = bHasMagicka;
				bStamina = bHasStamina;
			}
		}

		var uShown: Number = 0;
		if (bMagicka && bStamina)
		{
			uShown = 2;
		}
		else if (bMagicka || bStamina)
		{
			uShown = 1;
		}

		var bLower: Boolean = bMagicka && !bStamina;
		if (bLower != bLowerIsMagicka)
		{
			bLowerIsMagicka = bLower;
			setLowerColor();
			Bars.Resources.StaminaBar.updatePercent(bLowerIsMagicka ? magickaPct : staminaPct, true);
		}

		if (uShown != uDisplayedResources)
		{
			moveResources(uShown);
		}
	}

	// Dovakarn (item 44): the lower line in magicka's colours while it shows magicka alone, stamina's otherwise
	public function setLowerColor()
	{
		if (bLowerIsMagicka)
		{
			Bars.Resources.StaminaBar.setColor(uMagickaColor, uMagickaPhantomColor, uMagickaBackgroundColor, uMagickaPenaltyColor, uMagickaFlashColor);
		}
		else
		{
			Bars.Resources.StaminaBar.setColor(uStaminaColor, uStaminaPhantomColor, uStaminaBackgroundColor, uStaminaPenaltyColor, uStaminaFlashColor);
		}
	}

	public function moveSpecial(a_enable: Boolean)
	{
		if (a_enable)
		{
			bDisplayedSpecial = true;
			Bars.Special.Flash._visible = true;
			specialTween = TweenLite.to(Bars.Special, 0.25, {_y:specialYShown, ease:Sine.easeIn});
		}
		else
		{
			bDisplayedSpecial = false;
			Bars.Special.Flash._visible = false;
			specialTween = TweenLite.to(Bars.Special, 0.25, {_y:specialYHidden, ease:Sine.easeIn});
		}

		updateNameY();
	}

	public function toggleSpecial(a_mode: Number)
	{
		if (a_mode == uSpecialMode)
		{
			return;
		}

		uSpecialMode = a_mode;

		switch (a_mode)
		{
		case 0: // never
			if (bDisplayedSpecial == true)
			{
				moveSpecial(false);
			}
			break;
		
		case 1: // when changed from max
			if (bSpecialChangedFromDefault && bDisplayedSpecial == false)
			{
				moveSpecial(true);
			}
			else if (bDisplayedSpecial == true)
			{
				moveSpecial(false);
			}
			break;

		case 2: // always
			if (bDisplayedSpecial == false)
			{
				moveSpecial(true);
			}
			break;
		}
	}

	public function flashAV(a_actorValue: Number, a_bLong: Boolean)
	{
		switch (a_actorValue)
		{
			case 24: // health
				Bars.HealthBar.playFlash(a_bLong);
				break;
			case 25: // magicka (in the lower line while it shows alone)
				if (bLowerIsMagicka)
				{
					Bars.Resources.StaminaBar.playFlash(a_bLong);
				}
				else
				{
					Bars.Resources.MagickaBar.playFlash(a_bLong);
				}
				break;
			case 26: // stamina
				if (!bLowerIsMagicka)
				{
					Bars.Resources.StaminaBar.playFlash(a_bLong);
				}
				break;
		}
	}

	public function flashSpecial(a_bLong: Boolean)
	{
		if (bDisplayedSpecial)
		{
			//specialFlashTimeline.restart();
			Bars.Special.SpecialBar.playFlash(a_bLong);
		}
	}

	public function updateData(a_targetType: Number,
		a_widgetState: Number,
		a_depth: Number,
		a_targetState: Number,
		a_targetName: String,
		a_targetLevel: Number,
		a_levelColor: Number,
		a_outlineColor: Number,
		a_soulType: Number,
		a_maxHealth: Number,
		a_health: Number,
		a_healthPct: Number,
		a_maxMagicka: Number,
		a_magicka: Number,
		a_magickaPct: Number,
		a_maxStamina: Number,
		a_stamina: Number,
		a_staminaPct: Number,
		a_pools: Number)
	{
		depth = a_depth;

		if (!bInitialized)
		{
			return;
		}

		// Dovakarn (item 44): the pools first, so a target type change below shows only the bars the actor has
		var bApplyResources: Boolean = false;
		var uNewPools: Number = a_pools == undefined ? 3 : a_pools;
		if (uNewPools != uPools)
		{
			uPools = uNewPools;
			bApplyResources = true;
		}

		if (a_widgetState != widgetState)
		{
			if (widgetState < 3)
			{
				if (a_widgetState == 1) // now should be hidden
				{
					toggleVisibility(false);
					
				}
				else if (a_widgetState == 0) // widget hidden, should be made visible
				{
					toggleVisibility(true);
				}
			}

			if (a_widgetState == 0 && widgetState == 4) // was pending removal, should go back to active
			{
				toggleWidget(true);
			}
			else if (a_widgetState == 4) // pending removal
			{
				toggleWidget(false);
			}
			else if (a_widgetState == 3) // delayed removal
			{
				targetKilled();
			}
			widgetState = a_widgetState;
		}

		if (TargetName.text != a_targetName) 
		{
			TargetName.text = a_targetName;
			dovNameDirty = true; // Dovakarn: dovTick reads the name again
			updateNameY();
		}
		
		soulType = a_soulType;

		if (a_targetType != targetType)
		{
			updateTargetType(a_targetType);
		}

		if (a_targetLevel != targetLevel)
		{
			targetLevel = a_targetLevel;
			if (uIndicatorMode == 1)
			{
				Indicator.LevelText.text = targetLevel.toString();
			}
			else if (uIndicatorMode == 0)
			{
				Indicator.SoulIcon._visible = true;
				Indicator.SoulIcon.IconDragon._visible = false;
				Indicator.SoulIcon.IconBlack._visible = false;
				Indicator.SoulIcon.IconGrand._visible = false;
				Indicator.SoulIcon.IconGreater._visible = false;
				Indicator.SoulIcon.IconCommon._visible = false;
				Indicator.SoulIcon.IconLesser._visible = false;
				Indicator.SoulIcon.IconPetty._visible = false;
				Indicator.SoulIcon.IconNone._visible = false;

				switch (a_soulType)
				{
				case 0:
					Indicator.SoulIcon.IconNone._visible = true;
					break;
				case 1:
					Indicator.SoulIcon.IconPetty._visible = true;
					break;
				case 2:
					Indicator.SoulIcon.IconLesser._visible = true;
					break;
				case 3:
					Indicator.SoulIcon.IconCommon._visible = true;
					break;
				case 4:
					Indicator.SoulIcon.IconGreater._visible = true;
					break;
				case 5:
					Indicator.SoulIcon.IconGrand._visible = true;
					break;
				case 6:
					Indicator.SoulIcon.IconBlack._visible = true;
					break;
				case 7:
					Indicator.SoulIcon.IconDragon._visible = true;
					break;
				}
			}
		}

		if (a_levelColor != levelColor || a_outlineColor != outlineColor)
		{
			levelColor = a_levelColor;
			outlineColor = a_outlineColor;
			updateColor();
		}

		if (a_health != health || a_maxHealth != maxHealth || a_healthPct != healthPct)
		{
			var newDamage = health - a_health;
			var bInstant = false;
			if (health == -1) // first update, health not set yet
			{
				newDamage = a_maxHealth - a_health;
				bInstant = true;
			}
			
			if (bDisplayDamageCounter && newDamage > 0)
			{
				addDamage(newDamage);
			}

			Bars.HealthBar.updatePercent(a_healthPct, bInstant);
			
			health = a_health;
			maxHealth = a_maxHealth;
			healthPct = a_healthPct;
		}

		if (a_magicka != magicka || a_maxMagicka != maxMagicka || a_magickaPct != magickaPct)
		{
			var bInstant = false;
			if (magicka == -1) // first update, magicka not set yet
			{
				bInstant = true;
			}

			Bars.Resources.MagickaBar.updatePercent(a_magickaPct, bInstant);
			if (bLowerIsMagicka)
			{
				Bars.Resources.StaminaBar.updatePercent(a_magickaPct, bInstant);
			}

			magicka = a_magicka;
			maxMagicka = a_maxMagicka;
			magickaPct = a_magickaPct;

			if (!bMagickaChangedFromDefault && magicka < maxMagicka) {
				bMagickaChangedFromDefault = true;
				bApplyResources = true;
			}
		}

		if (a_stamina != stamina || a_maxStamina != maxStamina || a_staminaPct != staminaPct)
		{
			var bInstant = false;
			if (staminaPct == -1) // first update, stamina not set yet
			{
				bInstant = true;
			}

			if (!bLowerIsMagicka)
			{
				Bars.Resources.StaminaBar.updatePercent(a_staminaPct, bInstant);
			}

			stamina = a_stamina;
			maxStamina = a_maxStamina;
			staminaPct = a_staminaPct;

			if (!bStaminaChangedFromDefault && stamina < maxStamina) {
				bStaminaChangedFromDefault = true;
				bApplyResources = true;
			}
		}

		if (bApplyResources)
		{
			applyResources();
		}

		if (a_targetState > 2) // Essential and bleeding out, or Dead
		{
			targetKilled();
		}
	}

	public function updateSpecial(a_maxSpecial: Number,
		a_special: Number,
		a_specialPct: Number)
	{
		if (!bInitialized)
		{
			return;
		}

		if (a_special != special || a_maxSpecial != maxSpecial || a_specialPct != specialPct)
		{
			var bInstant = false;
			if (specialPct == -1) // first update, special not set yet
			{
				bInstant = true;
			}

			Bars.Special.SpecialBar.updatePercent(a_specialPct, bInstant);
			
			special = a_special;
			maxSpecial = a_maxSpecial;
			specialPct = a_specialPct;

			// Check if special changed from default
			if (!bSpecialChangedFromDefault && ((bSpecialDefaultMode && special < maxSpecial) || (!bSpecialDefaultMode && special != 0))) {
				bSpecialChangedFromDefault = true;

				if (uSpecialMode == 1 && bDisplayedSpecial == false)
				{
					moveSpecial(true);
				}
			}

			// Check if special reached threshold
			if ((bSpecialDefaultMode && special <= 0) || (!bSpecialDefaultMode && special >= maxSpecial))
			{
				if (!bSpecialHitThreshold)
				{
					bSpecialHitThreshold = true;
					flashSpecial(true);
				}
			}
			else if (bSpecialHitThreshold) // If it did, and is not at threshold anymore, reset state
			{
				bSpecialHitThreshold = false;
			}
		}
	}

	public function updateColor()
	{
		// outline color
		var healthBarOutlineColor: Color = new Color(Bars.HealthBar.Outline);
		var resourcesOutlineColor: Color = new Color(Bars.Resources.Outline);
		var specialBarOutlineColor: Color = new Color(Bars.Special.Outline);
		healthBarOutlineColor.setRGB(outlineColor);
		resourcesOutlineColor.setRGB(outlineColor);
		specialBarOutlineColor.setRGB(outlineColor);

		switch (uIndicatorMode)
		{
		case 0: // soul icon
			var color: Color = new Color(Indicator.Frame.Outline);
			color.setRGB(outlineColor);
			break;
		case 1: // level text
			Indicator.LevelText.textColor = levelColor;
			var color: Color = new Color(Indicator.Frame.Outline);
			color.setRGB(outlineColor);
			break;
		case 2: // square icon
			var iconColor: Color = new Color(Indicator.LevelIcon);
			iconColor.setRGB(levelColor);
			var color: Color = new Color(Indicator.Frame.Outline);
			color.setRGB(outlineColor);
			break;
		}	
	}
		
	public function addDamage(a_damage: Number)
	{
		damage = damage + a_damage;
		DamageCounter.text = damage.toString();
		dovDamageDirty = true; // Dovakarn: dovTick reads the counter again
		damageTimeline.restart();

		updateDamageY();
	}

	public function resetDamage()
	{
		damage = 0;
	}
	
	public function isHidden() : Boolean
	{
		return bHidden;
	}

	public function isReadyToRemove() : Boolean
	{
		return bReadyToRemove;
	}

	public function setColors(
		a_uHealthColor: Number,
		a_uHealthPhantomColor: Number,
		a_uHealthBackgroundColor: Number,
		a_uHealthPenaltyColor: Number,
		a_uHealthFlashColor: Number,
		a_uMagickaColor: Number,
		a_uMagickaPhantomColor: Number,
		a_uMagickaBackgroundColor: Number,
		a_uMagickaPenaltyColor: Number,
		a_uMagickaFlashColor: Number,
		a_uStaminaColor: Number,
		a_uStaminaPhantomColor: Number,
		a_uStaminaBackgroundColor: Number,
		a_uStaminaPenaltyColor: Number,
		a_uStaminaFlashColor: Number,
		a_uSpecialColor: Number,
		a_uSpecialPhantomColor: Number,
		a_uSpecialBackgroundColor: Number,
		a_uSpecialPenaltyColor: Number,
		a_uSpecialFlashColor: Number)
	{
		uHealthColor = a_uHealthColor;
		uHealthPhantomColor = a_uHealthPhantomColor;
		uHealthBackgroundColor = a_uHealthBackgroundColor;
		uHealthPenaltyColor = a_uHealthPenaltyColor;
		uHealthFlashColor = a_uHealthFlashColor;
		uMagickaColor = a_uMagickaColor;
		uMagickaPhantomColor = a_uMagickaPhantomColor;
		uMagickaBackgroundColor = a_uMagickaBackgroundColor;
		uMagickaPenaltyColor = a_uMagickaPenaltyColor;
		uMagickaFlashColor = a_uMagickaFlashColor;
		uStaminaColor = a_uStaminaColor;
		uStaminaPhantomColor = a_uStaminaPhantomColor;
		uStaminaBackgroundColor = a_uStaminaBackgroundColor;
		uStaminaPenaltyColor = a_uStaminaPenaltyColor;
		uStaminaFlashColor = a_uStaminaFlashColor;
		uSpecialColor = a_uSpecialColor;
		uSpecialPhantomColor = a_uSpecialPhantomColor;
		uSpecialBackgroundColor = a_uSpecialBackgroundColor;
		uSpecialPenaltyColor = a_uSpecialPenaltyColor;
		uSpecialFlashColor = a_uSpecialFlashColor;

		Bars.HealthBar.setColor(uHealthColor, uHealthPhantomColor, uHealthBackgroundColor, uHealthPenaltyColor, uHealthFlashColor);
		Bars.Resources.MagickaBar.setColor(uMagickaColor, uMagickaPhantomColor, uMagickaBackgroundColor, uMagickaPenaltyColor, uMagickaFlashColor);
		setLowerColor();
		Bars.Special.SpecialBar.setColor(uSpecialColor, uSpecialPhantomColor, uSpecialBackgroundColor, uSpecialPenaltyColor, uSpecialFlashColor);
		dovDirty = true; // Dovakarn: dovTick redraws the view in the new colours
	}

	public function setWidth(a_width: Number, a_resourceWidth: Number)
	{	
		fCurrentWidth = a_width;
		fCurrentResourceWidth = a_resourceWidth;

		Bars.HealthBar.setWidth(a_width);
		Bars.Resources.MagickaBar.setWidth(a_resourceWidth + magickaWidthOffset);
		Bars.Resources.StaminaBar.setWidth(a_resourceWidth);
		Bars.Special.SpecialBar.setWidth(a_resourceWidth);

		// Resources
		Bars.ResourceMask._width = a_resourceWidth + resourcesFrameWidthOffset;
		Bars.Resources.Frame._width = a_resourceWidth + resourcesFrameWidthOffset;
		Bars.Resources.Outline._width = a_resourceWidth + resourcesFrameOutlineWidthOffset;

		// Special
		Bars.Special.Frame._width = a_resourceWidth + specialFrameWidthOffset;
		Bars.Special.Outline._width = a_resourceWidth + specialFrameOutlineWidthOffset;

		// Damage counter
		var damageCounterWidth = a_width + healthXOffset;
		DamageCounter._width = damageCounterWidth;
		DamageCounter._x = -damageCounterWidth / 2;

		updateNameY();
		updateDamageY();
	}

   // Dovakarn: TrueHUD's bars in the look of Dovakarn's HUD (swf/ffdec/BUILD.md step 7). TrueHUD's own clips (Bars and
   // everything in it, TargetName, DamageCounter, Indicator) keep every name, tween and value the DLL and this class use,
   // but are not drawn: dovView reads them each frame and draws the bar in our look (local-tools/dovui hudmenu HudMeter:
   // a well with a gold-border edge and a dark halo, the pool's colour lighter at the top, what was just lost in a lighter
   // tint, a glow in that tint on a flash). Sizes are Dovakarn HUD units; dovInner is scaled to TrueHUD units by dovK
   // (the boss bar: _root.dovLootScale, the player's UI Scale; a floating bar: 0.72, as the name plates are laid out for)
   function dovBuild()
   {
      this.Bars._visible = false;
      this.TargetName._visible = false;
      this.DamageCounter._visible = false;
      this.Indicator._visible = false;
      this.IndicatorMask._visible = false;
      this.dovDirty = true;
      if(this.bDovBoss)
      {
         this.dovListBoss(true);
      }
      if(this.dovView != undefined)
      {
         this.dovTick();
         return undefined;
      }
      this.dovView = this.createEmptyMovieClip("dovView",200);
      this.dovInner = this.dovView.createEmptyMovieClip("inner",1);
      var _loc2_ = this.dovInner;
      this.dovGround = _loc2_.createEmptyMovieClip("ground",1);
      this.dovSpecial = this.dovMeter(_loc2_,"special",2);
      this.dovPanel = _loc2_.createEmptyMovieClip("panel",3);
      this.dovPanelMask = _loc2_.createEmptyMovieClip("panelMask",4);
      this.dovPanel.setMask(this.dovPanelMask);
      this.dovUpper = this.dovMeter(this.dovPanel,"upper",10);
      this.dovLower = this.dovMeter(this.dovPanel,"lower",11);
      this.dovHealth = this.dovMeter(_loc2_,"health",5);
      this.dovEnds = _loc2_.createEmptyMovieClip("ends",6);
      this.dovName = this.dovText(_loc2_,"name",7);
      this.dovDamage = this.dovText(_loc2_,"damage",8);
      var self = this;
      this.dovView.onEnterFrame = function()
      {
         self.dovTick();
      };
      this.dovTick();
   }
   function dovDispose()
   {
      this.dovListBoss(false);
      if(this.dovView != undefined)
      {
         delete this.dovView.onEnterFrame;
         this.dovView.removeMovieClip();
         this.dovView = undefined;
      }
   }
   // The boss bars on screen, for the standalone shout indicator to stand beside (TrueHUD_ShoutIndicator.dovNearestBoss):
   // at most uBossBarMaxCount entries, so it never walks the widgets' container
   function dovListBoss(a_add)
   {
      var _loc3_ = Widgets.TrueHUD_InfoBarBase.dovBosses;
      var _loc2_ = _loc3_.length - 1;
      while(_loc2_ >= 0)
      {
         if(_loc3_[_loc2_] == this || _loc3_[_loc2_]._parent == undefined)
         {
            _loc3_.splice(_loc2_,1);
         }
         _loc2_ = _loc2_ - 1;
      }
      if(a_add)
      {
         _loc3_.push(this);
      }
   }
   function dovMeter(a_parent, a_name, a_depth)
   {
      var _loc1_ = a_parent.createEmptyMovieClip(a_name,a_depth);
      _loc1_.createEmptyMovieClip("glow",1);
      _loc1_.createEmptyMovieClip("track",2);
      _loc1_.createEmptyMovieClip("trail",3);
      _loc1_.createEmptyMovieClip("fill",4);
      return _loc1_;
   }
   function dovText(a_parent, a_name, a_depth)
   {
      a_parent.createTextField(a_name,a_depth,0,0,100,40);
      var _loc1_ = a_parent[a_name];
      _loc1_.embedFonts = true;
      _loc1_.html = false;
      _loc1_.selectable = false;
      _loc1_.multiline = false;
      _loc1_.wordWrap = false;
      _loc1_.border = false;
      _loc1_.background = false;
      _loc1_.filters = [new flash.filters.DropShadowFilter(2,90,0,1,7,7,3.2,2)];
      _loc1_._visible = false;
      return _loc1_;
   }
   // The kind's sizes, in HUD units: the boss bar a slim 12 under its name, a floating bar 10 with its lower lines inside
   // the lift TrueHUD_InfoBarBase gives them (6 and 9 TrueHUD units: one line 5 + 3.33 gap = 8.33 units, two 12.33)
   function dovGeom()
   {
      if(this.bDovBoss)
      {
         return {h:Widgets.TrueHUD_InfoBarBase.DOV_BOSS_H,halo:2,glowOut:7,glowIn:4,gap:4,fill:4,name:26,nameMin:20,dmg:22,ends:true};
      }
      return {h:Widgets.TrueHUD_InfoBarBase.DOV_FLOAT_H,halo:1.5,glowOut:4,glowIn:2,gap:10 / 3,fill:3,name:20,nameMin:16,dmg:18,ends:false};
   }
   // TrueHUD units a HUD unit takes. A floating bar: DOV_UNIT (the name plates are laid out on it). The boss bar: the
   // player's UI Scale (_root.dovLootScale), held to DOV_BOSS_OFFSET / DOV_BOSS_REACH: TrueHUD stacks extra boss bars
   // fMultipleBossBarsOffset stage units apart (Dovakarn serves DOV_BOSS_OFFSET), and a boss bar reaches DOV_BOSS_REACH
   // HUD units from its name's top (lifted by a special bar) to the foot of its lower lines, so stacked bars never overlap
   function dovScale()
   {
      if(!this.bDovBoss)
      {
         return Widgets.TrueHUD_InfoBarBase.DOV_UNIT;
      }
      var _loc1_ = Number(_root.dovLootScale);
      if(isNaN(_loc1_) || _loc1_ < 0.2 || _loc1_ > 4)
      {
         _loc1_ = Widgets.TrueHUD_InfoBarBase.DOV_UNIT;
      }
      return Math.min(_loc1_,Widgets.TrueHUD_InfoBarBase.DOV_BOSS_OFFSET / Widgets.TrueHUD_InfoBarBase.DOV_BOSS_REACH);
   }
   function dovSpecialColour()
   {
      if(this.uSpecialColor == undefined || this.uSpecialColor == Widgets.TrueHUD_InfoBarBase.DOV_TRUEHUD_SPECIAL)
      {
         return Widgets.TrueHUD_InfoBarBase.DOV_AMBER;
      }
      return this.uSpecialColor;
   }
   // Each frame, while the bar can be seen: TrueHUD's values onto our view. A bar TrueHUD hides (off screen, faded out)
   // costs one test. The view is redrawn only when a width, the scale, the lower line's pool or the damage counter's
   // showing changes, or dovDirty (init, setColors); every display property is written only when its value changes
   // (dovC holds what was written); the name and the damage counter are read only after updateData or addDamage changed
   // them (dovNameDirty, dovDamageDirty)
   function dovTick()
   {
      if(!this.dovDirty && (!this._visible || this._alpha <= 0))
      {
         return undefined;
      }
      var _loc6_ = this.Bars.HealthBar;
      var _loc4_ = this.Bars.Resources;
      var _loc7_ = this.Bars.Special;
      var _loc10_ = this.dovScale();
      var _loc8_ = _loc6_.Bar._xscale / Widgets.TrueHUD_InfoBarBase.DOV_UNIT;
      var _loc9_ = _loc4_.StaminaBar.Bar._xscale / Widgets.TrueHUD_InfoBarBase.DOV_UNIT;
      var _loc21_ = this.dovC;
      if(this.dovDirty || _loc8_ != this.dovW || _loc9_ != this.dovRW || _loc10_ != this.dovK || this.bLowerIsMagicka != _loc21_.lm || this.bDisplayDamageCounter != _loc21_.dd)
      {
         this.dovDirty = false;
         this.dovW = _loc8_;
         this.dovRW = _loc9_;
         this.dovK = _loc10_;
         this.dovDraw();
         _loc21_ = this.dovC;
         _loc21_.lm = this.bLowerIsMagicka;
         _loc21_.dd = this.bDisplayDamageCounter;
      }
      var _loc13_ = !this.bDovBoss ? this.Bars._y : 0;
      if(_loc13_ != _loc21_.vy)
      {
         _loc21_.vy = _loc13_;
         this.dovView._y = _loc13_;
      }
      this.dovFeed(this.dovHealth,_loc6_);
      var _loc3_ = this.dovReveal(_loc4_._y);
      var _loc14_ = this.dovPanelTop + _loc3_ - this.dovL2;
      if(_loc14_ != _loc21_.py)
      {
         _loc21_.py = _loc14_;
         this.dovPanel._y = _loc14_;
      }
      var _loc15_ = _loc3_ > 0.05;
      if(_loc15_ != _loc21_.po)
      {
         _loc21_.po = _loc15_;
         this.dovPanel._visible = _loc15_;
      }
      if(_loc15_)
      {
         this.dovFeed(this.dovUpper,_loc4_.MagickaBar);
         this.dovFeed(this.dovLower,_loc4_.StaminaBar);
      }
      var _loc2_ = 0;
      if(this.specialYShown != this.specialYHidden)
      {
         _loc2_ = (_loc7_._y - this.specialYHidden) / (this.specialYShown - this.specialYHidden);
      }
      _loc2_ = Math.max(0,Math.min(1,_loc2_));
      if(_loc2_ != _loc21_.st)
      {
         _loc21_.st = _loc2_;
         this.dovSpecial._visible = _loc2_ > 0.01;
         this.dovSpecial._alpha = _loc2_ * 100;
         this.dovSpecial._y = this.dovSpecialY + (1 - _loc2_) * 3;
      }
      if(_loc2_ > 0.01)
      {
         this.dovFeed(this.dovSpecial,_loc7_.SpecialBar);
      }
      if(this.dovNameDirty)
      {
         this.dovNameDirty = false;
         var _loc5_ = this.TargetName.text == undefined ? "" : String(this.TargetName.text);
         if(_loc5_ != _loc21_.nm)
         {
            _loc21_.nm = _loc5_;
            this.dovFitName(_loc5_);
         }
      }
      var _loc16_ = this.dovNameY - _loc2_ * (this.dovL1 + this.dovGap) - this.dovNameSize * 0.95 / 2 - 2;
      if(_loc16_ != _loc21_.ny)
      {
         _loc21_.ny = _loc16_;
         this.dovName._y = _loc16_;
      }
      var _loc17_ = this.TargetName._alpha;
      if(_loc17_ != _loc21_.na)
      {
         _loc21_.na = _loc17_;
         this.dovName._alpha = _loc17_;
      }
      var _loc18_ = _loc21_.nm.length > 0 && _loc17_ > 0.5;
      if(_loc18_ != _loc21_.no)
      {
         _loc21_.no = _loc18_;
         this.dovName._visible = _loc18_;
      }
      if(this.dovDamageDirty)
      {
         this.dovDamageDirty = false;
         var _loc11_ = this.DamageCounter.text == undefined ? "" : String(this.DamageCounter.text);
         if(_loc11_ != _loc21_.dm)
         {
            _loc21_.dm = _loc11_;
            this.dovShowDamage(_loc11_);
         }
      }
      var _loc19_ = this.DamageCounter._alpha;
      if(_loc19_ != _loc21_.da)
      {
         _loc21_.da = _loc19_;
         this.dovDamage._alpha = _loc19_;
      }
      var _loc20_ = _loc21_.dd && _loc21_.dm.length > 0 && _loc19_ > 0.5;
      if(_loc20_ != _loc21_.dv)
      {
         _loc21_.dv = _loc20_;
         this.dovDamage._visible = _loc20_;
      }
   }
   // How far the lower lines have slid out from under the health bar (HUD units), from TrueHUD's own tween of
   // Bars.Resources._y: none, one line (L1), both (L2)
   function dovReveal(a_y)
   {
      var _loc2_ = this.resourcesYStamina - this.resourcesYNone;
      var _loc3_ = this.resourcesYBoth - this.resourcesYStamina;
      if(a_y <= this.resourcesYNone || _loc2_ <= 0)
      {
         return 0;
      }
      if(a_y <= this.resourcesYStamina)
      {
         return this.dovL1 * (a_y - this.resourcesYNone) / _loc2_;
      }
      if(_loc3_ <= 0)
      {
         return this.dovL1;
      }
      return this.dovL1 + (this.dovL2 - this.dovL1) * Math.min(1,(a_y - this.resourcesYStamina) / _loc3_);
   }
   // One of TrueHUD's bars onto ours: its percent, the phantom (our trail) while TrueHUD shows it, its flash
   function dovFeed(a_m, a_src)
   {
      var _loc3_ = Number(a_src.percent);
      if(isNaN(_loc3_))
      {
         _loc3_ = 1;
      }
      _loc3_ = Math.max(0,Math.min(1,_loc3_));
      if(_loc3_ != a_m.dovP)
      {
         a_m.dovP = _loc3_;
         a_m.fill._xscale = _loc3_ * 100;
      }
      var _loc4_ = _loc3_;
      if(a_src.bShowPhantomBar && a_src.Phantom._visible)
      {
         var _loc2_ = a_src.uBarDirection != 1 ? a_src.Phantom.Bar.MaskHolder.Mask._xscale : a_src.Phantom.Bar.MaskHolder._xscale;
         if(a_src.uBarDirection == 2)
         {
            _loc2_ = - _loc2_;
         }
         _loc2_ = Number(_loc2_) / 100;
         if(!isNaN(_loc2_) && _loc2_ > _loc4_)
         {
            _loc4_ = Math.min(1,_loc2_);
         }
      }
      if(_loc4_ != a_m.dovT)
      {
         a_m.dovT = _loc4_;
         a_m.trail._xscale = _loc4_ * 100;
      }
      var _loc5_ = !a_src.bHasFlash ? 0 : Number(a_src.Flash._alpha);
      if(isNaN(_loc5_))
      {
         _loc5_ = 0;
      }
      if(_loc5_ != a_m.dovG)
      {
         a_m.dovG = _loc5_;
         a_m.glow._alpha = _loc5_;
         a_m.glow._visible = _loc5_ > 0.5;
      }
   }
   function dovAlignX(a_w, a_rw)
   {
      if(this.bDovBoss)
      {
         if(this.uResourceAlignment == 1)
         {
            return (- a_w) / 2 + a_rw / 2;
         }
         if(this.uResourceAlignment == 2)
         {
            return a_w / 2 - a_rw / 2;
         }
      }
      return 0;
   }
   // Forget every value dovTick last wrote (dovC), so the redrawn view takes them all again
   function dovForget()
   {
      this.dovC = {};
      this.dovNameDirty = true;
      this.dovDamageDirty = true;
   }
   function dovDraw()
   {
      this.dovForget();
      var _loc2_ = this.dovGeom();
      var _loc8_ = this.dovW;
      var _loc5_ = this.dovRW;
      this.dovInner._xscale = this.dovK * 100;
      this.dovInner._yscale = this.dovK * 100;
      var _loc12_ = this.uBarDirection;
      var _loc6_ = (- _loc2_.h) / 2;
      var _loc9_ = _loc2_.h / 2;
      this.dovL1 = _loc2_.fill + 2;
      this.dovL2 = 2 * _loc2_.fill + 3;
      this.dovGap = _loc2_.gap;
      this.dovMeterDraw(this.dovHealth,0,0,_loc8_,_loc2_.h,Widgets.TrueHUD_InfoBarBase.DOV_HEALTH,_loc2_,_loc12_);
      var _loc3_ = this.dovAlignX(_loc8_,_loc5_);
      this.dovPanelTop = _loc9_ + _loc2_.gap;
      var _loc4_ = this.dovPanel;
      _loc4_.clear();
      this.dovRect(_loc4_,_loc3_ - _loc5_ / 2 - _loc2_.halo,0,_loc5_ + 2 * _loc2_.halo,this.dovL2 + _loc2_.halo,0,60);
      this.dovRect(_loc4_,_loc3_ - _loc5_ / 2,0,_loc5_,this.dovL2,Widgets.TrueHUD_InfoBarBase.DOV_WELL,100);
      this.dovFrame(_loc4_,_loc3_ - _loc5_ / 2,0,_loc5_,this.dovL2,Widgets.TrueHUD_InfoBarBase.DOV_GOLD_BORDER);
      this.dovRect(_loc4_,_loc3_ - _loc5_ / 2,1 + _loc2_.fill,_loc5_,1,Widgets.TrueHUD_InfoBarBase.DOV_GOLD_BORDER,100);
      this.dovLineDraw(this.dovUpper,_loc3_,1,_loc5_ - 2,_loc2_.fill,Widgets.TrueHUD_InfoBarBase.DOV_MAGICKA,_loc12_);
      this.dovLineDraw(this.dovLower,_loc3_,2 + _loc2_.fill,_loc5_ - 2,_loc2_.fill,!this.bLowerIsMagicka ? Widgets.TrueHUD_InfoBarBase.DOV_STAMINA : Widgets.TrueHUD_InfoBarBase.DOV_MAGICKA,_loc12_);
      this.dovPanelMask.clear();
      this.dovRect(this.dovPanelMask,_loc3_ - _loc5_ / 2 - _loc2_.halo - 1,this.dovPanelTop,_loc5_ + 2 * _loc2_.halo + 2,this.dovL2 + _loc2_.halo + 1,0,100);
      this.dovSpecialY = _loc6_ - _loc2_.gap - this.dovL1 / 2;
      this.dovMeterDraw(this.dovSpecial,_loc3_,this.dovSpecialY,_loc5_,this.dovL1,this.dovSpecialColour(),_loc2_,_loc12_);
      this.dovNameY = _loc6_ - 6 - _loc2_.name * 0.95 / 2;
      var _loc7_ = this.dovEnds;
      _loc7_.clear();
      if(_loc2_.ends)
      {
         this.dovEndMark(_loc7_,(- _loc8_) / 2 - 13,0);
         this.dovEndMark(_loc7_,_loc8_ / 2 + 13,0);
      }
      this.dovHalfOuter = (_loc8_ / 2 + (!_loc2_.ends ? _loc2_.halo : 19)) * this.dovK;
      var _loc10_ = this.dovGround;
      _loc10_.clear();
      if(this.bDovBoss)
      {
         var _loc11_ = this.dovNameY - _loc2_.name * 0.6 - this.dovL1 - _loc2_.gap;
         var _loc13_ = this.dovPanelTop + this.dovL2 + 4;
         var _loc14_ = (_loc11_ + _loc13_) / 2;
         var _loc15_ = (_loc13_ - _loc11_) * 2.1;
         var _loc16_ = _loc8_ + 280;
         _loc10_.beginGradientFill("radial",[Widgets.TrueHUD_InfoBarBase.DOV_NIGHT,Widgets.TrueHUD_InfoBarBase.DOV_NIGHT,Widgets.TrueHUD_InfoBarBase.DOV_NIGHT],[46,30,0],[0,110,255],{matrixType:"box",x:(- _loc16_) / 2,y:_loc14_ - _loc15_ / 2,w:_loc16_,h:_loc15_,r:0});
         _loc10_.moveTo((- _loc16_) / 2,_loc14_ - _loc15_ / 2);
         _loc10_.lineTo(_loc16_ / 2,_loc14_ - _loc15_ / 2);
         _loc10_.lineTo(_loc16_ / 2,_loc14_ + _loc15_ / 2);
         _loc10_.lineTo((- _loc16_) / 2,_loc14_ + _loc15_ / 2);
         _loc10_.lineTo((- _loc16_) / 2,_loc14_ - _loc15_ / 2);
         _loc10_.endFill();
      }
      this.dovNameMax = _loc8_;
      if(this.bDisplayDamageCounter)
      {
         this.dovNameMax = this.uNameAlignment != 0 ? _loc8_ - 80 : _loc8_ - 144;
      }
      var _loc17_ = Math.max(_loc8_ + 8,300);
      this.dovName._width = _loc17_;
      this.dovName._height = Math.ceil(_loc2_.name * 0.95) + 8;
      if(this.uNameAlignment == 1 && this.bDovBoss)
      {
         this.dovName._x = (- _loc8_) / 2 - 2;
      }
      else if(this.uNameAlignment == 2 && this.bDovBoss)
      {
         this.dovName._x = _loc8_ / 2 - _loc17_ + 2;
      }
      else
      {
         this.dovName._x = (- _loc17_) / 2;
      }
      var _loc18_ = 160;
      this.dovDamage._width = _loc18_;
      this.dovDamage._height = Math.ceil(_loc2_.dmg * 0.95) + 8;
      var _loc19_ = this.dovNameY;
      if(this.uDamageCounterAlignment == 1)
      {
         this.dovDamage._x = (- _loc8_) / 2 - 2;
      }
      else if(this.uDamageCounterAlignment == 2)
      {
         this.dovDamage._x = _loc8_ / 2 - _loc18_ + 2;
      }
      else
      {
         this.dovDamage._x = (- _loc18_) / 2;
         _loc19_ = this.dovPanelTop + this.dovL2 + 4 + _loc2_.dmg * 0.95 / 2;
      }
      this.dovDamage._y = _loc19_ - _loc2_.dmg * 0.95 / 2 - 2;
   }
   function dovMeterDraw(a_m, a_x, a_y, a_w, a_h, a_rgb, a_g, a_dir)
   {
      a_m._x = a_x;
      a_m._y = a_y;
      a_m.dovG = 0;
      a_m.glow.clear();
      a_m.track.clear();
      this.dovRect(a_m.glow,(- a_w) / 2 - a_g.glowOut,(- a_h) / 2 - a_g.glowOut,a_w + 2 * a_g.glowOut,a_h + 2 * a_g.glowOut,Widgets.TrueHUD_InfoBarBase.dovLighter(a_rgb,0.45),45);
      this.dovRect(a_m.glow,(- a_w) / 2 - a_g.glowIn,(- a_h) / 2 - a_g.glowIn,a_w + 2 * a_g.glowIn,a_h + 2 * a_g.glowIn,Widgets.TrueHUD_InfoBarBase.dovLighter(a_rgb,0.7),100);
      a_m.glow._alpha = 0;
      a_m.glow._visible = false;
      this.dovRect(a_m.track,(- a_w) / 2 - a_g.halo,(- a_h) / 2 - a_g.halo,a_w + 2 * a_g.halo,a_h + 2 * a_g.halo,0,60);
      this.dovRect(a_m.track,(- a_w) / 2,(- a_h) / 2,a_w,a_h,Widgets.TrueHUD_InfoBarBase.DOV_WELL,100);
      this.dovFrame(a_m.track,(- a_w) / 2,(- a_h) / 2,a_w,a_h,Widgets.TrueHUD_InfoBarBase.DOV_GOLD_BORDER);
      this.dovBar(a_m.trail,a_w - 2,a_h - 2,(- a_h) / 2 + 1,Widgets.TrueHUD_InfoBarBase.dovLighter(a_rgb,0.6),a_dir,false);
      this.dovBar(a_m.fill,a_w - 2,a_h - 2,(- a_h) / 2 + 1,a_rgb,a_dir,true);
   }
   function dovLineDraw(a_m, a_x, a_y, a_iw, a_ih, a_rgb, a_dir)
   {
      a_m._x = a_x;
      a_m._y = 0;
      a_m.glow.clear();
      a_m.track.clear();
      this.dovBar(a_m.trail,a_iw,a_ih,a_y,Widgets.TrueHUD_InfoBarBase.dovLighter(a_rgb,0.6),a_dir,false);
      this.dovBar(a_m.fill,a_iw,a_ih,a_y,a_rgb,a_dir,true);
   }
   // A bar's fill, standing so that _xscale keeps its fixed end still: the left end (TrueHUD's normal), the middle
   // (centred) or the right end (reverse)
   function dovBar(a_mc, a_iw, a_ih, a_y, a_rgb, a_dir, a_grad)
   {
      a_mc.clear();
      a_mc._x = a_dir != 0 ? (a_dir != 2 ? 0 : a_iw / 2) : (- a_iw) / 2;
      var _loc3_ = a_dir != 0 ? (a_dir != 2 ? (- a_iw) / 2 : - a_iw) : 0;
      if(a_iw <= 0 || a_ih <= 0)
      {
         return undefined;
      }
      if(a_grad)
      {
         a_mc.beginGradientFill("linear",[Widgets.TrueHUD_InfoBarBase.dovLighter(a_rgb,0.22),a_rgb,a_rgb],[100,100,100],[0,110,255],{matrixType:"box",x:_loc3_,y:a_y,w:a_iw,h:a_ih,r:1.5707963267948966});
      }
      else
      {
         a_mc.beginFill(a_rgb,100);
      }
      a_mc.moveTo(_loc3_,a_y);
      a_mc.lineTo(_loc3_ + a_iw,a_y);
      a_mc.lineTo(_loc3_ + a_iw,a_y + a_ih);
      a_mc.lineTo(_loc3_,a_y + a_ih);
      a_mc.lineTo(_loc3_,a_y);
      a_mc.endFill();
   }
   function dovRect(a_mc, a_x, a_y, a_w, a_h, a_rgb, a_alpha)
   {
      if(a_w <= 0 || a_h <= 0)
      {
         return undefined;
      }
      a_mc.beginFill(a_rgb,a_alpha);
      a_mc.moveTo(a_x,a_y);
      a_mc.lineTo(a_x + a_w,a_y);
      a_mc.lineTo(a_x + a_w,a_y + a_h);
      a_mc.lineTo(a_x,a_y + a_h);
      a_mc.lineTo(a_x,a_y);
      a_mc.endFill();
   }
   function dovFrame(a_mc, a_x, a_y, a_w, a_h, a_rgb)
   {
      this.dovRect(a_mc,a_x,a_y,a_w,1,a_rgb,100);
      this.dovRect(a_mc,a_x,a_y + a_h - 1,a_w,1,a_rgb,100);
      this.dovRect(a_mc,a_x,a_y + 1,1,a_h - 2,a_rgb,100);
      this.dovRect(a_mc,a_x + a_w - 1,a_y + 1,1,a_h - 2,a_rgb,100);
   }
   // The turned square in a turned square that ends a band (the kit's DovGfx.endMark)
   function dovEndMark(a_mc, a_cx, a_cy)
   {
      this.dovDiamond(a_mc,a_cx,a_cy,11,Widgets.TrueHUD_InfoBarBase.DOV_GOLD,false);
      this.dovDiamond(a_mc,a_cx,a_cy,5,Widgets.TrueHUD_InfoBarBase.DOV_GOLD_BRIGHT,true);
   }
   function dovDiamond(a_mc, a_cx, a_cy, a_s, a_rgb, a_filled)
   {
      var _loc2_ = a_s / 2;
      if(a_filled)
      {
         a_mc.beginFill(a_rgb,100);
      }
      else
      {
         a_mc.lineStyle(1,a_rgb,100,true,"normal","square","miter");
      }
      a_mc.moveTo(a_cx,a_cy - _loc2_);
      a_mc.lineTo(a_cx + _loc2_,a_cy);
      a_mc.lineTo(a_cx,a_cy + _loc2_);
      a_mc.lineTo(a_cx - _loc2_,a_cy);
      a_mc.lineTo(a_cx,a_cy - _loc2_);
      if(a_filled)
      {
         a_mc.endFill();
      }
      else
      {
         a_mc.lineStyle();
      }
   }
   static function dovLighter(a_rgb, a_k)
   {
      var _loc3_ = a_rgb >> 16 & 255;
      var _loc2_ = a_rgb >> 8 & 255;
      var _loc1_ = a_rgb & 255;
      _loc3_ = Math.round(_loc3_ + (255 - _loc3_) * a_k);
      _loc2_ = Math.round(_loc2_ + (255 - _loc2_) * a_k);
      _loc1_ = Math.round(_loc1_ + (255 - _loc1_) * a_k);
      return _loc3_ << 16 | _loc2_ << 8 | _loc1_;
   }
   function dovFormat(a_size, a_rgb, a_align)
   {
      var _loc1_ = new TextFormat();
      _loc1_.font = Widgets.TrueHUD_InfoBarBase.DOV_FONT;
      _loc1_.size = a_size;
      _loc1_.color = a_rgb;
      _loc1_.align = a_align;
      _loc1_.letterSpacing = 0.3;
      _loc1_.kerning = true;
      _loc1_.leading = 0;
      return _loc1_;
   }
   function dovAlign(a_u)
   {
      if(a_u == 1)
      {
         return "left";
      }
      if(a_u == 2)
      {
         return "right";
      }
      return "center";
   }
   function dovSetName(a_text, a_size)
   {
      this.dovName.text = a_text;
      this.dovName.setTextFormat(this.dovFormat(a_size,!this.bDovBoss ? Widgets.TrueHUD_InfoBarBase.DOV_INK : Widgets.TrueHUD_InfoBarBase.DOV_GOLD_INK,!this.bDovBoss ? "center" : this.dovAlign(this.uNameAlignment)));
      return this.dovName.textWidth;
   }
   // The name in Sovngarde, stepping down to the kind's least size and then cut with "..." to fit over the bar (beside the
   // damage counter when it shows)
   function dovFitName(a_text)
   {
      var _loc4_ = this.dovGeom();
      var _loc2_ = _loc4_.name;
      var _loc3_ = this.dovSetName(a_text,_loc2_);
      while(_loc3_ > this.dovNameMax && _loc2_ > _loc4_.nameMin)
      {
         _loc2_ = _loc2_ - 1;
         _loc3_ = this.dovSetName(a_text,_loc2_);
      }
      var _loc5_ = a_text;
      while(_loc3_ > this.dovNameMax && _loc5_.length > 1)
      {
         _loc5_ = _loc5_.substr(0,_loc5_.length - 1);
         while(_loc5_.length > 1 && (_loc5_.charAt(_loc5_.length - 1) == " " || _loc5_.charAt(_loc5_.length - 1) == ","))
         {
            _loc5_ = _loc5_.substr(0,_loc5_.length - 1);
         }
         _loc3_ = this.dovSetName(_loc5_ + "...",_loc2_);
      }
      this.dovNameSize = _loc2_;
   }
   function dovShowDamage(a_text)
   {
      var _loc2_ = this.dovGeom();
      this.dovDamage.text = a_text;
      this.dovDamage.setTextFormat(this.dovFormat(_loc2_.dmg,Widgets.TrueHUD_InfoBarBase.DOV_INK,this.dovAlign(this.uDamageCounterAlignment)));
   }
}
