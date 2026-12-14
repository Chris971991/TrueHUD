# Building Dovakarn's TrueHUD.dll

Branch `dovakarn/1.1.9-head-anchor` (from `dovakarn/1.1.9-lift-bars`, from TrueHUD 1.1.9 `2c7232f`). What it adds, all
in the floating info bar (`src/Widgets/ActorInfoBar.cpp`), the boss bar untouched:

- **`uInfoBarAnchor = 2`** (`WidgetAnchor::kHeadNode`): the bar is placed at the `NPC Head [Head]` node's world position
  plus `fInfoBarOffsetZ`, instead of `GetLookingAtLocation()`. Dovakarn's name plates are laid out from that node, and the
  looking-at point sits elsewhere by an amount that changes with the camera's angle, so the two drifted apart. An actor
  without that node falls back to the looking-at point.
- **`fInfoBarMaxDistance`** (game units, 0 = off) and **`bInfoBarRequireLineOfSight`**: a bar whose actor is further
  from the player, or out of the player's line of sight (asked at most every 0.12 s per bar), is hidden, not removed, and
  shows again once back in range and sight while TrueHUD still wants it. Both are off by default; a build with
  `-DTRUEHUD_DOVAKARN_DEFAULTS=ON` defaults them to 1000 and on (Dovakarn's, as its settings file cannot carry new keys).
  They can also be set in the `[ActorInfoBars]` section of the settings files.
- The `TrueHUD.esl` globals are also looked up as `TrueHUD.esp`, for load orders that load the plugin as an ESP.

## Build used by Dovakarn

- CommonLibSSE-NG: https://github.com/alandtse/CommonLibVR branch `ng` at `cab9f743f` ("fix: fix playercharacter and
  controlmap offsets", 24/12/2023), in `CommonLibSSEPath_NG`. It must be this commit or later: the commit before it
  (`d970ed21ea`) reads ControlMap's runtime data at 0xE8 on every AE build, but Skyrim 1.6.1130 and later have it at
  0xF0, and a DLL built on it crashes at the first menu (HUDHandler::ProcessEvent(MenuOpenCloseEvent), the
  contextPriorityStack read). TrueHUD 1.1.9's own DLL reads it as `cab9f743f` does (0xF0 from 1.6.1130).
- vcpkg `cb2981c4e03d421fa03b9bb5044cd1986180e7e4`, triplet `x64-windows-static`, static C runtime (so the DLL does not
  depend on the player's Visual C++ runtime version).
- Visual Studio 2026 (MSVC 14.51), CMake from Visual Studio:

```
cmake -S . -B build-mt -G "Visual Studio 18 2026" -A x64 ^
  -DCMAKE_TOOLCHAIN_FILE=%VCPKG_ROOT%\scripts\buildsystems\vcpkg.cmake -DVCPKG_TARGET_TRIPLET=x64-windows-static ^
  "-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded$<$<CONFIG:Debug>:Debug>" "-DCMAKE_CXX_FLAGS=/EHsc /MP /W4" ^
  -DCOPY_OUTPUT=OFF -DTRUEHUD_DOVAKARN_DEFAULTS=ON
cmake --build build-mt --config Release
```

The widget it pairs with is `swf/ffdec/BUILD.md`'s `TrueHUD_Widgets.swf` (its ActionScript calls are unchanged).
The sha256 of the DLL Dovakarn serves is in its commit message on this branch and in Dovakarn's player file list.

## Recent Loot (branch `dovakarn/1.1.9-loot-gold`, 8/11/2026)

Built the same way, from this branch (`src/HUDHandler.cpp`, `src/Papyrus.cpp`):

- **`DovakarnLoot.Quiet(float afSeconds)`**, a global Papyrus native (`scripts/source/DovakarnLoot.psc`, compiled to
  `Scripts/DovakarnLoot.pex`, which must ship with the DLL): no Recent Loot line is made for that many seconds (0 ends
  it). Dovakarn's multiplayer client calls it while it puts the server's saved inventory back into the player's (the login,
  a load, a character switch, a correcting pass), so the list shows only real arrivals, not the whole pack.
- **Container, barter and gift menus:** with `bRecentLootHideInInventoryMenus` on, what the player gains while one of
  them is open is held (the same item added up) and shown when it closes, instead of never.
- The item's name is copied into the HUD task (it was a view of a reference's display name, read a frame later).

