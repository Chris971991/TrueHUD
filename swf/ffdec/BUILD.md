# Building the patched TrueHUD_Widgets.swf

The changes are in the widget's ActionScript sources (`swf/Widgets/TrueHUD_InfoBarBase.as`, `swf/Widgets/TrueHUD_InfoBar.as`
on `dovakarn/1.1.9-lift-bars`; `swf/Widgets/TrueHUD_RecentLootEntry.as` on `dovakarn/1.1.9-loot-gold`). The `.fla` files
need Adobe Animate to publish, so the shipped SWF is built from the released one with the free JPEX Free Flash Decompiler
(FFDec, https://github.com/jindrapetrik/jpexs-decompiler) instead, in two steps:

1. Start from TrueHUD 1.1.9's own `Interface/TrueHUD_Widgets.swf` (the file in the Nexus release of this commit,
   `2c7232f` "Version 1.1.9"), sha256 `f77fd1c2b891ecff4006eb958a5821e8b2523670562fb9b89ad9cdeb150bcd26`.
2. **The info bar** (`dovakarn/1.1.9-lift-bars`): `scripts/__Packages/Widgets/TrueHUD_InfoBarBase.as` and
   `TrueHUD_InfoBar.as` in this folder are FFDec's decompiled 1.1.9 scripts with the same change as the sources made to
   them (FFDec's compiler takes its own decompiled form; it cannot parse the original sources' `import` lines). Compile
   them in (FFDec 26.3.0):

   ```
   java -jar ffdec-cli.jar -importScript TrueHUD_Widgets.swf TrueHUD_Widgets.lift.swf swf/ffdec
   ```

   The result has sha256 `3ab0f616515fbaef85dffda0aba8ef3ab1db0b470bce75a76d3f5180e0195ee2`. Decompiling it again gives
   these two scripts back (FFDec writes `switch` endings its own way); every other script and every shape is unchanged.
   Another FFDec version compiles the same scripts with other register numbers, so it gives the same behaviour with other
   bytes.