Dovakarn's build: sha256 `aab6a799c6d055167a225299d84f8a2565178fee2aa63dc5048c4f4e21724c8e` (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`, as above). It pairs with `swf/ffdec/BUILD.md` step 4's `TrueHUD_Widgets.swf`.

## Health bars for anyone in a fight with the player (branch `dovakarn/1.1.9-health-bars`, 11/11/2026)

**Why.** TrueHUD adds a floating bar on a hit only when the hit actor `IsInCombat()`, and takes a bar away the moment its
actor is not. An enemy the game does not count as in combat (a still or unaware one, another player's copy, an NPC another
game hosts) got no bar however often it was hit: proven in game on 11/11/2026, 12 Flames hits on a still hostile wolf,
health 100% to 59%, no bar. From `dovakarn/1.1.9-loot-gold`; `src/HUDHandler.cpp`, `src/Scaleform/TrueHUDMenu.cpp`,
`src/Widgets/InfoBarBase.cpp`, `src/Widgets/ActorInfoBar.cpp`. Boss bars are untouched.

- **A fight with the player.** A hit event whose cause or target is the player itself (not a teammate) asks for the other
  actor's bar at once and marks it as in a fight (`HUDHandler::NoteActorFight`, `InfoBarBase::NoteFight`): for
  **`fInfoBarFightKeepTime`** seconds after the last such hit the bar stays whether or not the game counts the actor as in
  combat, and a combat end does not take it (`RemoveActorInfoBarOnCombatEnd`). A bar that was fading out is called back
  (one that was hidden when it began to leave, or has finished fading, is replaced by a fresh one). A dead actor's bar
  leaves as before. Whether hostiles or others show bars at all is still `uInfoBarDisplayHostiles` /
  `uInfoBarDisplayOthers` (0 = never). A keep time of 0 turns the whole rule off (TrueHUD's own behaviour). The time runs
  down by at most a quarter of a second a frame, so a stall (a loading screen) does not use it up.
- **Damage over time.** A burn or a poison raises a hit event when it is put on and none for its ticks. While the keep time
  runs, health falling to a new low (by 0.5 or more) counts as a hit landing, so the bar stays while the actor keeps losing
  health and for the keep time after.
- **`fInfoBarFightMaxDistance`**: an actor inside that keep time shows out to this range instead of `fInfoBarMaxDistance`
  (only when larger, and only while `fInfoBarMaxDistance` is on). Line of sight is still needed.
- **An attacker before its first hit** is TrueHUD's own `uInfoBarDisplayHostiles = 2` ("on combat start": the combat event
  with the player as its target adds the bar; 1 waits for a hit). Dovakarn serves 2 in its settings file.
- **A hidden bar's state runs on.** A bar hidden for range or sight used to stop being looked at, so one TrueHUD no longer
  wanted waited hidden and flashed up to fade out when its actor next came into range and sight. It is now treated as a
  bar off screen is: hidden in the movie too, removed unseen when it is no longer wanted, and it fades in (0.25 s) when it
  is back. A bar that is already leaving stays as it was, shown or hidden, until it is gone.
- **No 3D, no bar.** An actor with no 3D loaded has no point to draw at (TrueHUD used the world's origin): not drawn.
- **No menu.** The hit and combat handlers return when TrueHUD's menu is not there (they read through it).
- **The task queue** is taken under its lock before the tasks run (`HUDHandler::Process`); it was read and popped unlocked.

Defaults: 5 seconds and 3000 units with `-DTRUEHUD_DOVAKARN_DEFAULTS=ON`, 0 and 0 (off) without. Both can be set in
`[ActorInfoBars]` of a settings file.

**Threads.** The game's hit and combat events may come on any thread. As before they only read the two actors and queue a
HUD task under `HUDHandler::_lock`. Everything new (`_fightTimeLeft`, `_fightLowHealth`, `_bHiddenByRangeOrSight`) lives in
the bar's widget and is touched only on the thread that runs the menu (`TrueHUDMenu::AdvanceMovie`: the HUD tasks, then
each bar's `Update`).

### Two builds from one source

- **The build players get**: as "Build used by Dovakarn" above (`build-mt`). sha256
  `30d0a0c7ceebc2d58c6ad1cac76aeee4fa413b5a3fc752650858572c127bbb58`. It holds none of the dev build's code or strings
  (checked: no `dovBars`, `bInfoBarLog` or bar log text in the file, as ASCII or UTF-16).
- **The dev build**: the same command with **`-DTRUEHUD_DOVAKARN_DEV=ON`** added, in its own folder (`-B build-mt-dev`).
  It defines `DOVAKARN_DEV`, which the sources put the read-back and the bar log behind. sha256
  `8674cc00c31c197e80a725c26606027db7f539fffe65b196ecb6546ef37a1a71`. Never served: Dovakarn's dev tool puts it in the
  workshop game for a test session and puts the served one back.

Neither build has run in a game yet (built 11/11/2026 while in-game testing was on hold). Before serving: the load check in
Dovakarn's `docs/systems/nameplates.md` ("TrueHUD.dll: building it and proving it loads") and the readings listed there
under "Health bars in a fight".

### The bar read-back and the bar log (dev build only)

For finding out why a floating bar is missing without a picture.

- **`_root.dovBars`** in TrueHUD's menu movie (SkyrimPlatform: `Ui.getString("TrueHUD", "_root.dovBars")`), written only when
  it changes (`TrueHUDMenu::UpdateReadBack`):
  `m<menu mode: 0 hidden, 1 partial, 2 shown>,t<target's form id>,s<soft target's form id>,c<1: another plugin sets the targets>`
  then for each bar
  `|<actor's form id>:<a floating, b boss>:<widget state 0-5>:<target type 0-3>:<1 drawn, 0 not>:<why not>:<health %>:<fight>`.
  Widget state: 0 active, 1 hiding, 2 hidden, 3 leaving after a kill, 4 leaving, 5 removed. Target type: 0 target, 1 enemy,
  2 teammate, 3 other. Why not, the first that holds: `m` the whole menu is hidden, `r` out of range, `s` out of sight, `o` off
  screen, `h` its state is not active, `a` faded out, `-` nothing. Fight: 1 while the keep time after a hit between the actor
  and the player runs, 0 otherwise (new on this branch, added at the end). No bars: the head alone (`m2,t0,s0,c1`). An empty
  string: the DLL in the game is not the dev build.
- **`bInfoBarLog = 1`** in `[ActorInfoBars]` of a settings file (off by default): TrueHUD.log gets a line for every hit and
  combat event that involves the player or a teammate (who, with what, hostile, in combat, distance, has a bar), every
  target and soft target change, every bar asked for, added, removed or gone, every fight noted and every combat end, and
  each bar's read-back line (with `fight 0` or `fight 1`) whenever anything but its health changes.

The first diagnostic build (local branch `dovakarn/1.1.9-bar-readback`, `e1a93cd`, sha256 `ff849f82...`, no fix in it) was
loaded and read in the workshop game on 11/11/2026: that is where the proof above comes from.

## The server's fight feed and any new low (branch `dovakarn/1.1.9-fight-feed`, 12/11/2026)

From `dovakarn/1.1.9-health-bars`, built the same two ways (`build-mt` served, `build-mt-dev` with `-DTRUEHUD_DOVAKARN_DEV=ON`):

- **`DovakarnBars.Fight(Actor akActor)`**, a global Papyrus native (`scripts/source/DovakarnBars.psc`, compiled to
  `Scripts/DovakarnBars.pex`, which must ship with the DLL; `src/Papyrus.cpp`): the game server's word that akActor is in a
  fight with the player that this game raised no hit event for. Dovakarn's client calls it for another player's hit on the
  player (a copy's spell or swing never hits in this game), the player's heal on someone (the game's own gate refuses the
  caster's effect on another actor; the server lands it), and another player's hit on an NPC near the player. It adds or
  keeps the bar for `fInfoBarFightKeepTime` as a hit between the player and akActor does (`HUDHandler::NoteActorFight`),
  for the kinds the settings show at all (hostiles, teammates, others).
- **Damage over time counts every new low** (`InfoBarBase::UpdateInfo`): the keep time restarted only on a fall of half a
  point below the last low, so a weak dose's tail never counted (a Potent Poison's 1.5 points over 5 s on a 22-health wolf:
  the fight ended 3.46 s after the dose's last fall). Now a hundredth of a point (float noise only) is enough; a rise and a
  fall back to the old low still counts nothing.
- `DovakarnBars.pex` was compiled with the Creation Kit's PapyrusCompiler.exe against stubs of Form, ObjectReference and
  Actor (the workshop has no Package.psc; the script names only the Actor type): sha256
  `85df1298f5b8f085e93ab581861ede38f87b349a2195c24c93837dbf9b6fca5f`.

Dovakarn's builds: served sha256 `ede63e383f341c862b907202ffa60d2b21476957d7e0e9278bfe80b38895f357`, dev
`08e27355641f0cf44cb078d30ef786aa7ccef1be75b8fea96bb4852cc39161b3` (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`; environment `CompiledPluginsPath`, `CommonLibSSEPath_NG`, `VCPKG_ROOT`, Visual Studio
Community 2026's CMake).

## Only the bars an actor really has (branch `dovakarn/1.1.9-real-bars`, 23/11/2026)

From `dovakarn/1.1.9-fight-feed`, built the same two ways. A mudcrab's floating bar drew magicka and stamina under its
health; creatures with no magicka (wolves, bears, skeevers, horses) or no stamina should not draw that bar, decided from
the actor's own values, not a list (so modded creatures are right too):

- **`Utils::GetResourcePools(actor)`** (`src/Utils.cpp`): stamina when the actor's maximum (permanent plus temporary) is
  above 0; magicka when its maximum is above 0 and it can spend it (`Utils::CanSpendMagicka`): the player, a playable or
  face-generated race (players and humanoid NPCs), or an actor that knows a castable spell costing magicka
  (`CalculateMagickaCost` above 0) in its race's list, its added spells, or its own list through its template chain while it
  takes spells from a template; a leveled spell list counts. Leftover race magicka a creature can never spend is no pool
  (Skyrim.esm: MudcrabRace, FrostbiteSpiderRace and ChaurusRace start with 4, WolfRace, the bears, SkeeverRace and
  HorseRace with 0; DLC2SeekerRace and DragonPriestRace start with no stamina: what an NPC ends up with also takes its offsets and, with auto-calculated stats, its class and level, which is why the rule reads the actor, not the race).
- **`InfoBarBase::UpdateInfo`** hands it to the widget as `updateData`'s 19th value (1 magicka + 2 stamina), asking the
  spell part at most once a second per bar and only while the magicka maximum is above 0. The widget
  (`swf/ffdec/BUILD.md` step 6) shows only those bars; an older widget ignores the extra value.
- **`Int DovakarnBars.Pools(Actor akActor)`** (`src/Papyrus.cpp`, `scripts/source/DovakarnBars.psc`): the same answer for
  Dovakarn's client, whose name plate lifts by the bars the widget shows. `Scripts/DovakarnBars.pex` must be the one
  compiled from this branch (it declares `Pools`); compiled with the Creation Kit's PapyrusCompiler.exe against stubs of
  Form, ObjectReference and Actor: sha256 `2e0859ffe49957f69e2a2f927d55b40638651a1078c9d3c86d47412fb5b677cf`.

Dovakarn's builds: served sha256 `ed79db719dc0d37aabe5a449bf2eb166f83684b7e6bc2aa3b9e67b69f1274553`, dev
`87c153cc510499decc4f94092f198f6dd10951279cdb46ee288c79797ba87918` (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`).

## Name plates lift only over a bar that is there (same branch, 24/11/2026)

Seen in game 24/11/2026 (Dovakarn's item 44 check): another player out of a fight had no floating bar (TrueHUD shows an
"other" only on a hit, `uInfoBarDisplayOthers`, and keeps it `fInfoBarFightKeepTime`), yet Dovakarn's name plate lifted
over them, because the client guessed TrueHUD's bars from its own rule (the crosshair taken as the target, and the
character's stamina and magicka). The client cannot see TrueHUD's state, so the build now says it, in both builds:

- **`_root.dovLines`** in TrueHUD's menu movie (SkyrimPlatform: `Ui.getString("TrueHUD", "_root.dovLines")`), written by
  `TrueHUDMenu::UpdateDrawnLines` each frame after the bars update, only when it changes: `v1`, then for each floating bar
  on screen `|<actor's form id, hex>:<lower lines it shows: 0, 1, or 2>`. On screen: TrueHUD's menu shown, the bar not
  hidden or removed (until the follow-up below: active only), not hidden for range or sight (`InfoBarBase::IsHiddenHere`), not off screen, visible in the movie and not faded out
  (alpha 1 or more), as the dev read-back counts "drawn". The lines are the widget's own `uDisplayedResources`, which the
  bar's lift follows. No entry: no floating bar on screen for that actor. Boss bars are not listed.
- Written on the thread that runs the menu (`TrueHUDMenu::AdvanceMovie`), under `_lock` like the dev read-back; read by the
  client through SKSE's `UI.GetString`, as the dev tool reads `_root.dovBars`. No new Papyrus function, so
  `DovakarnBars.pex` (2e0859ff...) and the widget (19acceaf...) are unchanged.

Dovakarn's builds: served sha256 `11292dafcf21ef1e0b906dda120478492c8fc4e1a971ef4a4858cc3fb23a447b` (1,184,256 bytes), dev
`8baddd9998541818960c594e2da2b6b69c52aafc3d2ba04c15a6dd7d007326e1` (1,197,568 bytes; the commit message of `225e287` and
the first copy of this line dropped a `d` and gave a 63-character hash) (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`). The served one holds `_root.dovLines` and none of the dev strings.

### Follow-up: a bar on its way out still counts while its fade is seen (same branch, 24/11/2026)

The first `UpdateDrawnLines` listed only bars in the active state. A bar leaves that state the moment it starts going
(hiding, its keep time run out, its actor killed), but the movie then fades it over 0.25 s at full lift
(`TrueHUD_InfoBarBase.as` `toggleVisibility` / `toggleWidget`), so the client's plate dropped back onto a health bar that
was still lifted. Now every bar except a hidden or removed one is listed while it is visible and its alpha is 1 or more;
the fade's own alpha ends the entry. A killed actor's bar already shows 0 lower lines (`targetKilled` moves them in), so
its plate settles with it. A bar hidden at once for range, sight or off screen is still left out (it is not drawn).

Dovakarn's builds: served sha256 `0228de58396b25b6aea2a8f0b2b04cde70e027e35e6df55c413cb0bde5bc8ebb` (1,184,256 bytes), dev
`3d73aa743dadc61433dde61856162a02f984c9aa8665e73d43405bde2f4d663f` (1,197,568 bytes) (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`). The served one holds `_root.dovLines` and none of the dev strings. `DovakarnBars.pex`
and the widget are unchanged.

## The bars in the look of Dovakarn's HUD (same branch, 24/11/2026)

Widgets only (`swf/ffdec/BUILD.md` step 7): the boss bar, the floating bars over heads and the standalone shout indicator
are drawn in Dovakarn's HUD look (a square bar on our well with a gold hairline edge and a dark halo, our health colour
with a lighter trail, the name in Sovngarde with a soft night behind it, our turned squares in place of TrueHUD's dragon
and soul indicators). TrueHUD's own clips still run every tween and value; the widget draws its own view from them each
frame, so every call the DLL makes and every value it reads back (`uDisplayedResources`, `_alpha` for `_root.dovLines`)
is unchanged. **The DLL is not rebuilt**: served `0228de58...` and dev `3d73aa74...` (`f470e59`) pair with this widget;
`DovakarnBars.pex` is unchanged. The widget's sha256 is `d14e085bf4ba8878859d9fc621a7a5440977292a19f6e4ee24904a780b9868a2`.

### Review: stacked boss bars, the frame's cost (same day)

Widgets only (`swf/ffdec/BUILD.md` step 7). Stacked boss bars never overlap: the boss bar's scale is held to
`DOV_BOSS_OFFSET / DOV_BOSS_REACH` (74 / 74), and Dovakarn serves `[BossBars] fMultipleBossBarsOffset = 74` in its
`MCM/Settings/TrueHUD.ini` (a setting the DLL already reads, so no DLL change). The view's tick returns at once for a bar
TrueHUD hides, writes a display property only when it changes, reads the name and damage only when TrueHUD changed them,
and compares its redraw inputs as numbers; the standalone shout view finds the boss bar in a list instead of walking the
container. `swf/ffdec-bars/harness/check.cjs` renders the harness and checks the floating bars' tops and feet and the
stacked boss bars' pixels. **The DLL is not rebuilt**: served `0228de58...` and dev `3d73aa74...` (`f470e59`) still pair
with the widget. The widget's sha256 is `39404d79e66a2791ea44ce9406444e54b46939bcf26067d476071c2ce1c57d53`.

## Boss bars kept for a noted fight (branch `dovakarn/1.1.9-boss-keep`, 29/11/2026)

From `dovakarn/1.1.9-real-bars` at `23b7515`, built the same two ways. Seen in Dovakarn's dragon fight check (round 7, 29/11/2026): the
boss bar of a dragon another game hosts went inside the fight, at the moment the dragon's copy left combat in this game (its own AI,
not the fight, decides that). TrueHUD shows a boss bar only while its actor is in combat and hostile (`InfoBarBase::UpdateInfo`) and
takes it at the combat's end (`HUDHandler::ProcessEvent(TESCombatEvent)`), so the bar followed the copy's flag, not the fight.

- **`DovakarnBars.Fight(akActor)` on a boss** (`src/Papyrus.cpp`; `CheckActorForBoss`, with boss bars on) now adds or keeps its BOSS
  bar (`HUDHandler::NoteBossFight`, `TrueHUDMenu::NoteBossFight`: added when it has none, called back while it fades, taken out and
  added afresh when it has faded or was hidden, as `NoteActorFight` does for a floating bar) and marks it in a fight
  (`InfoBarBase::NoteFight`) for `fInfoBarFightKeepTime`. Before, it asked for a floating bar, which a boss never shows while it has a
  boss bar. Anyone else: unchanged.
- **The keep time holds the boss bar:** `UpdateInfo` keeps a boss bar while it is in a noted fight whatever the actor's combat state
  (a teammate's never), the combat end leaves it (`RemoveBossInfoBarOnCombatEnd`), and `BossInfoBar::Update` runs the time down as
  `ActorInfoBar::Update` does (at most a quarter of a second a frame). Once it is out, TrueHUD's own rule decides again: the bar
  goes when the actor is out of combat. A killed boss's bar leaves as before.
- Dovakarn's client calls `DovakarnBars.Fight` on a dragon's copy once a second while its fight with the player stands (the hold in
  Dovakarn's `sync/flyingCopy.ts`, 30 s after the last word), so the bar stays for the fight and 5 s after.

`DovakarnBars.pex` and the widget are unchanged (no new Papyrus function). Dovakarn's builds: served sha256
`db12557b9b0e76e8eac92ccefe9352113ccf382ff0772161c043c60f9852301d` (1,186,816 bytes), dev
`eb6ba624dc69200f46db17fb90d4dce403b9cf89ac35f82d39c8423460d967f8` (1,201,152 bytes) (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`). The served one holds `_root.dovLines` and none of the dev strings. Not yet run in a game.

### Follow-up: a noted fight's boss bar whatever the boss's hostility (same branch, 30/11/2026)

Seen in Dovakarn's dragon fight check (round 10, 30/11/2026): the copy of a dragon another game hosts showed a FLOATING bar for the
whole fight, never its boss bar. Dovakarn holds such a copy at Aggression 0 (so its own AI never starts a fight), and it reads
`IsHostileToActor(player)` false, while `HUDHandler::CheckActorForBoss` refused any actor not hostile to the player, so
`DovakarnBars.Fight` fell through to `NoteActorFight`.

- **`HUDHandler::CheckActorForBoss(handle, a_bAnyHostility)`**: a second parameter (default false, TrueHUD's own rule) that skips
  the hostility part. The race, NPC, blacklist and location lists decide as before, and a dead boss, or an essential one bleeding out,
  is still refused.
- **`DovakarnBars.Fight`** asks it with `a_bAnyHostility` true, for anyone but a teammate or summon (`UpdateInfo` would take a
  teammate's boss bar at once): a boss by the lists gets its boss bar for the noted fight whatever its hostility. Every other path
  (a combat start, a hit) keeps TrueHUD's own rule.

`DovakarnBars.pex` and the widget are unchanged. Dovakarn's builds: served sha256
`5e873ba1a9e9cadd7d1e018937974a9d6e0099225111af0358b5428fab6e18fb` (1,186,816 bytes), dev
`616414b2c800d6b82725368757da713a79c40497ae8bed4b0a46acd68ad68ee3` (1,201,152 bytes) (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`). The served one holds `_root.dovLines` and none of the dev strings. Not yet run in a game.

## A row of effect icons under a boss bar (branch `dovakarn/1.1.9-boss-rows`, 13/12/2026)

Dovakarn's client draws small icons of what is on a character over its head. For a boss they belong with its bar (Chris 12/12/2026: "for
bosses, do you think their debuffs should stay with (under) their health bar?"), so the client needs to know where that bar is, and
the bars below it must make room.

- **`_root.dovBossBars`** (`TrueHUDMenu::UpdateDrawnBosses`, beside `UpdateDrawnLines`): `v1`, then `|<form id, hex>:<x>:<y>` for each
  boss bar on screen, in stage units: the bar's middle and the foot of its lower lines (the widget's `dovRowY`). Written only
  when it changes; a hidden, removed or faded-out bar is not listed.
- **`dovId`** on each boss bar's clip (`AddBossInfoBarWidget`): the actor's form id in hex, so the widget knows whose bar it is.
- **`_root.dovBossRows`**, read by the widget (`TrueHUD_BossBar.as`, `swf/ffdec/BUILD.md` step 8): `<row height>|<form id, hex>|...`, written by
  the client. Empty or not there: every bar stands as before.

`DovakarnBars.pex` is unchanged. An older widget has no `dovRowY`, so no bar is listed and the client keeps the icons overhead; an older
DLL writes nothing, with the same result.

The widget also lays the boss bars out itself, tight to what each shows: one alone, two to four in two columns of narrower bars (BUILD.md
step 8; Chris 13/12/2026: "look how much room it takes up", "stack them into 2 columns"). The DLL is the same: its offset only orders them.
 Dovakarn's builds: served sha256 `5ac36c767fa17c684d8afff1d1e2123b0569d8d52d498de27217ba56c35d9d5f` (1,190,400 bytes), dev
`feaed05faa17a96e6a5b7c3086e9be71c19919897f79f9663daea85822e9b3c5` (1,204,224 bytes) (CommonLibSSE-NG `cab9f743f`, `-DTRUEHUD_DOVAKARN_DEFAULTS=ON`, MSVC 14.52).
In game 13/12/2026: one to four dragons fighting, effect icons under each, two players: no fault seen.

## No magicka bar for a creature that only spits (branch `dovakarn/1.1.9-spit-bars`, 14/12/2026)

Frostbite spiders and chaurus have 4 magicka, dwarven spiders 5, and a spit that costs 3: they passed `CanSpendMagicka`, so a magicka bar
showed under them, emptied at a spit and was full again at once. `Utils::CanSpendMagicka` now gives a creature (no playable race, no
person's face) its magicka only from a maximum of 10 up (`kCreatureCasterMagicka`); the ones checked that cast (atronachs, wisps, spriggans,
ice wraiths) have 50 and more. People are as before. Widget and Papyrus unchanged.

Dovakarn's builds: served sha256 `2ec947ec3d5037f9e84eae9bfe3eb780670102157df6902ac4e7f1dbb09d1d12` (1,189,888 bytes), dev
`da209b5bd2a276987cbc88e500a3e0b9f3874b29339583a7552997c5d9a6a65c` (1,204,224 bytes) (CommonLibSSE-NG `cab9f743f`,
`-DTRUEHUD_DOVAKARN_DEFAULTS=ON`).

The first build of this branch (`d747056`, 1778f457...) had the limit in `GetResourcePools` alone: the name plate knew, the drawn bar
(`InfoBarBase.cpp`, which asks `CanSpendMagicka` itself) still showed magicka. Seen in game 14/12/2026 on a frostbite spider.