3. **Recent Loot in Dovakarn's gold** (`dovakarn/1.1.9-loot-gold`): `swf/ffdec-loot/scripts/__Packages/Widgets/TrueHUD_RecentLootEntry.as`
   is FFDec's decompiled 1.1.9 entry script with the source's change: the item's name and count in `#F2DFAE` (Dovakarn's
   `gold-ink`) instead of the text field's white, set after each `htmlText`, and an icon the plugin left white
   (`0xFFFFFF`, its default for a kind with no colour of its own) tinted `#D9B25F` (Dovakarn's `gold`). Icons with their
   own colour and the pill behind the entry are unchanged. Compile it into step 2's file, and only it, so the info bar's
   bytes stay as shipped (FFDec 26.2.0):

   ```
   java -jar ffdec-cli.jar -importScript TrueHUD_Widgets.lift.swf TrueHUD_Widgets.patched.swf swf/ffdec-loot
   ```

   The result used by Dovakarn has sha256 `36c6cc0a0ec56b301aaa19b8aeb0096736bc4f60937e4dbd2bf5c5345a018e3d`. Against
   step 2's file, decompiling shows only `TrueHUD_RecentLootEntry.as` changed, and an XML dump of both (`-swf2xml`)
   differs in that class's one `DoInitAction` tag and nothing else.
4. **Recent Loot: grey icons, the same item merged** (`dovakarn/1.1.9-loot-gold`, 8/11/2026):
   `swf/ffdec-pickup/scripts/__Packages/Widgets/` holds FFDec's decompiled `TrueHUD_RecentLootEntry.as` and
   `TrueHUD_RecentLootList.as` (from step 3's file) with the sources' changes: an icon is plain, and drawn in `#D9B25F`,
   when its colour is less than 25% saturated (white and SkyUI's grey and metal shades), soul gems keeping their violet;
   the same item arriving while its line still shows adds to that line, which moves to the top and shows its full time
   again. Compile them into step 3's file (FFDec 26.2.0):

   ```
   java -jar ffdec-cli.jar -importScript TrueHUD_Widgets.patched.swf TrueHUD_Widgets.pickup.swf swf/ffdec-pickup
   ```

   The result used by Dovakarn has sha256 `6bbcd4071a2a8244d5be6d251071b4c08334f2b063b02387a0dd85a9a7f6ff9f`.
   Decompiling it again and step 3's file shows only those two scripts changed.
5. **Recent Loot in the look of Dovakarn's HUD compass** (`dovakarn/1.1.9-loot-gold`, 8/11/2026):
   `swf/ffdec-style/scripts/__Packages/Widgets/` holds step 4's two scripts with the sources' changes: TrueHUD's pill and
   its white half-outline (the unnamed clip at the entry's timeline depth 1) and the `ItemText` field are hidden; each
   line is drawn on a night band (`#0A0E13`, 0 to 62%) between two gold hairlines (`#9C8757` to `#D9B25F`, 0 to 80%)
   running out to nothing on the left and again past the icon, the name in Sovngarde Light 22 (the regular weight of
   the compass's font) with its count in `#F0EEE7`, Dovakarn's off-white (the kit's ink), with a heavy drop shadow, a long name stepping down to 21
   and then cut with "...", the icon (27) on a soft night disc, a plain or grey icon and gold coins in `#F0EEE7` (potions and soul gems keep SkyUI's colours); rows 40 apart. Every size is a
   unit of Dovakarn's own HUD movie (1.44 px at 1440p at UI Scale 100%), drawn at `_root.dovLootScale` TrueHUD units each:
   Dovakarn's client writes it into TrueHUD's movie from the screen and the player's UI Scale (0.72 at 100% on a screen
   1000 px tall or more, the widget's default when nothing wrote it), and the list scales every line and its row spacing
   by it each frame it changes. Compile them into step 4's file (FFDec 26.2.1), then embed the font the new text field
   asks for:

   ```
   java -jar ffdec-cli.jar -importScript TrueHUD_Widgets.pickup.swf TrueHUD_Widgets.style-scripts.swf swf/ffdec-style
   node swf/ffdec-style/add-fonts.cjs TrueHUD_Widgets.style-scripts.swf hudmenu.swf TrueHUD_Widgets.style.swf "Dov Sovngarde Light"
   ```

   `add-fonts.cjs` (Node 18, no packages) copies the named DefineFont3 tag, its DefineFontAlignZones and DefineFontName,
   byte for byte, from a donor SWF into the next free character id, exports it under its name and puts it after
   SetBackgroundColor; nothing else changes. The donor is Dovakarn's HUD Menu movie, `Data/Interface/hudmenu.swf`
   (sha256 `47e28b662b6588e479cad12718ff9e1627323431810eb393208f80aa173e15b0`), whose compass and notes draw this family: Sovngarde
   Light (Copyright (c) 2016, mjorka, mjorka.net, SIL Open Font License 1.1) as "Dov Sovngarde Light", printable ASCII, Latin-1,
   the curly quotes and the Russian alphabet. A font has to be inside this movie: TrueHUD's movie cannot reach the fonts
   of another movie, and Skyrim's font library (`fontconfig.txt`, `gfxfontlib.swf`) holds only Skyrim's faces.

   The result used by Dovakarn has sha256 `32ed673414c2f5cdcce3984843a5e582979debc421a951f7738913cb8f9fb50a`; the same
   commands give the same bytes again. Decompiling it and step 4's file shows only those two scripts changed.

   `swf/ffdec-style/harness/scripts/frame_1/DoAction.as` is an offline stage for the list (compile it with
   `-importScript` into any one-frame AS2 SWF of 1280 x 720): it loads the widgets beside it (FlashVar `scale` sets `_root.dovLootScale`) and adds six lines, a soul
   gem, a Russian name, a long potion, a potion, arrows and gold. Dovakarn renders it in Ruffle (the workspace's dovui
   `tools/render.cjs`); Ruffle has no `textAutoSize`, so TrueHUD's own file cuts a long name there where the game
   shrinks it.
6. **Only the bars an actor really has** (`dovakarn/1.1.9-real-bars`, 23/11/2026): `swf/ffdec-pools/scripts/__Packages/Widgets/TrueHUD_InfoBarBase.as`
   is step 2's script with the source's change (`swf/Widgets/TrueHUD_InfoBarBase.as`): `updateData` takes a 19th value,
   `a_pools` (1 magicka + 2 stamina; an older DLL sends none, read as both), from the DLL's `Utils::GetResourcePools`. A
   pool the actor does not have never shows (`applyResources`, called by `toggleResources` and whenever the pools or a bar's
   changed-from-full flag change); one pool alone shows in the lower line, so a magicka-only actor's magicka is drawn in the
   stamina bar in magicka's colours (`bLowerIsMagicka`, `setLowerColor`) and the bar lifts by one line
   (`resourcesYOffsetOne`) either way. Mode 1 keeps TrueHUD's rule for the bars the actor has (magicka changed shows both,
   stamina changed the stamina bar); nothing comes back after the target is killed. The boss bar shares the class and the
   rule. Compile it into step 5's file (FFDec 26.2, `C:\tools\ffdec`):

   ```
   java -jar ffdec-cli.jar -importScript TrueHUD_Widgets.style.swf TrueHUD_Widgets.pools.swf swf/ffdec-pools
   ```

   The result used by Dovakarn has sha256 `19acceafaf412ebfc34f95d75e47d804d786833bfb9bf34f7920c3c09c73296e`; the same
   command gives the same bytes again. Decompiling it and step 5's file shows only `TrueHUD_InfoBarBase.as` changed.

   `swf/ffdec-pools/harness/scripts/frame_1/DoAction.as` is an offline stage for the floating bar (compile it with
   `-importScript` into any one-frame AS2 SWF): it loads the widgets (FlashVar `widgets`), makes twelve bars (a full target
   from an older DLL, a person, a mudcrab with stamina only, a magicka-only creature, one with neither, others full and not
   full, pools changing, a kill) and after 90 frames reports each bar's lines shown, lower-line source, lift and colour
   through `ExternalInterface.call("dovTrace", ...)`. Run in Ruffle beside `TrueHUD_Assets0-2.swf` and `gfxfontlib.swf`.
7. **The bars in the look of Dovakarn's HUD** (`dovakarn/1.1.9-real-bars`, 24/11/2026; Chris on the stock boss bar over a
   dragon: "the boss bar isnt our style"): `swf/ffdec-bars/scripts/__Packages/Widgets/` holds step 6's
   `TrueHUD_InfoBarBase.as`, step 2's `TrueHUD_InfoBar.as` and FFDec's decompiled 1.1.9 `TrueHUD_BossBar.as` and
   `TrueHUD_ShoutIndicator.as` with the sources' changes (`swf/Widgets/`):
   - **Nothing of TrueHUD's art is drawn; everything it does still runs.** Each info and boss bar hides `Bars` (with every
     frame, outline, gloss, shadow and mask in it), `TargetName`, `DamageCounter`, `Indicator` and `IndicatorMask`, and
     draws `dovView` (depth 200) instead, which reads TrueHUD's own clips every frame: each `TrueHUD_Bar`'s `percent`, its
     phantom (`Phantom._visible` and its mask's scale: our trail), its `Flash._alpha` (our glow), the widths
     (`Bar._xscale`, tweened when a bar becomes the target), `Bars._y` (the lift by the lower lines), `Bars.Resources._y`
     (how far the lower lines have slid out), `Bars.Special._y`, `TargetName.text` and `_alpha`, `DamageCounter.text` and
     `_alpha`, `bLowerIsMagicka`, `bDisplayDamageCounter`. Every clip name, function and field the DLL calls or reads
     (`loadConfig`, `updateData` with the 19th value, `updateSpecial`, `setColors`, `flashAV`, `flashSpecial`, `isHidden`,
     `isReadyToRemove`, `cleanUp`, `uDisplayedResources`, `_alpha`, `setProgress`, `playFlash`) is unchanged, so
     `_root.dovLines` and the bar read-back count exactly as before.
   - **The look** is the HUD Menu's (`local-tools/dovui/hudmenu` `HudMeter`, DESIGN.md "The HUD Menu"): a square bar on
     `well` (`#1B232D`) with a 1-unit `gold-border` (`#9C8757`) edge and a dark halo (black 60%), filled with our health
     colour `#C8423C` lighter at the top, what was just lost in a lighter tint (60% to white), a glow in that tint on a
     flash. The lower lines share one well, magicka (`#4F7FD8`) over stamina (`#4FA45F`) split by a `gold-border`
     hairline, one pool alone in the lower line in its own colour (step 6's rule); they slide out from under the health
     bar as TrueHUD's tween does (masked at the bar's foot). The special bar (another plugin's, e.g. a stun meter) is the
     same line above the health bar in that plugin's colour, TrueHUD's default `#FFA600` drawn in our `amber` `#E9B25A`.
     The pools always draw in our colours whatever the settings say (they are the look); no level or teammate colour on
     the edge, no level, soul or dragon indicator.
   - **The boss bar**: 12 units tall, its ends marked by the kit's turned square in a turned square (`DovGfx.endMark`,
     gold and gold-bright), its name in Sovngarde Bold 26 `gold-ink` (`#F2DFAE`) with the HUD's heavy shadow, stepping
     down to 20 and then cut with "..." to leave the damage counter its place, the damage counter in Sovngarde Bold 22
     `ink` (`#F0EEE7`) at its alignment's end, all on a soft night (`#0A0E13`, an ellipse from 46% to nothing) so the name
     reads over a bright sky. Sizes are Dovakarn HUD units drawn at `_root.dovLootScale` TrueHUD units each (the value
     Recent Loot already uses: the player's UI Scale), so the boss bar keeps its look and its place next to our HUD at any
     screen and scale; the width is `fBossBarWidth` taken as TrueHUD units at 0.72. Name, resource and damage alignments
     follow the settings.
   - **The floating bar** over heads: 10 units tall at a fixed 0.72 (the name plates are laid out in TrueHUD's stage
     units, not the UI Scale), so the drawn bar is `fInfoBarWidth` (or the target's width) wide and reaches 3.6 TrueHUD
     units above and below its point; the lower lines fit inside the lift step 2 gives them (one line: 3.33 gap + 5 =
     8.33 units = 6 TrueHUD units, two: 12.33 units, about 9), so the stack's foot stays where the health bar's is.
     Dovakarn's name plates (`nameplates.ts` `BAR_FRAME_HALF`, `BAR_HALF_HEIGHT`) are laid out on that 3.6.
   - **The standalone shout indicator** (shown while a boss bar hides the compass): the widget is hidden and
     `dovShoutView` stands beside it in the same container (depth 1048000), at the nearest boss bar's right end past its
     turned square, following the widget's fade: a turned square on a soft night filling with `gold` from the bottom as
     the voice comes back, its edge `gold-bright` for 0.75 s when it is ready and blinking ember (`#F0624F`) for 1.2 s on
     a refused shout. It removes itself when the widget goes. The shout indicator inside TrueHUD's player widget is
     untouched (that widget is off in Dovakarn).
   - Left as TrueHUD draws them: the player widget (off: our HUD Menu draws the player's bars), floating combat text (off
     in TrueHUD's settings), and widgets other plugins add through TrueHUD's API (their own movies).

   Compile them into step 6's file (FFDec 26.2, `C:\tools\ffdec`), then embed the bold face the names use, as step 5 did
   the light one:

   ```
   java -jar ffdec-cli.jar -importScript TrueHUD_Widgets.pools.swf TrueHUD_Widgets.bars-scripts.swf swf/ffdec-bars
   node swf/ffdec-style/add-fonts.cjs TrueHUD_Widgets.bars-scripts.swf hudmenu.swf TrueHUD_Widgets.bars.swf "Dov Sovngarde"
   ```

   The donor is Dovakarn's HUD Menu movie (skyrp `client-deps/common/Data/Interface/hudmenu.swf`, sha256
   `5f99e40c616070320059797056a271538ae8f82c93845b78038f4154c6c14e2b`): Sovngarde Bold (Copyright (c) 2016, mjorka,
   mjorka.net, SIL Open Font License 1.1) as "Dov Sovngarde". The result used by Dovakarn has sha256
   `d14e085bf4ba8878859d9fc621a7a5440977292a19f6e4ee24904a780b9868a2` (143,774 bytes); the same commands give the same
   bytes again. Decompiling it and step 6's file shows only those four scripts changed.

   `swf/ffdec-bars/harness/scripts/frame_1/DoAction.as` is an offline stage (compile it with `-importScript` into any
   one-frame AS2 SWF of 1280 x 720): it places four boss bars (full and no lower lines, half with both, low with a long
   name and stamina alone, a special bar with magicka alone), seven floating bars (target, hostile, other, magicka alone,
   a trail, killed) and the standalone shout indicator as the DLL does, feeds them its calls each frame, drops health so
   the trail shows (phantom held 30 s), flashes one bar and refuses one shout (FlashVar `scene=sheet`), or stands one
   fight as in the game (`scene=scene`); FlashVar `scale` sets `_root.dovLootScale`. Before "ready" it reports through
   `dovTrace` each floating bar's lines, lift, drawn top and foot, and each boss bar's name as fitted. Render it in Ruffle
   at the screen's size with the movie in showAll (as the game stages TrueHUD's menu) beside `TrueHUD_Assets0-2.swf`,
   served from the page's own folder (the imports resolve against it).
