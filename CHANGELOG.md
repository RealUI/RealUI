## [4.5.1] - unreleased ##
### Summary ###
**Combat Text shows the damage of hits that were partly blocked, absorbed or resisted.** Until now such a hit showed only the word.

### Modified AddOns ###

  * RealUI
  * RealUI_Auras
  * RealUI_CombatText
  * RealUI_Config
  * RealUI_Dev

### Fixed ###

  * fix: **Combat Text: a hit that is partly blocked, absorbed or resisted shows its damage and the reduced part**, under "Damage taken". A hit that is avoided completely still shows only the word
  * fix: Combat Text: heals show the part that was absorbed, and a critical heal with an absorbed part is shown as a crit
  * fix: Combat Text: damage and healing numbers over your target follow the game's own setting. A change in Blizzard's options was undone at every login
  * fix: WoW Forever: the group finder eye stands small in the minimap's corner, as on retail, instead of large in the middle of the map. You can move it in Edit Mode. Existing accounts: type `/realui newdefaults` and apply "Queue eye on the minimap"
  * fix: "Cooldown layouts applied. Reload UI now to activate them?" no longer comes back at every login, and a new character gets the cooldown layouts of all its specs at once

### Changed ###

  * chg: Combat Text: numbers are shortened like those on the unit frames
  * chg: Combat Text: the switch for damage numbers on nameplates is gone, because the game no longer has that setting
  * chg: WoW Forever: the "Queue Eye" option on the Minimap page is gone, because Edit Mode places the eye now


## [4.5.0] - 2027-01-02 ##
### Summary ###
**RealUI's tooltip lines are back.** Titles and realms, class and reaction colors, guild ranks, the target line, transmog status, IDs and what your other characters hold had not shown since January. They are now added after Blizzard has drawn the tooltip, and whatever the game keeps secret stays as Blizzard shows it.

**Any button of RealUI's action bars can open your gear sets.** Tick a button under Action Bars > a bar > Gear set flyouts: it opens a column of your sets, also in combat, and its own action comes back when you untick it. Whether a set can be put on in combat is up to the game.

**A farm list beside the minimap in Farm Mode** counts items in your bags against an amount you set.

**RealUI's settings are translated.** The settings pages of RealUI, Auras, the Objective Tracker, the action bars and the nameplates are in ten more languages. The names in the hearthstone lists come from the game.

**RealUI Chat is new:** web addresses in chat can be clicked and copied, and channel names, the chat font, timestamps and class colors are on one page.

Aurora stays at 12.1.7.5.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Auras
  * RealUI_Chat
  * RealUI_CombatText
  * RealUI_Config
  * RealUI_Dev
  * RealUI_Nameplates
  * RealUI_Tooltips
  * RealUI_Tracker

### Added ###

  * add: **gear set flyouts on the action bars**: any button of bars 1 to 8 can open a column of your gear sets, by mouse or by its key. The button shows the set you wear, and the column opens in the bar's Flyout Direction. Escape closes the column, and out of combat so does a click elsewhere. The choice is saved per character, for all specializations
  * add: **a farm list** in Farm Mode: drop an item on the line beside the map and type an amount, or use `/farmlist <item link, ID or name> <amount>`. It counts your bags, each character has its own list, and Minimap > Farm Mode > Extras > Farm list switches it off
  * add: **RealUI Chat**, an addon of its own: a web address in chat is a link that opens a box to copy it from. Its page has short channel names ("[2]" instead of "[2. Trade - City]"), a font for the chat windows, and Blizzard's own timestamps and class colors. Web links are on, the rest starts as Blizzard has it. It does not filter chat, stands aside when Prat, Chattynator or BasicChatMods is on, and can be switched off under AddOn Control
  * add: a Queue block for the Infobar, shown only while you are queued or listed for something: the time in queue, or "Ready". Its tooltip has a line for each queue. Off by default, under Infobar > Blocks
  * add: on WoW Forever, "Show GCD Mark" for the swing timer: a mark one global cooldown before the swing lands. Off by default
  * add: on WoW Forever, "Show Auto Shot Window" for Hunters: a red zone over the last half second of the ranged swing, where moving delays the shot. Off by default
  * add: a "Name size" slider for enemy and for friendly nameplates
  * add: friendly NPCs show their title, such as "Innkeeper", under the name on their nameplate. "NPC titles" on the Friendly tab switches it off. "Friendly NPC nameplates", above it, is the game's own option, which must be on
  * add: Show IDs covers items, spells, auras, creatures and currencies as well as quests, and needs no reload
  * add: the settings pages, chat lines and prompts of RealUI, RealUI Auras, RealUI Tracker, RealUI ActionBars and RealUI Nameplates in German, Spanish, French, Italian, Korean, Brazilian Portuguese, Russian and Chinese

### Fixed ###

  * fix: **tooltips show RealUI's lines again**: name with title and realm, class and reaction colors, guild rank, level color, the unit's target, the faction icon (now beside the name and clear of the text), transmog status and what your other characters hold of a currency
  * fix: the title, realm and transmog options are back on the Tooltips page, and do something again
  * fix: if a layout switch fails, RealUI says so with a banner
  * fix: after a spec change tried in combat, RealUI no longer thinks you are in combat until a reload
  * fix: `/profilemgr restore` restores the backup, now with the settings of RealUI's modules, and asks for a reload. Backups are kept until you reload or log out, and `/profilemgr backup` says so
  * fix: `/perfmon gc` frees memory; it only counted before
  * fix: the "Expiring Duration" text of Cooldown Count says what the setting does, and "Fonts" is translated correctly in Simplified Chinese
  * fix: with RealUI ActionBars used without RealUI, the "key already in use" box shows its texts instead of their internal names
  * fix: Infobar blocks keep their places when others, such as mail, come and go or are switched off. If yours are mixed up already, drag them into place once
  * fix: combo points and soul shards are drawn from sharper art
  * fix: the tooltips of the Infobar's Guild and Friends blocks open after every login. Sometimes they needed a reload first
  * fix: the target frame no longer stays faded in combat when you pick the target after the fight has started

### Changed ###

  * chg: "Use Large HuD" is now called "Wide HuD", and its tooltip says what it does: it moves the unit frames apart and the bars a little lower, and makes nothing bigger. Your setting stays
  * chg: the three combat text boxes you can move are labelled "Healing received", "Damage taken" and "Avoided attacks and power gains"
  * chg: clearer wording on several settings pages, with fewer technical terms
  * chg: the artwork of Blizzard's rotation assistant on action buttons is 10% larger
  * chg: the Bindings Reminder is gone; it had not been able to show since Blizzard moved key bindings into the settings window
  * chg: `/tutorial` opens a window with five short steps, and `/tutorial help` lists useful commands. On a new account it opens once by itself after the setup. The old one showed its texts in a banner too small for them. The picture tour, broken since April 2025, is gone
  * chg: more than 3,000 lines of code nothing used were removed. No setting went with them

## [4.4.1] - 2026-12-26 ##
### Summary ###
**Party and raid frames show your HoTs and shields again.** With "HoTs/shields only" on, which is the default, the "My buffs" icons stayed empty.

A small fix release besides that: the Infobar's friends list respects Blizzard's streamer mode, a layout you picked yourself for a spec no longer stops later layout switches, and RealUI's Brazilian Portuguese texts load.

Aurora goes from 12.1.7.4 to 12.1.7.5: opening the guild bank's icon picker no longer gives an error, and the windows Blizzard changes in retail 12.2.0 and WoW Forever 1.60.2 are ready for them.

### Modified AddOns ###

  * RealUI
  * RealUI_Config
  * RealUI_Dev
  * RealUI_Skins
  * RealUI_Tooltips
  * Aurora

### Added ###

  * add: Aurora, for retail 12.2.0: skins for the training room, the house guestbook, the housing dashboard's Overview and Showcase tabs with their windows, the bar shown when you visit a showcase house, and the seasonal rewards icon of the Mythic+ window
  * add: Aurora, for retail 12.2.0 and WoW Forever 1.60.2: the auction house's gamepad parts are skinned

### Fixed ###

  * fix: **party and raid frames: the "My buffs" icons show your HoTs and shields again** with "HoTs/shields only" on, on WoW Forever for every rank of the spell
  * fix: the Infobar's friends list hides BattleTags and real names while Blizzard's streamer mode hides them
  * fix: with a layout you picked yourself for a spec, RealUI could stop switching layouts after login until a reload
  * fix: RealUI's texts are shown in Brazilian Portuguese on a client in that language, where they are translated
  * fix: quest IDs in tooltips are labelled "Quest ID", not "Item ID"
  * fix: Aurora: opening the icon picker for a guild bank tab no longer gives an error
  * fix: Aurora: the voice chat dropdown is skinned when you list a premade group
  * fix: Aurora, for retail 12.2.0 and WoW Forever 1.60.2: the guild bank with its new tab dropdown is skinned without an error
  * fix: Aurora, for retail 12.2.0: the friends, PvP and house settings windows no longer stop with an error, and their new parts are skinned: the season journey, the access dropdowns and the visit code controls
  * fix: Aurora, for WoW Forever 1.60.2: the flight map shows its map, and the new bank window is skinned

### Changed ###

  * chg: the title, realm and transmog options on the Tooltips page are hidden, because they have done nothing since January. Your choices are kept, and the options come back with the tooltip lines they switch. Show IDs says it covers quest IDs only for now
  * chg: two libraries nothing used any more, LibStrataFix and LibObjectiveProgress, are gone


## [4.4.0] - 2026-12-23 ##
### Summary ###
**Every RealUI setting now has one place, in one window.** The `/realui` bar stays, and its icons open their page in that window; `/realadv` opens it on a new Overview page that says what is where. Your settings are kept. Each page says who a change reaches, and RealUI asks for a needed reload once, when the window closes.

**Edit Mode can place and size the minimap**, on retail and WoW Forever. RealUI asks once whether to move yours over; until you say yes, nothing changes.

**The HuD's angled bars were rebuilt to keep every fill inside its bar.** The damage absorb starts where your health ends, with Blizzard's overshield glow for a shield that does not fit, and Rage and Energy no longer look the same on the Alternative Bar Style. **After a change of screen, the bars and the HuD you have not moved go to the new screen's defaults.** The Infobar, the action bars and the cooldown numbers now use the fonts picked on the Appearance page, so their text looks a little different for everyone.

**Check auto-repair after updating:** a profile where ticking "Use guild funds" had switched auto-repair off without saying so reads as on again. If you switched auto-repair off yourself, it stays off.

Aurora goes from 12.1.7.3 to 12.1.7.4: the tabs of the talents and spell book window are skinned, and the friends, transmog, housing and professions windows have the same flat tabs. The customer crafting order window is skinned in full.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Auras
  * RealUI_Bugs
  * RealUI_Config
  * RealUI_Dev
  * RealUI_Inventory
  * RealUI_Nameplates
  * RealUI_Skins
  * RealUI_Tracker
  * Aurora

### Added ###

  * add: **an Overview page** with what is on which page, and buttons for Display Setup and AddOn Control. `/realadv` opens it
  * add: **a "Saved for" line at the top of each settings page**: this layout, this character, or every character
  * add: **the minimap moves and sizes in Edit Mode**: drag the Minimap box and set its Size, and the info lines, button box, world markers and the other pieces around the map follow, turning to face the screen as the box crosses its middle
  * add: **a one-time prompt moves an existing minimap over**: its corner stays where it was, its size goes to the nearest Edit Mode step, and the UI reloads. "Later" keeps everything as it is; the same step is under Minimap > Position in RealUI's options. There is no way back once you have moved over
  * add: on retail, moving over also puts the group finder eye on the map in a layout where it was never moved
  * add: **aura icons show the stack count top left and the timer bottom right**, so more of the icon is visible. Auras > All rows > "Stack count and timer" brings the old places back
  * add: RealUI, RealUI ActionBars and RealUI Nameplates each have an entry in Blizzard's Options > AddOns from login on, with a button that opens their settings
  * add: nameplate settings that had no control: the enemy cast bar's height and colors, the reaction colors, "Execute (in combat)", the power bar switch, and a Font tab
  * add: "HuD Horizontal" on the HuD page, a Combat Fade tab for the cast bars, and "Anchor To" for the class resource bar
  * add: "Use the account default" for the raid and party position and for the boss and arena position
  * add: "Re-apply cooldown presets (all specs)" on Auras > Cooldown Manager
  * add: the setup wizard can be closed with an X. Closing a re-run leaves the character set up as it was
  * add: settings that are greyed out say why

### Fixed ###

  * fix: **the HuD's angled bars keep their fill inside the bar's shape at every value**: a nearly empty or nearly full health, power or cast bar no longer sticks out past its border, including a channel running out (such as Fishing) and the first moment of a cast
  * fix: every angled bar's fill is drawn off the pixel grid like its border, so no bar stands a pixel taller than its frame (the cast bars had this since 4.3.0)
  * fix: **the damage absorb starts where your health ends**, after any incoming heal, and covers at most your missing health. A shield bigger than that, or any shield at full health, shows as Blizzard's overshield glow at the bar's full end instead of covering the health bar
  * fix: **Rage and Energy no longer look the same on the Alternative Bar Style**: Rage, Runic Power, Fury and the other powers that start empty colour what you have, while Energy, Mana and Focus colour what you are missing, as health does. On the standard style every power colours what you have
  * fix: health and power bars ease to a new value again, enemies included; the smoothing setting had stopped taking effect
  * fix: the incoming heal bar starts flush on the health fill's slanted edge on the pet and focus target frames
  * fix: the Alternative Bar Style's red is no longer dimmed by the bar's own background drawn over it
  * fix: **after a change of screen (a new monitor, windowed mode) the bars and the HuD you have not moved go to that screen's defaults**, and back when you go back. What you moved stays, and a chat line tells you
  * fix: windowed mode on a 1080p screen no longer switches both layouts to the small HuD for good. If yours is small and you never chose that, tick "Use Large HuD"
  * fix: `/hudsize` and `/hudoptimize` no longer save a third size that RealUI has no positions for
  * fix: a display preset sets the scale for both layouts when your Skins profile switches by spec, and the Infobar gets its scale after a `/reload` in combat
  * fix: **the Infobar, the action bars and Cooldown Count use the fonts picked on the Appearance page.** By default that is Roboto Condensed on the Infobar, key bindings and counts, and Roboto for macro names and cooldown numbers. A font you picked for the Infobar itself is kept
  * fix: **"Use per-character EditMode layout" gives the character layouts of its own**, and asks whether they start as copies of the account's or from RealUI's defaults. Before, what you moved on it moved on every character. If you already had it on, switch it off and on again
  * fix: `/realui editmode reset` on such a character no longer turns the account's layouts into that character's
  * fix: **auto-repair: ticking "Use guild funds" first on a fresh profile no longer switches auto-repair off**
  * fix: a repair mount this character cannot use falls back to the faction's own, and "None" stays None
  * fix: the Infobar's durability and calendar alerts are drawn at a readable size, and come back after a repair or answered invites. Only a click on their close button keeps them away
  * fix: picking a hearthstone for the Infobar works at once, without a reload
  * fix: the Infobar's currency block does what its hint says: its clicks work while the Infobar is locked
  * fix: the Alt Power Bar's size and position change at once, without an error
  * fix: the class resource's Width and Height are saved as numbers, and changing them for a bar such as Stagger no longer errors
  * fix: arena trinket announcements reach instance chat after you pick it in the settings
  * fix: the action bars' vertical position no longer creeps by half a pixel each time you set it
  * fix: the stance column and the extra action button move at once after a Free drag or when a centre bar is switched on or off
  * fix: with Masque installed, action bar icons and borders keep the size of their buttons
  * fix: errors about a cooldown on Blizzard's own hidden action bars, such as `MultiBar7Button2Cooldown:SetCooldown()`
  * fix: the minimap's Farm Mode and minimize buttons say no in combat, where they could end up out of step with the map
  * fix: **the Skins profile picker switches the Skins profile only**, both profile pickers list only profiles that exist, and a Skins profile without a scale of its own keeps the one in use instead of shrinking a high-resolution screen
  * fix: the AddOn list's Sets button shows again; Save replaces the whole set, New always makes a new one, a name in use is refused and Delete asks first. A set switches addons for the character picked in the list's own dropdown, no longer for every character
  * fix: Inventory: deleting a filter asks first and says its items lose their filter; Auto Sell Junk is greyed out, with the reason, while the Junk filter is off; each filter has its own line on the page
  * fix: switching Mirror Bar off brings Blizzard's breath and fatigue bars back without a reload
  * fix: `/resetFrames` keeps the reset
  * fix: safe mode (`/compat safemode`) ends after a reload and switches back on only what it had switched off
  * fix: the `/realui reset` question says what "This Character" resets
  * fix: `/findSpell` looks for the spell you type
  * fix: the error window no longer fails on an entry that has no count or time
  * fix: the Communities window shows its background while you drag it, and no longer prints "CommunitiesFrameMover" in chat
  * fix: Aurora: opening a profession from an action button in combat is no longer blocked
  * fix: Aurora: the customer crafting order window, its order form, My Orders and the quality dialog are skinned in full
  * fix: Aurora: the house editor's storage panel and side panels were almost see-through; they now have the opacity of the other windows
  * fix: Aurora: the tab and page of the What's Training? addon show in the spell book
  * fix: Aurora: the Personal Resource Display and the vehicle bar's health and power bars are skinned without any Aurora code in Blizzard's updates of them

### Changed ###

  * chg: **one settings window with every page.** HuD > Other is now HuD, and its Action Bars tab is Action Bars > Layout. Core, Display and UI Tweaks are split into Infobar, Minimap, Appearance (Skins before), Frames and positions, Extras and Components. The full list of moves is in the Known Issues
  * chg: settings that stood in two places have one: Anchor Width above the unit tabs, the boss and arena frames' position and gap on a "Boss and arena" tab, and the aura placement on Auras > All rows
  * chg: **bar 6 (Razer Naga) has one switch for both layouts**, on Action Bars > Layout. `/naga` and the setup wizard use the same one
  * chg: **a setting that needs a reload asks once, when the window closes**, and after the fight if you are in combat. `/rab`, `/rnp` and the setup wizard do the same
  * chg: Draggable Frames is one switch for all characters
  * chg: the setup wizard's bar arrangement and repair mount reach both layouts
  * chg: entering combat closes the settings window when `/realadv` opened it too
  * chg: once the minimap is moved over to Edit Mode, RealUI's own Position Scope, Size, Scale, X Offset, Y Offset and Anchor To options are gone. Farm Mode keeps its own spot and options
  * chg: a new account's minimap is on Edit Mode from the start, at the top left
  * chg: "Edit Mode layouts: one spot per frame on both layouts" in `/realui newdefaults` no longer includes the minimap
  * chg: **focus and target-of-target health bars are parallelograms**, both ends slanted the same way, and the focus cast bar with them
  * chg: config mode shows each cast bar at a fixed 6 of 10 instead of the last cast's leftover fill
  * chg: the cast bars' Reverse toggle reads "Reverse fill"
  * chg: clearer names, such as "HuD Vertical", "Top Bars Vertical", "Stance Bar Position", "Infobar and Config Bar Scale" and "Skin the World Map" (before, "Disable World Map Skin"). The new and changed texts on the HuD pages are translated into the ten other languages
  * chg: RealUI_Bugs still switches off BugGrabber, BugSack, Swatter and ImprovedErrorFrame, and now says so in chat with how to keep yours
  * chg: `/realui` with a word it does not know lists the ones it does
  * chg: settings that did nothing under RealUI are gone: "Colored when full", Hide raid filters, Reverse percent, Multi-tip, the minimap's Fade out Coords and the X and Y Offset of its information lines, Frame Mover's World State, ten Skins switches (bags, banks, loot, chat, chat bubbles, chat bubble names, tooltips, character sheet, main menu bar, fonts) and Frame Opacity
  * chg: the two switches for changing layout or profile by specialization are gone; they did not stop the change
  * chg: `/framemover`, `/configmode` and `/resoptimizer`, which did nothing, are gone
  * chg: Aurora: **flat tabs on the talents and spell book window**: Specialization, Talents and Spellbook along the bottom, the spell book's categories, and on WoW Forever the talent trees and the spell book's icon tabs. The open tab has a white label, an open icon tab an outline in your highlight colour
  * chg: Aurora: the tabs of the friends window, transmog, the house editor's storage, the housing dashboard and the whole professions window have the same flat tabs
  * chg: Aurora 12.1.7.3 to 12.1.7.4


## [4.3.3] - 2026-12-13 ##
### Summary ###
**Blizzard's damage meter gets a spot beside bar 6** instead of over the objective tracker, and RealUI offers to move it there when bar 6 ends up covering it. **A linked raid block of six or more groups steps aside** for bar 6 and the meter. **The HuD player frame shows your level and name**, and in a raid your group, such as G6. **Class resource points turn white at max**, for every class with points, as an option that is on by default.

Party and raid frames switch when the group changes in combat. A party with no one else in it now hides the party frames, unless you turn on the new "Show party frame when alone in a group" option. RealUI nameplates keep Blizzard's soft-target icon and widget bars, and show an eye on units that see through stealth. A kicked cast clears from the HuD cast bar. Shift-clicking an item into "Create a new filter bag" makes a filter for that item.

Aurora goes from 12.1.7.2 to 12.1.7.3: the loot window and the bags keep their border on retail and Forever, and the Collections tabs are skinned again on retail.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Config
  * RealUI_Inventory
  * RealUI_Nameplates
  * RealUI_Skins
  * Aurora

### Added ###

  * add: **the Edit Mode template puts Blizzard's damage meter 13 right of bar 6**, or in bar 6's place when bar 6 is off, instead of over the objective tracker. With RealUI ActionBars off it stands right of Blizzard's main bar on retail. Existing layouts get it from the "Damage meter beside bar 6" item in `/realui newdefaults`, which also resets the meter's size and style
  * add: **when bar 6 covers the damage meter**, after a stance bar pushes it along or you drag it, RealUI offers to move the meter beside it and reload. "Not now" is remembered for that spot of bar 6
  * add: **the HuD player frame shows your level and name** above the health bar's outer end, as the target frame does, and your raid group (G1 to G8) under the bar in a raid. The PvP timer follows the name
  * add: **class resource points turn white at max**: combo points, holy power, chi, arcane charges, soul shards (at the whole max), essence, Maelstrom Weapon and Death Knight runes. A "White at max" toggle on the class points page, on by default. On WoW Forever the Maelstrom Weapon points turn white in combat too, drawn by Blizzard's aura engine
  * add: "Show party frame when alone in a group" option for the party frames, off by default (see the party frames fix below)
  * add: RealUI nameplates show an eye after the name of a unit that sees through stealth (a Vigilant aura, "Heightened stealth detection"), such as WoW Forever's city guards. A "Stealth detection" toggle under the nameplates' Enemy markers, on by default. Most mobs detect stealth by level and show no eye
  * add: shift-clicking an item into "Create a new filter bag" makes a filter named after that item and puts the item in it

### Fixed ###

  * fix: **a linked raid block of six or more groups steps aside for bar 6 and the damage meter** instead of running under them
  * fix: **party and raid frames switch when the group changes in combat.** They now follow whether party or raid members exist, so a party with no one else in it hides the party frames unless "Show party frame when alone in a group" is on
  * fix: RealUI nameplates keep Blizzard's soft-target icon and the widget bars of ordinary nameplates
  * fix: a kicked cast clears from the HuD cast bars at once, and the GCD bar comes back after it
  * fix: the GCD cast bar shows the instant that started it, not the last spell you hard-cast
  * fix: "Class Colored Names" repaints the HuD name texts at once, no `/reload`
  * fix: the HuD config's position sliders no longer reach past the screen on 4K and other high-resolution screens: their range is in UI units, not physical pixels
  * fix: the Accept and Cancel buttons of RealUI's confirm popups are drawn flat by Aurora, not Blizzard's red buttons
  * fix: Inventory config: a filter's position box ignores an item link or other text, and Enter on an unchanged number no longer throws a stack overflow
  * fix: Inventory config: "Create a new filter bag" ignores an empty or blank name
  * fix: Aurora: the loot window and the bags keep Aurora's border on retail and Forever, where Blizzard's corner cropping put its corner art back on every resize
  * fix: Aurora: the Crafting Results window's backdrop is less see-through, at least 0.9
  * fix: Aurora: the damage meter's arrows no longer error in a raid or dungeon
  * fix: Aurora: the Collections journal's bottom tabs are skinned again on retail

### Changed ###

  * chg: Aurora 12.1.7.2 to 12.1.7.3


## [4.3.2] - 2026-12-12 ##
### Summary ###
A fix release. **Turning RealUI ActionBars off now offers to put Blizzard's action bars back** at Blizzard's default spots, with the micro menu, bags and experience bars, where they used to stay parked out of sight. **Delete Profile removes a profile from Core, the action bars and the skins together**, and never one that is active in any of them.

A Healing spec loads straight onto its layout at login, a reload in combat no longer leaves the bottom bars and the raid block low until the fight ends, and bar 6 sits 13 from the centre bars and from a stance column on the right. The bank dims items for a search again. On WoW Forever, the Enhancement shaman's Maelstrom Weapon points fill in combat. The Cooldown Settings window can be dragged.

Aurora goes from 12.1.7.1 to 12.1.7.2: the Cooldown Settings window, the professions Crafting Results window and the Loot Rolls and Report dropdowns are skinned.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Config
  * RealUI_Inventory
  * RealUI_Skins
  * Aurora

### Added ###

  * add: the Cooldown Settings window (`/cdm`) can be dragged and keeps its spot

### Fixed ###

  * fix: **with RealUI ActionBars off and no other bar addon loaded, RealUI offers to put Blizzard's action bars back** at Blizzard's default spots, and the micro menu, bags and experience bars with them unless you moved them yourself. It reloads the UI. Say No and they stay; `/realui editmode reset` does it later
  * fix: **Delete Profile removes the name from Core, the action bars and the skins**, and never deletes a profile that is active in any of them. The dropdown shows greyed when there is nothing to delete, instead of hiding
  * fix: a Healing spec loads straight onto RealUI-Healing at login instead of switching a second later
  * fix: a reload in combat no longer leaves the bottom action bars and the raid block low until the fight ends: the bar row uses the Infobar's settled height
  * fix: bar 6 at its automatic spot keeps 13 from the centre bars and steps past a stance column on the right of them
  * fix: RealUI's Edit Mode layouts hide action bars 2 to 8 with Blizzard's visibility setting and give every action bar a horizontal orientation, so Blizzard's bars come back in shape when RealUI ActionBars is off
  * fix: bank items dim for the search again, and unsorted items in the bags and bank follow the search and cooldowns
  * fix: WoW Forever: the Enhancement shaman's Maelstrom Weapon points fill in combat, drawn by Blizzard's aura engine
  * fix: friends' class colours and the favourite star are set from the friends list's row callback, not inside Blizzard's row update
  * fix: the skins keep their stripe textures and the character slots their regions in RealUI's own tables, not as fields on Blizzard's frames
  * fix: Aurora: the Cooldown Settings window is skinned: its tabs, side tabs, search box, gear, layout dropdown, category headers and cooldown items
  * fix: Aurora: the professions Crafting Results window and its rows are skinned, and keep Aurora's border on retail, where 12.1.7 crops its bottom corners on every resize
  * fix: Aurora: the Loot Rolls window's encounter dropdown and the Report window's reason dropdown are skinned; the equipment manager's icon picker on retail and the group finder's Back to Group button too
  * fix: Aurora: WoW Forever's profession unlearn button draws Aurora's own cross
  * fix: Aurora: the chat edit box no longer errors on a loading screen for the Voice chat window

### Changed ###

  * chg: Aurora 12.1.7.1 to 12.1.7.2


## [4.3.1] - 2026-12-09 ##
### Summary ###
**Action bars 7 and 8 are added**, off by default, on pages 14 and 15, with the same options as bar 6. Numpad keys on every bar now show as N1, N+ and so on.

**The bank now opens as one bag.** Every purchased tab of the character or warband bank shows in one frame and is sorted through your filters, the same way as your bags. The sort button runs Blizzard's bank sort. A left-click on a tab icon shows only that tab's items, and hovering one dims the rest.

Each cast bar gets a **Width** setting and a **Center horizontally** button, and junk marks on items you cannot equip now apply to every character.

On WoW Forever, Feed Pet: Forever's and Horizon Suite's minimap buttons go into the button box, and Enhancement shamans see their Maelstrom Weapon stacks as a class resource.

Aurora stays at 12.1.7.1.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Bugs
  * RealUI_Config
  * RealUI_Dev
  * RealUI_Inventory

### Added ###

  * add: **action bars 7 and 8**, off by default, on pages 14 and 15, with the same options as bar 6, Free placement and **Reset position**. Their key bindings are Blizzard's bar 7 and 8 bindings
  * add: **the bank is one bag.** Every purchased tab of the bank type you have open (character or warband) shows in one frame, sorted through your filters like the bags. A bag that would run off the screen gets wider rows. The free slot count and the drop target use general bags first, so items do not land in a profession bag. Right-clicking an item into the bank no longer fights over which tab it goes to
  * add: bank tab icons: hover dims the other tabs' items; a left-click shows only that tab's items until you click it again; a right-click opens the tab settings, which can now be dragged. The tab icon picker offers every macro icon in a scrolling grid
  * add: the bank's sort button runs Blizzard's bank sort, with its confirmation, for both bank types
  * add: a **Width** input for each cast bar beside Scale, 50 to 600; the default keeps today's width (230, focus 126)
  * add: a **Center horizontally** button for each cast bar: anchored to the screen at X 0, its height kept
  * add: WoW Forever: Maelstrom Weapon stacks as the Enhancement shaman's class resource (up to 5). On retail the shaman page says Maelstrom Weapon is tracked for Enhancement only and Elemental's Maelstrom is on the power bar
  * add: the filter bag menu (Ctrl+Alt+Right-click an item) is named in the bag settings tooltip and in the new filter bag description
  * add: `/realui newdefaults` shows the release each item changed in, newest first

### Fixed ###

  * fix: inventory filter positions stay 1 to N: an item dropped in a filter's position box no longer saves an empty position, and a delete renumbers the rest. Saved positions broken before are repaired at load
  * fix: aura timers round to the nearest minute, hour or day instead of cutting down, so a fresh 1h 59m buff no longer reads "1h"
  * fix: the Infobar bag block counts only general bags, not soul, ammo, reagent or other special bags
  * fix: bags lay out again when an item loads after the layout, so no item icons stand off the grid
  * fix: WoW Forever: the minimap button box collects Feed Pet: Forever's button, and Horizon Suite's, which is made after the box first looks; the box looks again 2 seconds after each loading screen

### Changed ###

  * chg: **junk marks on items you cannot equip are permanent and account-wide**, kept by item ID; gear keeps the per-slot mark, so marking one copy never sells a better one. Existing marks move over when their slot is next seen
  * chg: numpad hotkeys show as N1, N+ and so on, on every bar
  * chg: the inventory's column height defaults to 70% of the screen height, was 50%. A height you set yourself is kept
  * chg: BugGrabber 12.1.3 to 12.1.4


## [4.3.0] - 2026-12-05 ##
### Summary ###
A layout and aura release, built from kubalibre's layout blueprint. **Raid and party frames sit between your action bars** and follow them: the block grows to both sides as the raid grows, moves when the bars move and keeps clear of a stance bar. "Left side" is the other choice. **Boss and arena frames stand next to your target**, party frames default to a row, and the space between the top and bottom bars is the same on both layouts, as is the spot of each Blizzard frame in the two Edit Mode layouts. The Cooldown Manager's icon rows stand in one stack below the screen centre.

**Your buffs and debuffs, and the aura rows of every unit frame, are drawn by RealUI_Auras** and set on the new Auras page: above the player frame or at Blizzard's spot at the top right, a row of six for private auras, a hide list and a row arrangement per row, and the option to leave out buffs the Cooldown Manager already shows. **Action bars can be placed freely** by dragging them in Edit Mode, and **the stance bar can stand as a column** beside the centre bars.

An existing account gets the new layout through `/realui newdefaults`, which opens once per account with the six 4.3.0 items; nothing moves until you tick it. The setup wizard asks only the per-character questions on a later character.

Aurora goes from 12.1.7.0 to 12.1.7.1: its buttons no longer carry Aurora's state on Blizzard's frames, and the quest, loot, group finder, raid and other buttons that a protected update enables or disables are drawn without touching them. The trade window is skinned in full again and the damage meter is skinned.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Auras
  * RealUI_Bugs
  * RealUI_Config
  * RealUI_Dev
  * RealUI_Inventory
  * RealUI_Skins
  * RealUI_Tracker
  * Aurora

### Added ###

  * add: **raid and party frames with the action bars.** Party / Raid tab > **Raid and party position**: "With the action bars" (the default for a new account) centres the block between the bottom bars, on the bars' band, and keeps it there when you change the bar arrangement; "Left side" puts it at the left edge below the player frame. **Reset position** clears a drag. A note on the tab says when the space between the bars is smaller than the raid block
  * add: **boss and arena frames next to the target.** Unit Frames > Groups > Boss > **Boss and arena position**: "Next to target" (the default for a new account) or "Screen edge", with **Reset position**. Next to the target the column moves with the target frame, a drag saves an offset from it, and its debuff rows wrap inside the room beside it
  * add: **the Auras page** on the HuD config bar, with tabs for Player, Target, Focus, Target of target, Boss, Arena and the Cooldown Manager. **Your buffs and debuffs**: "Above the player frame" or "Blizzard's frames at the top right"; the rows are kept per layout
  * add: Auras: a row of six for private auras below the player frame, a hide list on every row (spell IDs or spellbook names), **Row arrangement** on the Player and Target tabs (stacked, buffs first, side by side), and **Reset this row**
  * add: Auras: **Leave out buffs the Cooldown Manager shows** on the Player tab, on by default. A buff a Cooldown Manager viewer set to Always visible already shows is left out of your buff row, and the row splits into your own buffs and others'
  * add: **Bar Placement: Free.** Other > Action Bars > Position > **Bar Placement** "Free" lets you place bars 1 to 5 one by one; "HuD Layout" stacks them as before. **Copy to** the other layout, **Reset**, and per-bar X and Y options
  * add: **bar movers in Edit Mode.** While Edit Mode is open (or after `/rab move`), each bar you can move shows a mover; a drop saves at once, and a drag is committed or cancelled when combat starts or the bars profile changes. Bar 6, the stance bar and the pet bar can be dragged in both placements and have **Reset position**; `/rab resetpos [1-5|6|stance|pet]`
  * add: **stance bar placement**: the old row, or a column left or right of the centre action bars, beside the lowest centre bar
  * add: the HuD config bar gets an **Action Bars** tab, built from RealUI_ActionBars' own options
  * add: the setup wizard: the Action Bar Layout step asks where the raid and party frames go and shows the Bar Placement in use; new **Party Frames** (party row and stance bar) and **Buffs and Debuffs** steps
  * add: the 4.3.0 items in `/realui newdefaults`, offered once per account: buffs and debuffs above the player frame, raid and party frames that follow the action bars, boss and arena frames next to your target, the same space between the bars on both layouts, party frames in a row, and Edit Mode layouts with one spot per frame on both layouts
  * add: HuD test mode shows a raid preview of 1 to 8 groups, the boss and arena column with cast bars, and labelled boxes for the aura rows
  * add: an **AddOns** Infobar block that lists the addon compartment
  * add: WoW Forever: the Infobar clock shows day or night as its icon
  * add: WoW Forever: the inventory shows the keyring as a Keyring section in the main bag, opened and closed with a key button in the bag header. It starts closed at each login, as Blizzard's keyring does
  * add: Addon Control gets a **Grid2 Reset** that writes RealUI's Grid2 profiles again
  * add: Aurora — the damage meter is skinned: flat header, background and bars, and a session window opened later is skinned too, without writing on the frame itself
  * add: Aurora — zone ability buttons, such as Dungeon Assistance in a follower dungeon, are skinned, also when the ability is already up at login
  * add: Aurora — WoW Forever: the equipment manager (set list, rows, New Set, icon picker, Equip and Save) and the Talents tab's search options dropdown are skinned
  * add: Aurora — a button API for skins built on Aurora (`Skin.SetButtonColor`, `Skin.GetButtonColor`, `Skin.SetButtonTextures`, `Skin.GetButtonTextures`, `Skin.GetItemButtonBorder`), the taint-safe button skin `Skin.TaintSafeFrameTypeButton`, and `Aurora.GetSkinFailures()`

### Fixed ###

  * fix: WoW Forever: the inventory's equipment-set filter no longer calls an API that crashed the client
  * fix: WoW Forever: the Progress Watch builds the PvP rank title itself, since `GetPVPRankText` is not available
  * fix: after a profile change the loot roll frame no longer lists every group loot roll twice
  * fix: raid frames of 26 and up stand right of the stance bar instead of over it, and the linked raid block decides its side again when the stance bar is resized
  * fix: the extra action button stands clear of a left stance column
  * fix: the RealUI game menu button does nothing in combat instead of a failed interface action
  * fix: modded frames go back to scale 1 when no scale correction applies, and the mod scale slider applies at once
  * fix: arena trinket icons follow the frame height on a layout switch
  * fix: the pet, focus, target of target and focus target frames get **Reset position** and undo once they are dragged or pinned
  * fix: the target cast bar no longer stands a pixel taller than the player's; the cast bar fill is drawn off the pixel grid like its border
  * fix: totem timers sit at the bottom of their icons, like the aura timers
  * fix: the aura sort names say what the sort does: "Default" is now "Time remaining", the old "Time remaining" is "Mine first, then time remaining", and "Name" is "Mine first, then name"
  * fix: a bag slot whose item has no ID yet is left out and the bags refresh again shortly, instead of an item load error
  * fix: a submenu near the right edge of the screen opens to the left of its parent instead of over it
  * fix: RealUI's Grid2 profiles are written when missing, from the wizard and on each profile change, never over existing ones
  * fix: the Infobar guild and friends tooltips rebuild after a failed hover and fall back on an unknown class, status or level
  * fix: the Infobar progress bars draw one thin line above the bar instead of two overlapping ones
  * fix: the AddOns block calls compartment handlers with Blizzard's arguments and keeps an addon's error to itself
  * fix: the module switched-off notice says where each module is switched back on
  * fix: RealUI_Bugs no longer registers `LUA_WARNING`, which 12.2 removes
  * fix: the setup wizard and character setup skip CVars the client does not have; the wizard sets `nameplateShowAll` on a first-time account only
  * fix: the HuD config bar sorts its tabs by order, so a new or missing tab no longer breaks it
  * fix: the "Anchor Extra/Zone ability to bar 1" and "Enable Razer Naga Action Bar" labels are no longer cut off
  * fix: the boss **Gap** slider holds its default of 15 and moves the column when it changes; the slider now goes to 30. A value stored before is kept
  * fix: the "Horizontal party layout" toggle sets both layouts
  * fix: the chat frame lands where the Edit Mode template puts it after the wizard's reload, with the Infobar module off too. On screens where the Infobar's height is a whole number, such as 1080p, chat sits one unit lower than before. With the Infobar module off on a HiDPI preset, applying "Edit Mode layouts" in the 4.3.0 round moves chat down about 36 units, to where it stands with the Infobar on
  * fix: the new-defaults window waits for the end of combat before it opens, and its rows grow with a wrapped label
  * fix: an action bar export from before 4.3.0 imports as HuD Layout
  * fix: Aurora — buttons keep their skin state in Aurora's own table instead of on Blizzard's buttons, and buttons that a protected update enables or disables are drawn on a frame of Aurora's own without writing onto them: the quest frame and quest popup, the loot window's close button, guild member remove and invite, the raid window's group buttons, slots and group frames, quick keybind mode, the game menu, Report, the ready check, the role poll, the override bar, talents and spell book buttons, the professions book's close button, the friends list invite button, Convert to Raid, the cooldown settings undo button, Recruit-a-Friend claim and link, and the group finder, dungeon finder, raid finder and arena skirmish buttons. RealUI_Skins uses the new button API
  * fix: Aurora — **the trade window is skinned in full again.** 12.1.5.5 moved your gold input, which Blizzard forbids addons to touch, and the error stopped the skin halfway; both gold fields stay where Blizzard puts them and the item slots follow below them
  * fix: Aurora — speech bubbles lose Blizzard's rounded border around Aurora's black fill, and an NPC's speech bubble no longer errors when its name is coloured
  * fix: Aurora — toast bands use the windows' frame alpha, and the New Recipe Learned and specialization toasts have square icons
  * fix: Aurora — expand/collapse buttons no longer error on a texture file ID the skin does not know
  * fix: Aurora — when the raid window is skinned late during combat, its groups are placed once combat ends instead of the move being blocked
  * fix: Aurora — the quest map no longer skins the quest frame's Continue button a second time
  * fix: Aurora — the Recruit-a-Friend rewards pane keeps its dark background
  * fix: Aurora — WoW Forever: the character frame's slot popout arrows are slim arrows on the slot side instead of large orange blocks, and the right column and bottom row no longer collapse

### Changed ###

  * chg: **the aura rows leave the HuD unit frames.** RealUI_Auras' six aura groups, `/realui resetauras`, the 20 aura options of the HuD unit frame pages and the Buffs positioner are gone; your HuD aura settings for the RealUI and RealUI-Healing profiles are carried to the Auras page once
  * chg: with "Above the player frame", Blizzard's buff and debuff frames are faded out (not removed); a change made in combat applies when combat ends
  * chg: boss and arena frames default to 140 x 28; their debuff rows stand on the outer side with 4 icons, and their buff rows are off by default
  * chg: party frames default to a row; an existing account's profiles keep the column at the first 4.3.0 login
  * chg: the space between the top and bottom bars is the same on both layouts (Vertical default -138); an existing account keeps its 4.2.x bar height once, where a profile stored none
  * chg: Edit Mode layouts: Blizzard's party and raid frames, the extra abilities, the talking head and the external defensives take one spot on both layouts; chat uses the same offset on both; the objective tracker moves 8 left; the 4K Desk preset no longer shifts chat and the tracker. The Cooldown Manager's three icon rows stand in one stack below the screen centre, one small gap apart, stacking from a fixed bottom by icon size, and Edit Mode's minimap entry goes to the top-left corner. The "Edit Mode layouts" item in the 4.3.0 round says which of your own positions it replaces
  * chg: the setup wizard shows only the per-character steps on a later character, labels the choices that apply to the whole account and writes only what you changed; Display Setup starts on the stored preset
  * chg: stance bar buttons default to 27, the main bars' size
  * chg: `/naga` and the wizard's Naga choice switch bar 6 on every layout and spec profile
  * chg: a bar option changed in combat says once that it applies when combat ends
  * chg: aura icons: the stack count moves to the top right, icons under 24 use the tiny number font, and the stack count, timer and totem timers get a stronger outline, thick on icons of 24 and over
  * chg: Masque is no longer an optional dependency of RealUI_Auras
  * chg: BugGrabber 12.1.1 to 12.1.3
  * chg: supported versions are 12.1.7 and WoW Forever 1.60.1
  * chg: Aurora — Blizzard's art is kept, on purpose, where the game redraws it on every update: the chat windows' scroll bar and jump-to-bottom button, the loot window's scroll bar, the group finder's search results scroll bar, the Recruit-a-Friend list's scroll bar, and the tab strips of the talents and spell book window
  * chg: Aurora — the marks Aurora kept on Blizzard's frames for its own bookkeeping (icon backgrounds, hook-once flags, tab and portrait marks, the chat edit box header hook) are kept in Aurora's own tables
  * chg: Aurora is bundled from its 12.1.7.1 release


## [4.2.9] - 2026-12-02 ##
### Summary ###
A compatibility release for WoW 12.1.7. **The queue eye stays on the minimap**: 12.1.7 made it an Edit Mode system anchored to the micro menu RealUI hides, so RealUI's Edit Mode layout now places it at the minimap's inner corner, where it can be moved in Edit Mode. Existing layouts get it through `/realui newdefaults`. The minimap's zone text plate stays hidden after loading screens, and bank tabs 7 to 9 are recognised.

Tooltips can now follow the cursor (Anchor to Cursor), contributed by KonigTX.

Aurora goes from 12.1.5.6 to 12.1.7.0, with fixes for the surfaces 12.1.7 changed: the PvP ready dialog, the professions book, mail and the character sheet.

### Modified AddOns ###

  * RealUI
  * RealUI_Config
  * RealUI_Inventory
  * RealUI_Tooltips
  * Aurora

### Added ###

  * add: **tooltips can follow the cursor.** Tooltips > Position > Anchor to Cursor, with the side (right or left of the cursor) and an X/Y offset. It moves the default tooltip (world units, unit frames, and action buttons while UberTooltips is on); tooltips that place themselves stay put. Off by default. Contributed by KonigTX (PR #126)
  * add: a `/realui newdefaults` item that puts the queue eye back on the minimap in existing Edit Mode layouts
  * add: Aurora — the buff tooltip and the loot history's item tooltip are skinned

### Fixed ###

  * fix: **the queue eye stays on the minimap on 12.1.7.** It is now an Edit Mode system anchored to the hidden micro menu, so RealUI's Edit Mode layout places it at the minimap's inner corner, at half size, and it can be moved in Edit Mode. WoW Forever keeps Blizzard's own placement. On retail the Queue Eye option is hidden, since Edit Mode now does that job
  * fix: the minimap's zone text plate stays hidden after a loading screen; 12.1.7 shows it again on every one
  * fix: bank tabs 7 to 9, added in 12.1.7, are recognised as bank tabs
  * fix: Edit Mode's action bar end cap is handed back to Blizzard with the rest of the bar cluster when RealUI's action bars are off; on 12.1.5 the same slot belonged to Loss of Control
  * fix: Alt+Click on a Battle.net friend in the Infobar's Friends block invites through their game account, so it works for friends on other realms
  * fix: Aurora — the PvP ready dialog and PvP popup are skinned again, on retail and on WoW Forever
  * fix: Aurora — the professions book is skinned again
  * fix: Aurora — mail inbox borders update when you change page and an invoice's total lines up, and RealUI's Open Checked works again, on retail and on WoW Forever
  * fix: Aurora — the character sheet's model background stays hidden when switching between Stats, Titles and Equipment Manager
  * fix: Aurora — the script errors window, the stable's pet list and the profession window's link button keep their skin

### Changed ###

  * chg: Interface 120107 for 12.1.7
  * chg: Aurora is bundled from its 12.1.7.0 release


## [4.2.8] - 2026-11-21 ##
### Summary ###
A maintenance release from a day of in-game checks against 4.2.7. **Joining a battleground no longer floods `GetHonorRewardInfo` errors** from the scoreboard, and **a player leaving no longer gets the raid frame manager's role filter blocked**: both came from Aurora skins writing onto Blizzard's frames, and both now draw on separate frames. On WoW Forever, **a master looter can assign loot from RealUI's loot window**.

On a 4K screen the install wizard no longer doubles the UI scale after Display Setup, and the High-Res names are clearer: the preset is now **Desktop 1440p** and the switch is **HiDPI (2x scale)**, which asks before doubling a scale that is already large.

Aurora goes from 12.1.5.5 to 12.1.5.6.

### Modified AddOns ###

  * RealUI
  * RealUI_Config
  * RealUI_Skins
  * Aurora

### Added ###

  * add: **WoW Forever: master loot works with RealUI's loot window.** Clicking a slot as master looter opens an Assign Loot menu (names in a party, class groups in a raid) with Request Roll; epic and better items ask before they are given

### Fixed ###

  * fix: **the install wizard no longer doubles the UI scale on a 4K screen** after Display Setup. It switched HiDPI back on after the reload, so the Desktop 1440p preset came out twice as large. A one-time repair turns HiDPI off where the chosen preset runs without it
  * fix: **the PvP stripe lights up for a flagged enemy player whose PvP state the game hides** from addons (in combat, in battlegrounds)
  * fix: the Mouse Trail tweak no longer errors on every update (12.1.0 removed the function it used)
  * fix: the Friends, Guild and Currency tooltips leave more space between columns, so values no longer run together
  * fix: the health bar background is the right width when Alternative Bar Style is switched on mid-session
  * fix: Aurora — joining a battleground no longer floods `C_PvP.GetHonorRewardInfo` errors from the scoreboard; the scoreboard and match results are skinned without writing onto Blizzard's frames
  * fix: Aurora — a player leaving a battleground or raid no longer gets the raid frame manager's role filter blocked; the manager's buttons keep Blizzard's look
  * fix: Aurora — the spellbook's settings button keeps its gear on retail

### Changed ###

  * chg: the Desktop High-Res display preset is now called **Desktop 1440p**, and the High Resolution switch is **HiDPI (2x scale)**; turning HiDPI on asks first when it would make everything about twice as large
  * chg: Blizzard's group loot roll frames are kept off through Blizzard's own event switch instead of by replacing Blizzard functions. A roll still running through a loading screen can also show Blizzard's roll frame
  * chg: Aurora — WoW Forever: the Progress Track window's reward track and Legacy Challenge cards are flat like the rest of the UI
  * chg: Aurora is bundled from its 12.1.5.6 release


## [4.2.7] - 2026-11-19 ##
### Summary ###
A maintenance release built from the WoW Forever launch report and two rounds of tester feedback. On Forever, **the bank's bag tabs show their bags** and take bags on and off, **level colours follow classic's grey level**, the Shaman totem bar no longer shows timers without totems, and Progress Watch shows PvP rank points. **Bags and the bank keep their dragged position** across reloads and relogs.

**RealUI's config windows are skinned again** on setups without another Ace3 addon, and the PvP and offline stripes on the player and target frames light up again.

New options: the mob's level on nameplates, combo points below the nameplate health bar (now the default), main action bars stacked 3-2-1, a Forever swing timer, a debuff-type colour on raid frames, and where the queue eye sits.

Aurora goes from 12.1.5.4 to 12.1.5.5.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Auras
  * RealUI_Config
  * RealUI_Inventory
  * RealUI_Nameplates
  * RealUI_Skins
  * RealUI_Tooltips
  * Aurora

### Added ###

  * add: **nameplates can show the mob's level** in front of its name, coloured by difficulty (Nameplates > Texts > Mob level). On by default on WoW Forever
  * add: **main action bars can stack 3-2-1**, with bar 1 lowest: HuD config > Other > Action Bars > Reverse Bar Order, and the Action Bar Layout step of the setup wizard
  * add: **nameplate combo points / class power can sit below the health bar**, and that is now the default; the castbar moves down to make room. `/realui newdefaults` offers it to profiles that chose Inside
  * add: WoW Forever: a swing timer beside the player cast bar, with a ranged bar for Hunters (HuD config > Cast Bars > Player > Show Swing Timer, off by default)
  * add: raid and party frames show a small square in the debuff type's colour for any Magic, Curse, Disease or Poison debuff, not only the ones you can dispel
  * add: Minimap > Information > Queue Eye: the group finder eye docks to the minimap corner or keeps Blizzard's Edit Mode placement, where it can be moved. WoW Forever uses Blizzard's placement by default
  * add: group loot rolls show a timer bar under the roll frame
  * add: RealUI's nameplates turn off when Plater, KuiNameplates or Threat Plates is loaded, as they already did for Platynator

### Fixed ###

  * fix: **bags and the bank keep their dragged position** across reloads, relogs and restarts, and `/realui resetinventory` puts both back at their defaults
  * fix: **WoW Forever: the bank's bag tabs show their bag**, its tooltip, and take a bag dragged on or off them; the first tab shows a backpack, and the tab settings window is no longer see-through
  * fix: **RealUI's config windows get the Aurora skin** when no other addon loads AceGUI before RealUI's config does
  * fix: **the PvP stripe on the player and target frames lights up** when flagged; the offline stripe had the same fault
  * fix: **WoW Forever: level colours on unit frames and tooltips follow classic's grey level**, so a mob that still gives XP is no longer grey
  * fix: WoW Forever: the Shaman totem bar hides slots with no totem down instead of showing stale timers
  * fix: WoW Forever: Progress Watch shows PvP rank points ("Rank 1 - Scout") instead of an honor level, and opens the PvP tab; the stray "nil" line in its tooltip is gone
  * fix: arrows and other stackable gear show their stack count in the bags, not an item level
  * fix: raid and party frames show AFK again
  * fix: HuD test mode no longer errors on WoW Forever
  * fix: the Infobar gold block shows your gold right after login instead of "0c"
  * fix: Infobar blocks all resize after combat, so a value that grew in combat no longer runs into the next block
  * fix: the Currency tooltip no longer shows the Guild tooltip's rank and note columns
  * fix: the minimap button box opens below the zone text and info lines instead of covering them, and leaves map pins (quest "!", mailbox and node icons) on the map
  * fix: the addon compartment stays inside the minimap when the map sits at the bottom of the screen
  * fix: WoW Forever: the minimap's day/night badge moves clear of RealUI's minimap buttons
  * fix: the nameplate quest and rare icons sit next to the name
  * fix: the reload prompt opens above the config windows instead of behind them
  * fix: the Friends and professions windows can be dragged again
  * fix: action bars refresh item cooldowns when bag cooldowns change and after loading screens
  * fix: turning a RealUI_Auras group off removes its icons at once
  * fix: Aurora — opening Legacy Challenges on WoW Forever no longer errors (`attempt to index field 'bling'`)
  * fix: Aurora — the trade window's gold fields no longer cover the first slot, and both names share a line
  * fix: Aurora — the Friends window is skinned throughout: cards, side tabs, the status dropdown, search box, list headers and the Add New Friend button
  * fix: Aurora — the quest details page, the spellbook's search suggestions and the Looking For Group buttons are skinned and aligned
  * fix: Aurora — WoW Forever: the Legacy Challenges page, the professions book, the recipe list headers and the flight map are skinned, and close buttons are back to 24 px

### Changed ###

  * chg: aura elements use oUF 14.3's `CreateAurasElement`
  * chg: Aurora is bundled from its 12.1.5.5 release


## [4.2.6] - 2026-11-09 ##
### Summary ###
A hotfix for WoW Forever dungeons. Inside a dungeon, Forever keeps unit GUIDs secret, and the range library RealUI bundles (LibRangeCheck-3.0) used the GUID as a table key there, so the HuD target frame's range display raised an error on every update. Upstream fixed it on 2026-11-07, two days after 4.2.5 was packaged; this release carries the fixed library.

It also fixes the DBM options window, which errored in every options area, and four Aurora skins from the first Forever screenshots.

Aurora goes from 12.1.5.3 to 12.1.5.4.

### Modified AddOns ###

  * RealUI
  * RealUI_Skins
  * Aurora

### Fixed ###

  * fix: **the target range display no longer errors in WoW Forever dungeons.** LibRangeCheck-3.0 goes from minor 38 to 39, which checks for a secret GUID on every client, not only on retail, and caches by unit instead
  * fix: **the DBM options window no longer errors in every options area.** The DBM-GUI skin is rewritten for DBM-GUI 12.1.20: the window, tabs, category list, search and every panel's controls. Timer bars and warnings keep DBM's own styles
  * fix: Aurora — guild and community roster names are no longer dimmed by the member list's backdrop
  * fix: Aurora — trainer list rows are skinned, so they no longer show Blizzard's dark row plate; WoW Forever's category headers get a flat backdrop
  * fix: Aurora — the divider above an open letter's attachments is hidden
  * fix: Aurora — on WoW Forever, the profession window's Create and Create All buttons lose Blizzard's red plate and end caps

### Changed ###

  * chg: Aurora is bundled from its 12.1.5.4 release


## [4.2.5] - 2026-11-05 ##
### Summary ###
A maintenance release and the WoW Forever launch update, for live build 1.60.1.70790. **Forever's new PvP scoreboard and match results are skinned,** and item icons stay cropped in bags, at vendors and in quest rewards.

**Keybind mode now shows a warning box for as long as it is on,** with an exit button. A key already in use asks before it rebinds, and combat ends the mode. The Friends, Guild and Currency tooltips no longer cut off columns, and the character sheet shows empty sockets.

Aurora goes from 12.1.5.2 to 12.1.5.3.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Bugs
  * RealUI_Config
  * RealUI_Skins
  * RealUI_Tracker
  * Aurora

### Added ###

  * add: **keybind mode shows a warning box while it is on,** with an Exit button. It stays up when the options window closes, which leaves the mode on; `/rab bind` still turns it off too

### Fixed ###

  * fix: **keybind mode no longer overwrites a key without asking.** A key that already does something else, such as W or Enter, keeps working and the box asks whether to bind it to the button. ESC on a button asks before it clears the button's keys
  * fix: combat start ends keybind mode, with a chat line. Left on in combat, the mode could swallow the keyboard for the whole fight
  * fix: the Friends, Guild and Currency tooltips size their columns to their content, so Status and Note are no longer cut off
  * fix: the character sheet shows empty sockets; the count comes from `C_Item.GetItemNumSockets` instead of a tooltip scan
  * fix: the character sheet's enchant and gem markers refresh when you enchant or socket an item, and the missing-enchant check covers the Midnight slots
  * fix: RealUI works with Blizzard's deprecation fallbacks turned off (`loadDeprecationFallbacks`). Connected realms, encounter state, the extra action bar check and the vehicle, override and temporary shapeshift bar pages all read current APIs
  * fix: Aurora — on WoW Forever, the PvP scoreboard and match results are skinned on their new layouts, including the Leave button
  * fix: Aurora — item icons keep their crop on WoW Forever, on bags, vendors, quest rewards and other item buttons. The 12.1.7 PTR has the same change, so retail is covered ahead of that patch
  * fix: Aurora — on WoW Forever, empty combined bag slots draw the bag's icon inside the slot, profession cards lose their gold icon border, swing timer art stays hidden, and reward track cards light up their border on hover
  * fix: Aurora — the minimize button on the ready popups fits its box again

### Changed ###

  * chg: Aurora is bundled from its 12.1.5.3 release
  * chg: BugGrabber is updated from v12.1.0 to v12.1.1


## [4.2.4] - 2026-10-18 ##
### Summary ###
A compatibility release for WoW Forever 1.60.1 build 70450. **The minimap works again on Forever:** the build rebuilt Blizzard's minimap header, and RealUI's minimap module stopped at login, leaving no info lines and no button collection. The barber shop keeps its layout, and RealUI's combat text options reach Forever's new damage and healing text settings. On retail, the only visible change is Aurora's skin for the new-character tutorial buttons.

Aurora goes from 12.1.5.1 to 12.1.5.2.

### Modified AddOns ###

  * RealUI
  * RealUI_CombatText
  * RealUI_Config
  * RealUI_Skins
  * Aurora

### Added ###

  * add: Aurora — the guild Preferred Play tab (locale and datacenter) on WoW Forever is skinned
  * add: Aurora — the new-character keyboard and mouse intro's OK and Skip Tutorial buttons are skinned

### Fixed ###

  * fix: **the minimap module loads on WoW Forever 70450.** Two frames it hides at login, the header border and the instance difficulty icon, no longer exist there; it now skips whichever is missing, on retail too
  * fix: the addon compartment button stays where RealUI places it after an Edit Mode change; Forever 70450 moves it back next to Blizzard's calendar button on every minimap layout update
  * fix: Blizzard's new event button sits on the left edge of RealUI's square minimap instead of floating at Blizzard's round-map spot
  * fix: turning on Rotate Minimap on WoW Forever no longer brings back the round mask and compass ring
  * fix: the barber shop on WoW Forever keeps Blizzard's options layout; Forever 70450 put the options in a scroll box, which RealUI's re-anchoring conflicted with
  * fix: the "Outgoing Damage Numbers" and "Outgoing Healing Numbers" options also set the `_v2` settings that WoW Forever 70450 uses
  * fix: config mode no longer shows a placeholder extra action button on WoW Forever, which has no extra action bar
  * fix: Aurora — on WoW Forever, pet battle tooltips stay skinned, the redesigned hunter stable is skinned, progress bars (skills, reputation, professions, pet experience) line up with their backdrop, and close and maximize buttons keep their size

### Changed ###

  * chg: Aurora is bundled from its 12.1.5.2 release


## [4.2.3] - 2026-10-15 ##
### Summary ###
A maintenance release. **Arena frames are back:** since 4.1.0 RealUI showed no arena frames at all, on retail or WoW Forever. Debuffs you cast now show when a refresh would carry over their remaining duration, PvP icons show for players whose PvP state the game hides from addons, and nameplates stay on whole pixels as they move.

**Arena frames appear when the gates open,** not during preparation, as since 4.2.2.

LibItemUpgradeInfo is no longer bundled; the character sheet reads item upgrade levels from the game.

Aurora goes from 12.1.5.0 to 12.1.5.1.

### Modified AddOns ###

  * RealUI
  * RealUI_Auras
  * RealUI_Nameplates
  * RealUI_Skins
  * RealUI_Tooltips
  * RealUI_Dev
  * Aurora

### Added ###

  * add: **a pandemic cue on debuffs.** On the HuD target frame and on nameplates, the border of a debuff you cast turns white once refreshing it would carry its remaining duration over, and goes back when you refresh
  * add: Aurora — the Trading Post is skinned throughout: the cart and ensemble lists, the product rows' cart button, the cart's buttons and the remove-item X

### Fixed ###

  * fix: **arena frames appear again.** A check for Blizzard's own arena frame, added for WoW Forever in 4.1.0, stopped RealUI's arena frames on every client: Blizzard only creates that frame once an arena needs it, so at login it never exists
  * fix: PvP icons on the HuD show for players whose PvP state the game hides from addons, and the PvP indicator updates when you flag yourself for PvP, not only when you unflag
  * fix: the first tooltip after logging in has RealUI's border, like every one after it
  * fix: the arena trinket announcement skips accounts whose chat is restricted by age verification; their messages were suppressed with a notice each time
  * fix: Aurora — the PvP window's activity buttons (Quick Match, Rated, Training Grounds) lose Blizzard's button art, and queueing from them still works
  * fix: Aurora — group finder applicants on your own listing, renown and unlock toasts, and buttons with Blizzard's three-part red art (the AddOn list, the Barbershop) are skinned properly

### Changed ###

  * chg: nameplates and their aura icons stay on whole pixels as plates move, as Blizzard's own nameplates do since 12.1.5
  * chg: RealUI_Auras groups switch their parts on and off when you change their options instead of rebuilding themselves
  * chg: the character sheet's upgrade pips read the item's upgrade track from the game (`C_Item.GetItemUpgradeInfo`); LibItemUpgradeInfo is no longer bundled. Its item table was out of date, and part of it stopped working in 12.1.5
  * chg: Aurora — the quest log's story and campaign tooltips have a solid background
  * chg: Aurora is bundled from its 12.1.5.1 release


## [4.2.2] - 2026-10-15 ##
### Summary ###
A compatibility release for WoW 12.1.5. RealUI 4.2.1 and Aurora 12.1.0.15 list four `Blizzard_Deprecated` addons as required dependencies, 12.1.5 deletes them, and WoW does not load an addon whose required dependency is missing. Both now load on 12.1.5. Arena frames no longer error in arena preparation, Blizzard's new minimap coordinates no longer show under RealUI's own, and nameplates do less work on every enemy plate.

**Arena frames now appear when the gates open,** not during preparation. 12.1.5 hides the opponents' specs during preparation, and the unit frame library RealUI uses reads them there.

The `!RealUI_Preloads` folder is no longer part of RealUI. If you install by hand, you can delete it from your AddOns folder.

Aurora goes from 12.1.0.15 to 12.1.5.0.

### Modified AddOns ###

  * RealUI
  * RealUI_Nameplates
  * RealUI_Dev
  * Aurora

### Added ###

  * add: `/realdev cdscan` lists which of RealUI's cooldown frames are protected. 12.1.5 makes the cooldown functions protected, which matters only on protected frames; none were found, out of combat or in combat
  * add: Aurora — the quest log's story and campaign tooltips, the end-of-match celebration screen, and the Trading Post's model preview toggles and rotate buttons are skinned

### Fixed ###

  * fix: **RealUI loads on 12.1.5.** Its required dependencies no longer list `Blizzard_Deprecated` addons, which never decided load order and could only stop RealUI loading. The 12.1.5 game version also no longer prints "Unsupported game version" at login
  * fix: **arena frames no longer error in arena preparation.** 12.1.5 returns the opponents' specs as secret values, and the unit frame library's arena preparation tested them. RealUI turns that preparation off, the name tag only class-colours units whose class it can read, and the crowd-control trinket timer skips values it cannot read
  * fix: Blizzard's new minimap coordinates, an option in Blizzard's settings, are hidden under RealUI's minimap, where they sat on top of RealUI's own coordinates
  * fix: nameplates no longer rebuild every enemy plate's auras on faction and flag changes when no always-show debuffs are set. 12.1.5 does that for any aura group with a spell list, and the always-show group always had one
  * fix: the guild block's tooltip reads the message of the day without the deprecated `GetGuildRosterMOTD`, which errored when Blizzard's deprecation fallbacks are off
  * fix: Aurora — **Aurora loads on 12.1.5**, for the same required-dependency reason as RealUI
  * fix: Aurora — opening the PvP window and hovering a group finder listing no longer error on 12.1.5
  * fix: Aurora — renown and unlock toasts: the backdrop spans the faction name and reward text, and the top border and glow line stay hidden
  * fix: Aurora — reputation category headers on Forever lose Blizzard's bar art under Aurora's backdrop

### Changed ###

  * chg: every TOC declares Interface 120105 for 12.1.5
  * chg: `!RealUI_Preloads` is removed; its only remaining effect was a chat line at every login
  * chg: LibChatAnims is no longer bundled. Since its v12.1.0 it does nothing on retail or Forever, and no RealUI code called it
  * chg: the unused chat tab colour and opacity modules are removed; they never ran on any supported client
  * chg: Aurora is bundled from its 12.1.5.0 release


## [4.2.1] - 2026-10-13 ##
### Summary ###
A hotfix for auto-repair. In 12.1, Blizzard sometimes prices an item's repair at tens of thousands of gold after a death, first seen on the Chestguard of Corroded Scales, until you `/reload`, and repairing really charges that amount. Auto-repair, which is on by default, paid those bills without asking. It now asks first when a bill looks bugged or is over a gold limit you set.

**If you saw an unexpectedly large repair:** the gold is spent on Blizzard's side; RealUI cannot refund it.

Aurora stays at 12.1.0.15.

### Modified AddOns ###

  * RealUI
  * RealUI_Config

### Added ###

  * add: auto-repair asks before repairing when the bill is over a gold limit, 10,000 gold by default. Set it in `/realadv` → Infobar → Durability Settings → "Ask above (gold)"; 0 asks only when a bill looks bugged

### Fixed ###

  * fix: **auto-repair no longer pays a repair bill that looks bugged.** Repair cost is lost durability times a per-item rate, so after a death every slot should cost about the same per durability point. When one slot costs over ten times the median, an undamaged slot has a repair cost, or the total is over ten times what the equipped gear accounts for, a Yes/No popup names the slot and suggests `/reload` instead of repairing. No leaves your gold alone and the Durability tooltip shows "declined"; closing the merchant closes the popup
  * fix: the Durability block's tooltip marks a slot whose repair cost looks bugged

## [4.2.0] - 2026-10-11 ##
### Summary ###
A feature release. The objective tracker is no longer tainted, which ends the `GetAuraDataByIndex()` error in delves and LFR, and the tracker and world-event bars are skinned again. Nameplate debuffs show the ones that matter to your class, action bars can number their pages the way Blizzard's do, all five colour modes can be chosen in RealUI, the Durability block shows your auto-repair setting, and the tracker gets a quest item button and several smaller additions.

**If you upgraded from an earlier version, run `/realui newdefaults`.** Profiles that saved "Cast by me" for target debuffs are offered the new default there.

**The objective tracker.** Since August the tracker's own layout state was being written under addon taint, blamed on RealUI or RealUI_Skins. That is what produced the `GetAuraDataByIndex()` error. The sources are found and removed, in RealUI and in Aurora, and Aurora's tracker skin is rewritten to restyle Blizzard's frames in place. A few frames on the tracker, the map, tooltips and toasts now keep Blizzard's look, or a plainer one, on purpose; they are listed under Changed. RealUI_Tracker's per-instance hide is now a fade, and its instance collapse, Difficulty Color and Wrap Text options are removed.

**Objective tracker additions** (`/realadv` → Tracker):
- A quest item button for the nearest quest's usable item, with a key binding under Key Bindings > AddOns > RealUI Tracker.
- The tracker fades during boss fights, except in a Mythic+ keystone.
- The top header shows how full the quest log is, and quests ready to turn in have green titles.
- A "Wowhead link" entry in the quest right-click menus.
- An optional mouseover reveal, off by default.

**Nameplate and target debuff rows are shorter on purpose.** By default they show only your debuffs that Blizzard marks as important for your class, the rule Blizzard's own nameplates use, instead of every debuff you or your pet applied. Set Show to "All mine" for the old rows.

**The inspect window now closes when you change target,** as Blizzard's does. The old bundled InspectFix, which kept it open, is removed: it replaced Blizzard's inspect functions, and on WoW Forever it blocked Inspect Talents.

Aurora goes from 12.1.0.13 to 12.1.0.15.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Bugs
  * RealUI_Config
  * RealUI_Nameplates
  * RealUI_Skins
  * RealUI_Tooltips
  * RealUI_Tracker
  * RealUI_Dev
  * Aurora

### Added ###

  * add: **a quest item button.** One button shows the usable item of the nearest quest, or of the super-tracked quest when it has one, with its cooldown, count and key. Left-click or a key binding (Key Bindings > AddOns > RealUI Tracker) uses it; right-drag moves it. On by default; `/realadv` → Tracker → Item Button
  * add: the objective tracker fades out during boss fights and comes back when the encounter ends, except in a Mythic+ keystone, where it holds the timer. On by default
  * add: the tracker's top header shows how full the quest log is, for example 12/35: orange within three of the limit, red when full. On by default
  * add: titles of quests that are ready to turn in are green in the tracker. On by default
  * add: optional mouseover reveal: out of combat the tracker stays faded until the mouse is over it. Off by default; `/realadv` → Tracker → Context
  * add: the quest right-click menus in the tracker and the quest log have a "Wowhead link" entry that opens the quest's Wowhead address, ready to copy
  * add: **nameplate debuff filtering.** My debuffs has a Show setting, "Important to my class" (the default) or "All mine"; Always show and Never show spell lists, added by spell ID or spellbook name; and Sort by, time remaining by default. Changes apply without a reload
  * add: the HuD target frame's debuff filter has a "Mine, important to my class" preset, and target debuffs default to it. A `/realui newdefaults` item offers it to profiles that saved "Cast by me"
  * add: **action bar page numbering.** Each profile can number its bars' pages like Bartender4 (the default, unchanged) or like Blizzard, where RealUI bar 2 shows Blizzard's Action Bar 2 and so on. Spells do not move; the bars change which slots they show. A switch applies without a reload, or when combat ends. The install wizard's Action Bar Layout step offers the choice, and `/rab import` sets the profile back to Bartender4 numbering, which imported layouts use
  * add: `/realadv` → Skins → Appearance has a Color Mode select with all five of Aurora's colour modes; the colour-blind modes could not be chosen from RealUI before. Display Setup's HDR checkbox keeps a colour-blind choice when unticked
  * add: each Skins colour picker has a Reset button that returns it to following the colour mode
  * add: **auto-repair on the Durability block.** The tooltip shows whether auto-repair is on, and whether guild funds go first, the estimated repair cost, and the last repair this session. Shift + Left Click on the block toggles auto-repair
  * add: Aurora — the vehicle pitch controls are skinned
  * add: `/realdev trackerscan` (developer tool) reports fields on the objective tracker and the skinned widget containers that were written under addon taint; `trace` records the first tainted tracker update and when it happened. `/realdev abpagelayout` tests the page numbering

### Fixed ###

  * fix: **the objective tracker was tainted from login.** One second after every login RealUI re-activated its Edit Mode layout even when it was already active, which made Edit Mode re-apply every system, the tracker included, under RealUI's name. It now activates a layout only when a different one is active, for example after the game resets a spec to a preset layout
  * fix: **RealUI_Tracker** no longer moves the tracker into a frame of its own or replaces its `SetParent`, and stores nothing on Blizzard's tracker frames. Edit Mode alone positions the tracker
  * fix: HuD config test mode fades the objective tracker out instead of hiding it from addon code, and restores it on exit
  * fix: combat fading uses RealUI's own alpha fade. Blizzard's fade helper, used before, also showed the faded frame and stored its fade state on it
  * fix: the tracker's quest log count leaves out daily and weekly quests, which do not count against the limit. A log with recurring quests could read over the cap, for example 41/35
  * fix: the font scale no longer stores state on chat frames and tooltip lines, tooltip text scales through the tooltip fonts instead of line by line, and the objective tracker is no longer rescaled with it
  * fix: **moved alerts no longer run Blizzard's alert code under RealUI's name.** The alert mover replaced each alert system's anchoring function and removed entries from Blizzard's list; it now re-anchors the shown alerts from one post-hook. Alerts still drop down from the top
  * fix: minimap button fades use RealUI's own fade instead of Blizzard's fade helper, which also showed the frame and stored its state on it. The clock and calendar buttons are kept hidden with an on-show hook instead of replaced methods
  * fix: tooltip, cooldown count, loot and dungeon-ready state is kept in RealUI's own tables instead of on Blizzard's frames
  * fix: RealUI_Bugs no longer replaces two private aura functions; Blizzard guards both crashes itself in 12.1
  * fix: **nameplates ask the game before reading values it may hide.** Target and player checks (alpha, highlight, class power, the personal plate, the tank threat check), class and role colours and threat colours check the `C_Secrets` predicates first, and the reaction colour falls back without a caught error. Expect fewer taint log entries in instances, not a visible change
  * fix: **InspectFix is removed.** This old bundled fix replaced Blizzard's inspect functions, so every inspect ran RealUI code, and on Forever it blocked the unit menu's Inspect Talents ("InspectFix blocked a conflicting inspect request from unknown"). The inspect window now behaves as Blizzard's: it closes when you change target, and `/inspectfix` is gone
  * fix: the colour mode is applied before Aurora skins anything. It used to be applied at login, after skinning, so HDR never fully applied, even after a reload
  * fix: the Skins colour pickers override the colour mode only once you change them, and a mode switch keeps a colour you picked
  * fix: **the chat font scale survives a login.** One second after login the chat font was reset to the unscaled preset size, and on characters without a preset size the scale compounded at every login
  * fix: the micro menu stays hidden in a vehicle. Entering one, Blizzard's vehicle bar took the menu out of the container RealUI keeps hidden and showed it; RealUI now hands it straight back
  * fix: the default zone text position sits below the PvP start timer bar instead of on it. Zone text you moved yourself keeps its position
  * fix: the friends tooltip no longer shows an empty "()" after Battle.net friends who are only in the app
  * fix: Aurora — **the objective tracker is skinned without tainting it.** Aurora's `ShouldShowMawBuffs` wrapper, added to hide the `GetAuraDataByIndex()` error, was itself what tainted the tracker at login, and it is removed. The tracker skin is rewritten to restyle in place: a flat band behind each header, white titles and triangle collapse arrows; Aurora's bar texture on quest, bonus, world quest, timer and Mythic+ timer bars; and the "Quest Discovered!" popup
  * fix: Aurora — **world-event bars are skinned again.** Status-bar widgets at the top centre of the screen, below the minimap, on the encounter power bar and in the delve difficulty picker are restyled in place and keep Blizzard's fill colour
  * fix: Aurora — opening the world map and hovering a quest title in the quest log no longer taint the quest data the tracker reads. Help tips are left as Blizzard's, and Aurora no longer replaces `QuestMapLogTitleButton_OnEnter`
  * fix: Aurora — quest log headers, quest rewards, secondary tooltips, tooltip progress bars, toasts and alerts, the channel list, the delve companion portrait, PvP results loot, the item belt and the queue status role icons were skinned while the game was still building them. Each is now restyled in place or left as Blizzard's (see Changed)
  * fix: Aurora — disabled buttons follow the colour mode instead of the Normal mode's grey, and a colour-mode switch keeps the colours RealUI pins, such as the gradient button colour
  * fix: Aurora — on Forever build 70291 the inspect window is skinned again (the build removed a button the skin stopped at), including its new PvP rank panel and Guild tab; the character sheet's new stone strip above the model is hidden, and the group finder's new voice chat dropdown is skinned

### Changed ###

  * chg: **RealUI_Tracker's per-instance hide fades the tracker out** instead of hiding it, and brings it back when you leave. It stays clickable where it sits, quest item buttons included. A hidden tracker came back on the next tracker update anyway. Profiles with an instance hide keep it as a fade
  * chg: RealUI_Tracker's "collapse modules in" instance option is removed: collapsing from addon code ran the tracker's layout under RealUI's name. The tracker's own collapse buttons work as before
  * chg: RealUI_Tracker's Difficulty Color and Wrap Text options are removed. Retail scales most quests to your level, so the colour rarely differed, and Forever colours quest titles itself; Wrap Text never did anything
  * chg: nameplate and target debuff rows are shorter by default (see Added); "All mine" restores the old rows
  * chg: Aurora — after a colour-mode switch in Aurora's own options, Aurora asks for a reload, because some buttons, tabs, checkboxes and bars keep the old colours until then
  * chg: Aurora — **kept as Blizzard's on purpose:** help tips; the scenario and delve section of the tracker below its header (stage block, criteria bars, Maw buffs, delve traits); quest POI, item and find-group buttons; widgets outside the four places above, including tooltips, nameplates and the tracker; the status bar under the main tooltip; the queue status role icons
  * chg: Aurora — **plainer, on purpose:** quest log headers have a flat coloured band, and campaign headers lose their faint emblem; secondary tooltips (item links from chat, reward items inside quest and world quest tooltips, comparison, contribution and garrison tooltips) match the main tooltip, borderless with the RealUI background; quest rewards have square icons, a flat name strip and Blizzard's quality border; scenario, invasion and dungeon completion toasts, and every other toast and alert, have a flat strip instead of a bordered box and Blizzard's glow; PvP results loot and the item belt show a square icon with Blizzard's quality ring or no border
  * chg: Aurora — the Main Menu Bar option is off by default on Forever, as on every other client. It was on while the Forever client discarded settings; now that they persist, turn it on in Aurora's options. Installs that already saved it keep their setting
  * chg: Aurora is bundled from its 12.1.0.15 release

### Known Issues ###

  * RealUI_Auras groups with **Check Time Left** on use the old renderer and can go empty in combat on target, focus and similar units while the game keeps their auras secret
  * Joining a battleground can log `C_PvP.GetHonorRewardInfo` errors from the scoreboard; under investigation
  * `UnitName("player")` returns the full name on Forever while `UnitName("target")` does not; Blizzard says the final behaviour is not settled
  * On Forever, unit frames, group frames, action bars, nameplates, the objective tracker, the group finder and the config have been checked in game; the infobar, inventory, tooltips and chat have had a static pass only

## [4.1.1] - 2026-10-04 ##
### Summary ###
A maintenance release. It fixes the boss timeline running through the HuD, action bars on the current WoW Forever client, trinket upgrades, and several popups that never got RealUI's skin.

**If you upgraded from an earlier version, run `/realui newdefaults`.** The boss timeline fix is applied through it, and the window only opens by itself once per character.

**Fixes:**
- The Boss Abilities timeline and the boss warnings sit where Blizzard's own layout puts them, instead of running down the middle of the screen through the HuD.
- Items with a long effect description, such as trinkets with a wordy proc, can be upgraded again. The upgrade had been refused, either silently or with an error blaming RealUI.
- The LFR and dungeon "group has been formed" popup, the ready check board, role checks, group invites, and the battleground and rated PvP ready popups are skinned.
- Objects whose nameplate is only a progress bar, such as a charge bar you click, show that bar again with RealUI's nameplates on.
- Inside a house the minimap stays square.
- On WoW Forever: action bar cooldowns, range and usable tinting work on client builds from 1.60.1.70170 on, and opening or closing Edit Mode no longer errors.

Aurora goes from 12.1.0.12 to 12.1.0.13.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Nameplates
  * RealUI_Skins
  * Every sub-addon TOC (load directives)
  * Aurora

### Added ###

  * add: `/realui grid [spacing]` draws an alignment grid over the screen for placing frames by hand. It was a developer-only command before
  * add: a `/realui newdefaults` item, "Boss Abilities timeline clear of the HuD", that moves the encounter timeline and boss warnings in RealUI's Edit Mode layouts to the new positions and leaves every other Edit Mode position alone

### Fixed ###

  * fix: **the Boss Abilities timeline ran down the middle of the screen.** RealUI's Edit Mode templates placed the four encounter-event frames one index off, so the vertical timeline sat on the critical warning's top-centre anchor and the warnings sat one slot too low. All four now match Blizzard's preset; existing layouts are corrected through `/realui newdefaults`
  * fix: **WoW Forever action bars.** Build 1.60.1.70170 changed `WOW_PROJECT_ID` to its own project, and the embedded LibActionButton fell back to its classic code there: no secret-safe cooldowns in combat, no loss-of-control display, no spellcast events. LibActionButton is refreshed to upstream (MINOR 168), which detects Forever by interface number. Both of RealUI's local patches are now upstream. The refresh also brings upstream's event-driven range and usable updates on retail
  * fix: **widget-only nameplates.** RealUI's nameplates hid Blizzard's whole nameplate frame, and for objects whose nameplate is only a progress bar the bar lives in that frame. Those units are now left to Blizzard
  * fix: **the minimap inside a house.** Blizzard shows a round picture over the minimap indoors, drawn for its round map. RealUI hides it on the square one
  * fix: **WoW Forever: opening or closing Edit Mode errored** in the status tracking bar code. RealUI parked the XP and reputation bar containers separately from their manager, and on Forever they call that manager. They now stay under it, hidden with it
  * fix: the countdown bar on the LFG ready popup (shown when neither DBM nor BigWigs is loaded) hooks the right Aurora skin function, so it appears
  * fix: in `/realui newdefaults`, an item that does not apply to your setup says why (for example "only applies to Large HuD") instead of "component not loaded", and rows are clickable again when the window is reopened
  * fix: `/taintLogging` accepts levels 0 to 5 and rejects anything else, instead of toggling on a typo
  * fix: Aurora — **upgrading an item with a long effect description works again.** Aurora no longer replaces `GameTooltip_InsertFrame`, whose replacement tainted the upgrade preview tooltip and got `UpgradeItem()` refused
  * fix: Aurora — the loot history no longer taints its own roll tooltips, and its window has Aurora's title bar, close button and resize handle
  * fix: Aurora — **the LFG, battleground and rated PvP ready popups, the ready check board, role checks and invites are skinned again.** Their skins had been registered under keys that never ran. Enter and Leave use taint-safe buttons; the leader crown and the minimize buttons are fixed
  * fix: Aurora — the role poll popup keeps Aurora's role icons
  * fix: Aurora — housing blueprint dialogs are darker, their code boxes are flat, and House Settings and the house list get Aurora's close button
  * fix: Aurora — the text field in Blizzard popups (such as "type DELETE") and the Add Friend dialog are skinned properly
  * fix: Aurora — the Trading Post panels no longer print "Report: No NineSlice for nil"
  * fix: Aurora — on Forever, the character title pane's gold border is hidden and the group finder's new playstyle dropdown is skinned

### Changed ###

  * chg: every RealUI TOC loads only on retail and WoW Forever (`AllowLoadGameType: standard, camelot`, `ExcludeLoadGameType: classic`), so classic clients no longer try to load it
  * chg: the `/auroraInsertFrame` and `/auroraMawBuffs` test toggles are removed, and `/realui devcheck` no longer reports them. The InsertFrame workaround is no longer needed
  * chg: LibActionButton-1.0 is upstream's copy, unmodified
  * chg: Aurora is bundled from its 12.1.0.13 release

### Known Issues ###

  * RealUI_Auras groups with **Check Time Left** on use the old renderer and can go empty in combat on target, focus and similar units while the game keeps their auras secret
  * Joining a battleground can log `C_PvP.GetHonorRewardInfo` errors from the scoreboard; under investigation
  * `UnitName("player")` returns the full name on Forever while `UnitName("target")` does not; Blizzard says the final behaviour is not settled
  * On Forever, unit frames, group frames, action bars, nameplates, the group finder and the config have been checked in game; the tracker, infobar, inventory, tooltips and chat have had a static pass only

## [4.1.0] - 2026-09-27 ##
### Summary ###
*Looking for 4.0.4? Error 404: release not found. It was a feature release all along.*
This release catches RealUI up with WoW 12's secret values, reworks several frames, fixes the layout on 1440p screens, and makes RealUI load on the WoW Forever beta.

**Combat information that WoW 12 hides from addons is back where the game allows it.** RealUI_Auras groups now render on Blizzard's own aura engine, so they keep updating in combat instead of going empty on your target. Nameplate health text, the execute colour and the raid-cell health deficit read secret health through Blizzard's curve and formatting APIs instead of hiding, and raid cells show CHARMED while the charm state is secret. Several things that errored in combat no longer do: the world marker bar in encounters, M+ and rated PvP, and the HuD config bar.

**New features:**
- Boss frames gain cast bars, a highlight on the boss you are targeting, and the target frame's aura filters.
- Nameplates can show your combo points or class power, health values, and who a cast is aimed at.
- Profile exports now carry every module's settings, so an import restores the whole setup rather than only keybinds and colours.
- `/realui editmode reset` rebuilds RealUI's Edit Mode layouts on demand.

**Layout and scaling:**
- At 2560×1440 the Desktop High-Res preset uses a 1200-unit canvas instead of doubling the UI scale, which had crowded the HuD, action bars and chat together.
- The bottom action bar row and the chat sit on the Infobar at any UI scale.
- The Naga bar lines up with the bottom bar row until you move it.
- At Large HuD the action bars no longer sit 20px too low.
- The player frame and other movers are easy to grab when unlocked.

**Reliability:** opening all bags on a full inventory no longer runs too long. Party and raid members who join during combat get a frame straight away, and the durability block no longer shows a meaningless value after login.

**WoW Forever.** RealUI loads on the Forever beta (1.60.x, interface `16001`), which runs the retail 12.1 UI with Blizzard's `Camelot` overlay. It therefore ships as part of the retail package, and nothing changes on retail. On Forever the target and focus frames show surnames, hunters get a pet happiness icon, and group cells show the master looter. Forever has no realms, so RealUI keys characters by ruleset there, the same way AceDB does. Settings persist on Forever from build 1.60.1.70009.

Aurora goes from 12.1.0.9 to 12.1.0.12, with its Forever skins and a set of retail skin fixes, and the bundled oUF is now 14.1.0.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Auras
  * RealUI_Bugs
  * RealUI_Config
  * RealUI_Inventory
  * RealUI_Nameplates
  * RealUI_Skins
  * !RealUI_Preloads (and every other sub-addon TOC, for the interface line)
  * Aurora

### Added ###

  * add: **RealUI loads on WoW Forever.** All 15 TOCs declare `## Interface: 120100, 16001`. `RealUI_Skins` picks Aurora's `AddOns_Mainline.xml` or `AddOns_Forever.xml` from its TOC with the same game-type directive pair Aurora uses (`[AllowLoadGameType standard]` / `[AllowLoadGameType camelot][ExcludeLoadGameType standard, classic]`); the include moved out of `Libs\Libs.xml`, where directives cannot work, into `Libs\Aurora_Mainline.xml` and `Libs\Aurora_Forever.xml`, keeping the packager's debug/non-debug path swap. The `RequiredDeps` lines of `RealUI.toc` and `!RealUI_PreLoads.toc` are split per game type because four `Blizzard_Deprecated*` shims (Currency, Item, Pvp, Sound) do not exist on Forever
  * add: `RealUI.isForever` (interface 16000–19999) and `RealUI.isTwelveAPI` (`isMidnight or isForever`) in `Init.lua`
  * add: **profile exports now carry module settings.** All three scopes exported only their root profile, while module settings live in AceDB namespaces — 22 RealUI core modules including the bar arrangement, every RealUI_ActionBars bar's position and visibility, Skins' sub-tables — so an import restored keybinds and colours and sent every module back to defaults. The namespaces ride along under `__namespaces`, the import writes them back and fires the profile-changed callbacks so modules rebuild; older exports still import
  * add: Aurora — **serves retail and Forever from one TOC.** `Aurora_Mainline.toc` lists both interface numbers and selects `AddOns_Mainline.xml` or the generated `AddOns_Forever.xml` per line; `private.isForever` and `AURORA_DEBUG_PROJECT = 60` identify the flavor. Camelot-only skins live under `Blizzard_X\Camelot\`, mirroring Blizzard's paths, and skins that Forever shares with retail were made to tolerate Camelot's trimmed frames (FriendsFrame, InspectUI, TokenUI, MailFrame, ProfessionsBook, TrainerUI among them)
  * add: Aurora — **Camelot character panel**: mode tabs and side pane, paper doll (ranged and ammo slots, model control bar), reputation, skills, PvP rank, bank and equipment flyout. Bodies shared with retail moved to `Skin\shared\` with thin per-flavor callers
  * add: Aurora — Camelot collections and pet stable, the Statistics tab, the Legacy system window and swing timers, micro menu bar art, bag bar, token detail side pane, professions book page, spellbook category tabs, and a taint-safe nameplate level badge
  * add: **RealUI_Auras groups render on Blizzard's AuraContainer**, the engine-side aura renderer, so an enabled group keeps updating in combat. The old Lua scan could not read a target's or focus's aura list while the game keeps it secret, so those groups went empty exactly when they mattered. Group options map onto the engine's filters and layout and apply live. Player buffs can be cancelled with a right-click in combat, and tooltips come from the engine. What changes: a duration cap now also hides auras with no duration; spell lists match by spell ID (the editor converts names, and names saved earlier are converted at load); with desaturation on, your auras are listed before everyone else's; and debuff borders use the game's dispel colours rather than the Colours tab. A group with **Check Time Left** on stays on the old renderer, because the engine cannot filter on time remaining
  * add: **boss frames**: a cast bar under each frame (tinted when the cast cannot be interrupted), a border on the boss you are targeting, and the same aura filter options as the target frame, with debuffs defaulting to "Cast by me" and buffs to "Dispellable". Buffs now sit beside the debuffs instead of hanging into the next boss frame. The default gap between boss frames grows to make room for the cast bar; toggles for the cast bars and the highlight are in Groups → Boss
  * add: **nameplate combo points and class power**: pips along the bottom of your target's health bar for combo points, holy power, chi, arcane charges, soul shards and essence. On by default, under "Combo points / class power"
  * add: nameplate **health values**, current and maximum health with the percent (`15.2K - 45.5K - 33%`) inside the health bar. Off by default, under Texts
  * add: nameplate cast bars name the **target of the cast**, in its class colour, under the bar. On by default, under Texts
  * add: on Forever, the target and focus frames show the character's surname after the name, joined the way Blizzard's own frames do. The smaller frames and raid cells keep the first name
  * add: on Forever, a hunter's pet frame shows the pet's happiness as an icon beside its name (oUF 14.1's Happiness element)
  * add: on Forever, party and raid cells show a master looter icon in the top-left corner
  * add: Forever's group finder can be dragged
  * add: Aurora — the Forever group finder is skinned after 1.60.1.70009 restyled it: panel chrome, side tabs, close button, result rows, and a first skin for the Who tab
  * add: Aurora — `/aurora mawbuffs` (and `/auroraMawBuffs` under RealUI) turns off Aurora's `ShouldShowMawBuffs` wrapper for testing, to measure whether it is still needed; it writes a Blizzard global, which taints the objective tracker's aura path
  * add: Aurora — `/aurora skinaudit` lists the skin modules whose `pcall` failed on this login, which is how the Forever pass was verified wave by wave; `Aurora/dev/forever_report.py` regenerates the Camelot-vs-Mainline gap report from the manifests

### Fixed ###

  * fix: **the character key threw at login on Forever.** Six sites built `"Name - Realm"` from `GetRealmName()`, two by direct concatenation, and Forever has no realm. The key is now built once in `Init.lua` and mirrors AceDB's own `charKey` exactly — on Forever that substitutes the active ruleset (`Hardcore`, `RP`, `PvP`, `PvE`) for the realm, the same way AceDB-3.0 does — because `RealUI.key` indexes AceDB's `profileKeys` and `char` tables in the sibling addon DBs. The sibling-DB reset, AddonControl and the Bartender4 layout import all read that one key now; the normalized-realm poll no longer spins forever there, and `GetAutoCompleteRealms()` is guarded
  * fix: **`GetSpecialization()` was nil on Forever.** The global is supplied by `Blizzard_DeprecatedSpecialization`, which loads only on retail and classic. Six call sites now use `C_SpecializationInfo.GetSpecialization()`, and the cooldown-preset lookup tolerates a nil spec instead of doing arithmetic on it
  * fix: the Infobar Start menu drops entries whose toggle does not exist on the client — Encounter Journal, Group Finder and Housing on Forever, where those Blizzard addons never load — and the menu dispatcher no longer calls a nil global
  * fix: the install wizard's combat-text CVar guard and Aurora's WardrobeCustomSets skip now key off the 12.x code path (`isTwelveAPI`), so Forever behaves like Midnight there
  * fix: **first login on Forever, six load errors.** `RAID_CLASS_COLORS` only holds the original nine classes there, so the error-frame colours fall back to fixed hex for MONK and DEMONHUNTER; `Blizzard_GroupFinder` never loads, so the LFGFrame skin hook and the auto-holiday tweak are skipped when their targets are absent; retail-only channel spell IDs no longer assert in the cast bar tick table; the landing-page minimap button is guarded; and both the Start block and the RealUI_Bugs error frame tolerate a missing BugGrabber
  * fix: **RealUI's EditMode layout was never actually active on Forever.** `C_EditMode.SetActiveLayout` indexes a combined list of presets followed by saved layouts, and RealUI assumed two presets. Forever ships a third, Gamepad, so every activation landed one slot early on the Gamepad preset — whose system list has no main action bar, which EditMode then hid as "not supported by the active layout". The preset count is now read from Blizzard's preset manager at runtime
  * fix: RealUI's EditMode layout no longer hides Blizzard's action bars when RealUI_ActionBars is not running (absent, disabled, or yielding to Bartender4): `BuildLayout` writes Blizzard's own Modern-preset entries for the whole bar cluster instead — action bars, micro menu, bags, status bars and end caps together, because Blizzard anchors those to one another (on Camelot the main bar hangs off the micro menu), and omitting them is not enough since EditMode leaves an omitted system as the previous layout had it. New **`/realui editmode reset`** rebuilds both RealUI layouts from the template on demand, inside the user-initiated write scope
  * fix: loot window tooltips showed nothing on Forever. The mouseover gate compared the slot type against the legacy `LOOT_SLOT_ITEM` globals, which that client does not expose; it now uses `Enum.LootSlotType` as Blizzard's own loot frame does
  * fix: on Forever, Camelot's day/night indicator no longer sits stranded in the screen corner after RealUI moves the minimap; it rides on the RealUI minimap as a small badge and is re-asserted after Blizzard's scale hook re-anchors it
  * fix: second Forever login — arena unit frames are not spawned when `CompactArenaFrame` does not exist (oUF indexes it unguarded; Blizzard's own container code guards on it the same way), and the minimap queue-status hook is skipped on Camelot, whose queue button has no `UpdatePosition`
  * fix: **BugGrabber never installed its handler on Forever.** RealUI_Bugs disables the standalone `!BugGrabber` and relies on its embedded copy, but that copy asks the client whether the standalone is enabled using the full player name, and on Forever the client answers "enabled for all characters" even for a disabled addon — so the embedded copy deferred to a standalone that never loads. The vendored lib now only defers when the standalone is actually loaded (a marked local patch, re-applied on each BugGrabber update). Interface `16001` is also in the VersionManager's supported list, which silences the "Unsupported game version" line at login
  * fix: **nameplate health text now shows while health is secret**, in instances and in open-world combat on Forever, by reading the percent through Blizzard's percent curve. The execute colour works the same way, and a raid cell's health deficit shows as a missing percent (`-23%`) while the value is secret. A raid cell also shows CHARMED when the charm state is secret
  * fix: opening all bags on a full inventory could hit "script ran too long" and leave items that could not be used; slots are now looked up by bag and slot instead of scanning every slot for each one
  * fix: at Large HuD the action bars sat 20px lower than intended because the HuD size offset was counted twice. New profiles get the intended height; existing profiles are offered "Action bar height at Large HuD" in `/realui newdefaults`, which keeps any height set with the HuD Vertical slider. Profiles whose positions were filled in by the positions migration are not offered it, since those values already include the offset
  * fix: on a low-resolution display, the switch to Small HuD now reaches both layouts, not only the active one
  * fix: the durability block shows `--` until it has read your gear and retries when a read comes back empty, instead of showing `1` after login
  * fix: the player frame is easy to grab when unlocked; every mover now sits above the frame it moves
  * fix: party and raid members who join during combat get a frame immediately instead of after combat
  * fix: the world marker bar no longer errors every second during encounters, M+ and rated PvP
  * fix: the component toggles in Advanced settings and the cargBags check look up addon state by character GUID, as Blizzard does; on Forever a name lookup could miss
  * fix: the startup deployment check no longer reports a failure on Forever's interface version, and says what failed when something does
  * fix: action bars no longer error at login on Forever 1.60.1.70009, whose flyout lookup returns nothing for unused IDs (a marked patch in the bundled LibActionButton)
  * fix: the HuD config bar no longer errors when combat starts while it is open, and its tab highlight no longer errors when a tab is clicked while the bar slides in
  * fix: RealUI buttons honour the game's Lock Action Bars setting, and the config panel shows its state
  * fix: **the Desktop High-Res preset at 2560×1440.** It doubled a pixel-perfect 0.53 scale to 1.07, a 1277×718 canvas against layouts built for about 1080 units, so the HuD, action bars, chat and Naga bar were misplaced or overlapping. It now uses a fixed 0.64 scale, a 1200-unit canvas between 1080p and 4K. Profiles already on the old setting are migrated once and ask for a reload. Only 4K is switched to HiDPI before the install wizard now, not 1440p
  * fix: at a custom scale above pixel-perfect, the Infobar and other RealUI-scaled frames were scaled twice and came out too small
  * fix: the bottom action bar row sits on the Infobar at any UI scale. It used a fixed offset that was only right at 1440p HiDPI, so it sank into the Infobar at 0.64 and left a gap at 4K. A saved bar height left over from an older calculation can no longer push the row under the Infobar either
  * fix: while you have not moved it, the Naga bar lines up with the bottom bar row, just right of the centre bars, instead of sitting at a different height on every screen size. Changing its position or growth in the options hands it back to you
  * fix: chat sits above the Infobar using the Infobar's real height and the edit box's height. Existing layouts pick this up from "Chat sits clear of the Infobar" in `/realui newdefaults`, or a wizard run
  * fix: a profile name that AceDB rejects (empty, only spaces, or over 50 characters) is refused with a message before any profile switches, instead of erroring with the profiles half switched. Imported and shared profile names are shortened to fit
  * fix: the player role used for role-based defaults and the nameplate tank colours comes from the specialization only when the client uses specializations, and from the assigned group role otherwise
  * fix: RealUI_Bugs colours local variable values in error reports whether they are written `name = value` or `name=value`
  * fix: choosing the default entry in the Infobar font selector no longer errors with "Invalid font asset". The entry, now named "default", follows the chat font

### Changed ###

  * chg: Aurora updated from 12.1.0.9 to 12.1.0.12. Besides the Forever skins listed under Added, it fixes retail skins that had been failing silently: every bag after the first lost its skin, the pet bar's auto-cast decorations were unskinned (and stopped the rest of that skin), the spellbook category tabs kept Blizzard's gold plate, profession recipe category headers were never skinned, the housing editor's dropdowns and the open-mail divider broke their skins, and side tabs showed a gold border with a glow that kept re-painting itself. Aurora itself now ships one `Aurora.toc` for every client; RealUI embeds Aurora in RealUI_Skins and loads it from there, so that change does not affect RealUI installs
  * chg: uninterruptible nameplate casts are tinted purple instead of a second red, which read the same as "interrupt not ready". Existing profiles are offered it in `/realui newdefaults`
  * chg: the action bars profile scope is named `actionbars` instead of `bt4`; exports made under the old name still import
  * chg: unit frame tooltips use RealUI's own handlers on oUF 14's live unit, as oUF's author recommends, instead of Blizzard's `UnitFrame_OnEnter`
  * chg: **the Forever secure-snippet workaround is removed.** Blizzard fixed the load-order bug in 1.60.1.70009, so RealUI's party and raid frames spawn there and action bar paging and flyouts work in combat
  * chg: the bundled oUF is fetched from upstream at build time and is now 14.1.0, the first oUF release with Forever support. RealUI's arena frames still stay off on Forever, because arena spec information is secret there
  * chg: translations ship inside the addon, as the 4.0.2 set, while CurseForge localization is unavailable for the project
  * chg: the bundled BugGrabber is updated from v12.0.21 to v12.1.0
  * chg: the release package is built with the upstream BigWigs packager (v2.6.1) instead of RealUI's own fork, so CurseForge lists the release for Forever (`1.60.1`) as well as retail. Aurora is bundled from its 12.1.0.12 release tag

### Known Issues ###

  * RealUI_Auras groups with **Check Time Left** on use the old renderer and can go empty in combat on target, focus and similar units while the game keeps their auras secret
  * Upgrading a trinket with a long effect text at an item upgrade NPC can be blocked (Aurora owns `GameTooltip_InsertFrame`); investigation in progress
  * Blizzard's Boss Abilities timeline and boss warnings are not placed by RealUI's layouts yet, so the timeline runs down the middle of the screen through the HuD. They can be moved in Edit Mode
  * `UnitName("player")` returns the full name on Forever while `UnitName("target")` does not; Blizzard says the final behaviour is not settled
  * On Forever, unit frames, group frames, action bars, nameplates, the group finder and the config have been checked in game; the tracker, infobar, inventory, tooltips and chat have had a static pass only

## [4.0.3] - 2026-09-27 ##
### Summary ###
A hotfix for the 4.0.2 packaging. 4.0.2 began fetching LibRangeCheck-3.0 at build time, pinned to the latest upstream tag — but that tag, 1.0.17, predates upstream's Midnight support, so 4.0.2 zips shipped a range library without the WoW 12 event guard or the secret-safe range caching. Builds now fetch LibRangeCheck-3.0 from its main branch. No RealUI code changes.

### Modified AddOns ###
  * RealUI

### Fixed ###

  * fix: **LibRangeCheck-3.0 is fetched from upstream `main` instead of the latest tag.** The latest tag, 1.0.17 (minor 26), predates upstream's WoW 12 work: registering events only when `C_EventUtils.IsEventValid` accepts them, and dropping range caching that secret values break. Packaged builds now carry the current library (minor 37)
  * fix: CurseForge uploads use the correct project id (1658899) for releases, betas and nightlies, and declare the bundled Aurora as an embedded library

## [4.0.2] - 2026-09-13 ##
### Summary ###
A maintenance release. The headline fix is **nameplate health text and execute colouring recovering correctly** — RealUI had been treating "in combat" as the same thing as "auras are secret", and measurement in game proved those are unrelated: secrecy can already be on out of combat, can stay on through a combat-end edge for half a minute, and can switch on with no combat edge at all. The re-check now hangs off `C_Secrets.ShouldAurasBeSecret` instead. The durability infobar block no longer reports a reassuring **100%** when it has actually measured nothing, keybind mode's ESC really does clear the binding it says it cleared, and the tank-taunt threat cue survives matchmade raids.

Two libraries, LibRangeCheck-3.0 and LibDualSpec-1.0, are now fetched at build time instead of being committed to the repo.

Aurora updates to 12.1.0.9.

### Modified AddOns ###

  * RealUI
  * RealUI_ActionBars
  * RealUI_Dev
  * RealUI_Nameplates
  * Aurora (12.1.0.9)

### Added ###

  * add: `/rui` as a third alias for the config command, alongside `/real` and `/realui`
  * add: `/realdev aurasecrecy` — a developer probe for the aura-secrecy predicate. `watch` logs every `ShouldAurasBeSecret` / `InCombatLockdown` transition with its triggering event, and `arm` auto-fires a snapshot the moment auras go secret with nameplates up, reporting per-plate whether each aura container is forbidden and whether `SetSize`/`ClearAllPoints`/`SetPoint`/`SetShown` are refused. This is what disproved the combat proxy below, and what established that our own container writes are **not** being refused

### Fixed ###

  * fix: **nameplate health percentage and execute-range colouring could stay blank after combat, or blank out with no combat at all.** RealUI recovered these off `PLAYER_REGEN_ENABLED`/`PLAYER_REGEN_DISABLED`, on the stated assumption that health values stop being secret when combat drops. Measured in a Timewalking run, that assumption fails in three separate ways: secrecy was already on out of combat; it stayed on through a combat-end edge and remained on for a 29-second out-of-combat window; and it switched on with no combat edge at all. Combat edges are neither necessary nor sufficient. The re-check is now driven by `C_Secrets.ShouldAurasBeSecret`, carried on the cast bar's existing slow tick. The per-value `Accessible` check was always correct and is unchanged — what was wrong was only *when* we re-ran it, so the text still hides while values are genuinely secret
  * fix: **the durability infobar block could read 100% while its own tooltip listed 78–82%.** The block recomputed its percentage from scratch on every pass starting at "full", while the per-slot numbers behind the tooltip persisted from the last good read — so a pass where `GetInventoryItemDurability` returned no maximum for any slot wrote a reassuring `100%` over a true lower value. A pass that reads nothing was indistinguishable from a pass that reads everything at full. It now counts the slots it actually measured and keeps the last true value when that count is zero, rather than inventing a number. A durability block that quietly reads high is the one failure mode that costs gear
  * fix: **keybind mode said "cleared binding" and left the key on the button.** ESC printed a confirmation it had not earned, and captured keys did not display, on any bar mirroring Blizzard's binding set. Both now edit the Blizzard binding set the buttons actually read
  * fix: **the tank-taunt threat cue disappeared in matchmade raids.** The off-tank colour keys off main tank / main assist assignments, and a matchmade raid with no role requirements auto-flags arbitrarily many main tanks, so those flags carry no signal there. They are now ignored in exactly that case — mirroring what Blizzard does in its own raid frames — while the player's *assigned role* keeps counting, since a role someone chose stays meaningful where an auto-flag does not. Guarded for clients predating the API
  * fix: **name text on the small unit frames sat below the bar.** Focus, focus target, target of target and pet names are now centred on the health bar itself rather than offset from the frame's bottom edge, so the alignment holds across HuD size, the per-unit size sliders and layout changes
  * fix: **cast bar pushback text could run back over the spell icon.** The delay number was anchored once at creation and followed the time text around without ever being re-anchored, so it always grew rightward — fine on a left-anchored text block, on top of the icon on a right-anchored one. It now takes its side from the same branch as the time text
  * fix: the health-percent option description no longer claims the text returns when you leave combat. It does not; in instances secrecy routinely outlasts the fight

### Changed ###

  * chg: **LibRangeCheck-3.0 and LibDualSpec-1.0 are fetched from `.pkgmeta` at build time** instead of being committed to the repository, removing about 5,400 lines of vendored library code. Packaged builds pull the current upstream release of each; a source checkout no longer carries them, and development environments pick them up from the standalone addons `tools/config.yaml` installs. LibActionButton stays vendored — there is no upstream package source tracked for it — and keeps its BSD-3 notice
  * chg: Aurora updated to 12.1.0.9 — fixes an error at login from the chat edit-box border hook, which read the channel from whichever chat edit box was open rather than from the one being updated, and so indexed a nil whenever nothing was open. It affected any chat window whose default target is a channel, and also coloured those borders from the wrong channel when it did not error

## [4.0.1] - 2026-08-29 ##
### Summary ###
A maintenance release for the objective tracker and the Delves companion panel. **The objective tracker is skinned again** — it has rendered with Blizzard's styling since 4.0.0 shipped with that skin gated off, because it was aborting tracker layout in LFR and delves. The throw is guarded at its source: Blizzard's own `ShouldShowMawBuffs` reads a player aura without a guard, and under WoW 12's secret-aura rules that read errors rather than coming back empty once addon code is anywhere in the execution. On the Delves side, the companion abilities panel gets the page arrows and skin it was missing, hovering the companion portrait no longer throws, and both Delves companion frames can be dragged. Thanks to Numy for the workaround.

Aurora updates to 12.1.0.8.

### Modified AddOns ###

  * RealUI
  * Aurora (12.1.0.8)

### Changed ###

  * chg: Aurora updated to 12.1.0.8 — **the objective tracker skin is enabled again**, gated off since 12.1.0.5; a full play session produced no tracker errors. This removes the symptom rather than the cause: the skin still writes to tracker frames in ways the taint-safe rewrite is meant to eliminate, and the gate is one flag away if faults return. The world-event/scenario widget skin stays gated, so those widgets keep Blizzard's styling for now

### Fixed ###

  * fix: **the objective tracker threw "Auras cannot be accessed when secret while tainted by 'RealUI_Skins'" in LFR and delves**, taking the stage block down mid-layout. Blizzard's `ShouldShowMawBuffs` reads `GetAuraDataByIndex("player", 1, "MAW")` unguarded, and all three of its callers sit inside the tracker's own update and layout path. It is wrapped to answer `false` when the client reports auras as secret — the only honest answer at that point, and the Maw/Torghast surface it gates is legacy content
  * fix: **the Delves companion abilities panel is skinned** — two blank boxes where the page arrows belong, plus a stock close button, role dropdown and portrait ring. The arrows went through a skin function that clears a button's textures, so Blizzard's art was stripped with nothing put back; the panel also inherits a portrait template whose child frames the texture strip never reaches
  * fix: **hovering the Delves companion portrait no longer errors** with `attempt to perform arithmetic on a secret number value`. Skinning the tooltip hierarchy makes a widget height read back secret, which Blizzard's tooltip code then adds padding to. The guard the skin already carried had never applied — it patched the mixin rather than the frame the game had already copied it onto — and it now sits where the call actually runs, with the tooltip show that the throw used to skip re-asserted
  * fix: **both Delves companion frames can be dragged.** The abilities list was in no drag list at all, and the configuration frame was registered as an always-loaded frame when it belongs to a load-on-demand addon, so the drag hook ran before the frame existed and never took

## [4.0.0] - 2026-08-26 ##
### Summary ###
RealUI 4.0.0 completes the de-bundling: the package now contains **only RealUI's own addons**, plus the embedded Aurora and the standard embedded libraries (Ace3, oUF, LibActionButton, LibSharedMedia). Three new RealUI-owned components take over from the addons that used to be bundled — **RealUI_Nameplates**, a clean-room rebuild of the classic KUI look on WoW 12's secure aura containers and engine castbars; **built-in party/raid frames** on the same oUF 14 foundation as the rest of the HuD; and **RealUI_ActionBars**, six bars on LibActionButton-1.0 laid out directly from the HuD settings. Grid2, BadBoy and Masque remain supported as optional installs — put one back and RealUI configures it as before while the built-in replacement stands down. Bartender4 and Platynator support is removed; `/rab import` converts old Bartender4 keybinds and bar tweaks, and runs once automatically on first load after upgrading.

Upgrades are opt-in by design — the "new defaults" picker lists every default that changed since 3.4.0 and applies only what you tick, and when a release updates the shipped Edit Mode layout, yours is backed up first and `/realui editmode restore` puts it back.

Underneath, the WoW 12 hardening campaign continues: secret-value guards across the HuD, auras, nameplates and skins; EditMode layout writes gated to user-initiated scopes; and a taint hunt that closed the injectors behind the delve tracker breakage, the login-time chat taint, and the talent-hover action-bar poisoning. The remaining world-map errors were traced to a confirmed Blizzard engine bug ([WoWUIBugs #453](https://github.com/Stanzilla/WoWUIBugs/issues/453)).

Aurora updates to 12.1.0.7.

### New AddOns ###

  * RealUI_Nameplates
  * RealUI_ActionBars

### Modified AddOns ###

  * RealUI
  * RealUI_Auras
  * RealUI_Config
  * RealUI_Dev
  * RealUI_Inventory
  * RealUI_Skins
  * RealUI_Tracker
  * Aurora (12.1.0.7)

### Added ###

  * add: **RealUI_Nameplates** — clean-room KUI-style nameplates replacing bundled Platynator: engine-driven castbars (duration-object timers, interrupt-ready lavender/red coloring, uninterruptible shield + tint, empower stage ticks), three aura rows (your debuffs, crowd control, dispellable/enrage buffs with dispel-type borders) on Blizzard's secure aura containers, execute→casting→class→tapped→threat→reaction health coloring with off-tank awareness, name-only friendly plates with role colors, per-state alpha (target always full), configurable aura anchors — options in `/realui` → Nameplates and `/rnp`
  * add: **built-in party/raid frames** (HuD UnitFrames) replacing bundled Grid2: oUF 14 secure headers covering party, flex, and full 40-man raids; class-colored health with incoming heals and absorb bars; deficit/status text (charmed/feign/offline/dead/vehicle) and name; dispellable-debuff center icon and my-HoTs/shield left icons with a curated-list filter toggle; role/leader/assist/raid-marker/ready-check indicators; threat and healer target borders; out-of-range fading; Clique click-casting support; config-mode shows a 20-man placeholder grid for positioning; options under Unit Frames → Raid
  * add: **RealUI_ActionBars** — six action bars on LibActionButton-1.0 (BSD-licensed) replacing bundled Bartender4: bar positions computed live from the RealUI HuD settings (layout/spec/HuD-size changes re-flow the bars automatically), full paging incl. Druid prowl page, stance and pet bars (adopted Blizzard buttons — clicks stay Blizzard-secure), bar 1 pressed by your existing ACTIONBUTTON keybinds, hover keybind capture via `/rab bind`, per-bar visibility conditionals with an opt-in fade state, Naga bar (`/naga`), RealUI button skin built in with automatic Masque handoff when Masque is installed, `/rab` config (also reachable from the Action Bars HuD page)
  * add: `/taintscan` field-level taint scanner; `/taintlogging` gains a level argument (bare toggle uses level 1)
  * add: `/realui devcheck` — reports any dev or diagnostic setting left in a non-shipping state (taint logging still on, the `GameTooltip_InsertFrame` A/B toggle, disabled skins, leftover harness keys). Worth running before reporting a bug: a stale toggle from an earlier debugging session looks exactly like a fault
  * add: dev A/B toggle `/auroraInsertFrame` for the GameTooltip_InsertFrame taint investigation (registration now load-order safe)
  * add: README "Recommended optional AddOns" section — BadBoy, Grid2, and Masque as supported optional installs with auto-detection
  * add: **cast bars and the class resource can be pinned to a unit frame** — a new "Anchor To" option (Screen / Player / Target / Focus) on the Cast Bars and Class Resource config pages; pinned elements follow their unit frame, and dragging one in config mode saves the offset relative to that frame instead of the screen. Switching between screen and pinned keeps the element visually in place rather than teleporting it
  * add: **instant loot** — with auto-loot on, every eligible slot is looted immediately and the loot window never opens. Slots that cannot be looted (full bags, a locked slot) are left alone and the window opens with a sound instead of silently dropping them; bag-family and partial-stack checks mean no loot call is issued that the server would refuse. Account-wide toggle under UI Tweaks
  * add: **auto-repair at merchants** — repairs all gear on the first visit to a repair-capable vendor, optionally from guild funds when your allowance covers the cost, otherwise your own money; prints the amount, or says so when you cannot afford it. Toggles under Core → Infobar → Durability Settings, alongside the existing repair-mount picker
  * add: **horizontal party layout** — party frames can be arranged in a row instead of a column, and party now has its own anchor (`RealUIPartyAnchor`) separate from raid, movable in config mode
  * add: `/realdev bagmenu` — diagnostic reporting per-row checkbox state in the inventory "Choose bag" menu
  * add: **choose your own Edit Mode layouts per role** — two pickers in HuD config → General select which Edit Mode layout RealUI keeps active for DPS/Tank and for Healing. A user-made layout can now be the one RealUI re-asserts on reloads and spec swaps instead of being replaced by it; the RealUI layouts stay the maintained defaults, and a configured layout that gets deleted falls back to them
  * add: **a "new defaults" picker** (`/realui newdefaults`) — WoW only applies changed defaults to settings you have never touched, so every improvement to a default was invisible to existing profiles. The picker lists each default that moved since 3.4.0, marks the ones your profile already matches, and applies only what you tick. Elements pinned to a unit frame move to their new default position rather than staying put. Opens itself once per character, then only on request
  * add: **per-component on/off switches** — `/realadv` → Core → Components turns the optional suite addons (Combat Text, Inventory, Nameplates, Tooltips, Auras, Tracker, Chat, Action Bars) on and off per character without going near the AddOn list, with a reload prompt where the component needs one
  * add: **an Action Bar Layout step in the install wizard** — pick how many bars sit centre versus bottom and which side the side bars take, with a live schematic that redraws as you choose. Reachable afterwards from HuD config → Other → Action Bars
  * add: **RealUI_ActionBars settings embedded in the RealUI config tree** — Advanced Options → Action Bars, alongside the standalone `/rab` window, following the RealUI_Auras precedent. A component switched off renders an explanatory stub instead of vanishing from the tree
  * add: **the vehicle exit button is positioned by RealUI**, with its own scale and position settings, and re-asserts itself when Edit Mode moves it
  * add: boss frame **alternate-power-only** toggle (oUF `displayAltPowerOnly`), off by default
  * add: RealUI's own fonts on action bar button text — the number face for hotkeys and counts, the text face for macro names
  * add: **a per-character bag position lock** — a padlock button beside the bag close button freezes the bag position; the bank locks separately from your bags, and locking freezes the whole cluster including categorized bags, so an alt never inherits a main's lock
  * add: **a notice when a core HuD component is switched off** — roughly eight seconds after login RealUI names any core piece (cast bars, unit frames, class resource, spell alerts, infobar) disabled in the active profile, and says plainly that it is a setting rather than a fault. `/realui devcheck` reports the same. A switched-off component is otherwise indistinguishable from a broken one — a stale flag from a 3.x-era fault left cast bars off in a healing profile for months with nothing on screen to explain it. A normal login stays silent
  * add: dev diagnostics for the reference-layout work — `/realdev layoutdump` captures every HuD anchor (including group frames) as pasteable values, `/realdev grid [px]` overlays an alignment grid, and `totshape`/`ufvert`/`totwatch`/`smallnames`/`fillstate`/`copydiag` probe the unit-frame and chat-copy faults they were built to chase
  * add: **filter, sort and duration controls on the unit frame aura groups** — player buffs, target buffs and target debuffs each carry a filter preset (everything / only yours / dispellable), a sort order, and a maximum-duration cutoff, resolved through the engine's own candidate filters and applied live without a reload (HuD → Units)
  * add: **Infobar font settings** — Core → Infobar → Font picks the family and size; size 0 follows your chat font
  * add: **"Re-attach elements to sliders"** (HuD → General) — hand-dragged HuD elements stop following the Vertical and Anchor Width sliders by design, and there was previously no way back; this returns them to slider control, and can be undone until you reload
  * add: **the pet, target-of-target and focus-target frames can be pinned** to their primary frame through the same "Anchor To" option as the cast bars, so they follow it; offset inputs grey out while the frame mover owns the frame
  * add: **the Edit Mode layout is backed up before RealUI rebuilds it** — a release that changes the shipped layout has to rebuild the auto-generated RealUI layouts, which used to silently discard hand-placed frames. The previous layout is now saved first, `/realui editmode` lists what is stored, and `/realui editmode restore` puts it back. Assigning a layout of your own to a role (HuD config → General) keeps RealUI's hands off it entirely

### Changed ###

  * chg: **the package no longer bundles third-party addons** — BadBoy(+CCleaner/Guilded), Bartender4, Grid2(+LDB/Options/RaidDebuffs), Platynator, and Masque are out of the zip. Grid2 and BadBoy remain supported: installing one makes the RealUI replacement stand down and RealUI applies its classic profile as before
  * chg: **Bartender4 support is removed** — RealUI no longer drives BT4 profiles, layout, or dual-spec sync; the bars scope now switches RealUI_ActionBars profiles instead (existing profile exports and scope links keep working). If Bartender4 is loaded, RealUI's bars stand down to avoid doubled bars. Upgrading users get their BT4 keybinds and bar tweaks converted once automatically; `/rab import` re-runs the conversion manually
  * chg: **Platynator support is removed** — the bundled Platynator profile, addon-control integration, and profile migration tool are gone; RealUI's nameplates still stand down if Platynator is loaded, but its profile is yours to configure
  * chg: **`/realui reset` now asks before destroying anything** — it used to wipe every setting for every character instantly with no confirmation, the only destructive command in the suite that never asked. It now offers "This Character" or "Everything", the latter behind a second confirmation. "This Character" wipes every RealUI setting stored against that character — layout, spec-profile mapping, Edit Mode choice, Infobar state, and that character's entry in each suite addon — while account-wide settings and your other characters stay untouched. `/realui resetchar` and the new `/realui resetall` stay as unprompted quick paths
  * chg: a full reset now clears **all** RealUI settings — skins, auras, nameplates, tracker, inventory, tooltips, chat, combat text and bars — instead of leaving half the suite configured. Third-party saved variables are never touched: Bartender4 and Platynator data belongs to your own installs (support removed), and the captured error log is kept so a UI reset does not throw away bug reports
  * chg: the Advanced AddOn List "RealUI" set counts only addons actually installed (optional addons no longer over-report), and gains RealUI_ActionBars/RealUI_Nameplates entries
  * chg: the Action Bars HuD config button opens RealUI_ActionBars settings
  * chg: Grid2 modernization dev-test skips cleanly (instead of failing) when Grid2 is not installed
  * chg: Clique added to OptionalDeps so click-casting registration catches the group headers
  * chg: **cast bars and class points are pinned to their unit frames by default** — they follow the player, target and focus frames instead of sitting at fixed screen positions. Screen anchoring stays available per element via "Anchor To", and existing profiles keep their saved placement until they accept the change from `/realui newdefaults`
  * chg: **"Link Layouts" is a single account-wide setting** rather than one copy per layout, which could previously read on in one layout and off in the other at the same time
  * chg: **the map coordinate overlay is retired** — Blizzard's native coords panel renders the same player and cursor values from inside secure code, so RealUI's hand-rolled overlay (which had to dodge the world-map pin taint path by hand) is gone and the two native CVars are enabled during setup instead. Existing installs need to re-run Display Setup, or tick "Player/Cursor map coordinates" in Interface options, to turn them on
  * chg: the 4K Desk display preset now boosts infobar and HuD config bar scaling to match 4K Theater — pixel-perfect at 2160p lands near 0.36 effective scale, which left those elements too small to read. Re-run Display Setup to pick it up
  * chg: the inventory "Warbound until equipped" bag filter now uses Blizzard's own label instead of the raw internal name
  * chg: LibRangeCheck-3.0 upgraded from 1.0.17-10 to 1.0.17-13
  * chg: **unit frame aura icons default to 28px** (player buffs, target buffs and debuffs) and their timers are drawn by oUF instead of the cooldown spiral's own countdown numbers, which cannot be restyled by an addon — one compact timer per icon at the bottom of the art. Existing profiles keep their saved size until changed
  * chg: the raid Enabled and Horizontal party layout toggles now prompt for a reload — both are spawn-time secure-header settings, and applying them live left the frames in a stale layout
  * chg: the Groups config tab is now "Party / Raid" and carries the party-specific options; party and raid share the same cell settings, so a separate tab would have shown every control twice
  * chg: Status Text on unit frames defaults to **Both** (health and power). The previous default rendered as blank, which cost at least one tester a death for want of a visible health value
  * chg: spell alerts are anchored to the screen centre and sized by their own scale setting, instead of riding the HuD vertical slider — they are meant to frame your character, not move with the UI. The width slider is replaced by a scale slider
  * chg: Aurora updated to 12.1.0.4 — the delve objective-tracker taint is resolved (see Fixed); chat skin restored to the "Skin Chat" setting; delve entry screen, delve tracker block and criteria bars, reputation filter dropdown and collapse buttons, spellbook, professions, quest log headers, calendar, chat scroll arrows and world map buttons all skinned or repaired; first skins for the icon-bearing UI widget templates. Supersedes 12.1.0.3 — reputation frame rebuilt for 12.1's ScrollBox (rows, headers, and bars were entirely unskinned because the old pre-ScrollBox hooks no longer exist; at-war factions are tinted red again, which Blizzard shows nowhere in the list); item quality borders hidden on bags and vendors again (12.1 routes them through a mixin method the old global hook never saw); dropdown menu backgrounds no longer inherit Frame Opacity, which could make them unreadable; new skin for the scenario/delve Tiered Entrance Traits flyout; talent-derived frames no longer have their own backdrop stripped immediately after it is applied (Altar of Corrosion and other Generic Trait layouts rendered with no frame at all); Achievements header restructure, profession spec tab lock icon, and housing/endeavor toast effect layers; skinned-state tracking moved off Blizzard frame tables into a weak side table. Also carries 12.1.0.2's secret-value guards across the retail skin hooks
  * chg: **the PvP match scoreboard no longer errors and renders fully skinned** — the post-match table threw repeatedly on values the engine hides during a match, and its scroll areas drew without a backdrop; reward loot buttons are square like the rest of the UI
  * chg: Aurora updated to 12.1.0.5 — scrollbar arrows now match Aurora's style from login instead of switching after the first scroll (and no longer flicker back on hover); the chat return-to-bottom arrow finally matches the other two, with the unread-below pulse kept; community/guild avatars and Club Finder logos load again (the skin's icon crop was making a protected call refuse them); the vehicle/override action bar is skinned. **The objective tracker and world-event widget skins are temporarily disabled**: they were found writing the tracker's internal layout state under addon taint, which broke protected reads mid-delve; both return after a taint-safe rewrite (tracker and widget areas render with Blizzard's styling until then)
  * chg: **bags open bottom-right by default** instead of the top-left corner, where they covered the minimap; the cluster grows up and left from there. Existing characters keep their saved position
  * chg: the default chat position now clears the Infobar at any resolution — the old fixed offset put the chat box on top of the bar at high display scales. Applies to new installs and setup re-runs
  * chg: **action bar options no longer offer settings the HuD layout owns** — rows, grow direction and position on bars 1–5 are computed by the layout (swaps, spec changes and HuD size re-flow them), so those controls are hidden there with a note, and stay available on bar 6. Button size, padding, scale and the rest were always yours and stick as before
  * chg: unit frame aura timers read `51m`, `3h`, `2d` instead of `51 m` — the timer text now uses a structured engine format with magnitude tiers rather than the locale's spaced abbreviation
  * chg: **target debuffs show only the ones you cast**, sorted by time remaining — the row used to show every debuff from every source, which on a group target is dozens of icons carrying nothing you can act on. "Everything" is one dropdown away (HuD → Units → Target); existing profiles keep their setting and are offered the change through the new-defaults picker
  * chg: **"Link Layouts" starts off** for new installs — it makes every position change apply to both layouts, which surprised people who had not asked for it. Existing settings are unchanged, and the setting is account-wide
  * chg: **the objective tracker's default position clears the right-hand action bars** — the shipped offset sat inside the side-bar column, and the Edit Mode template and the tracker's own seed disagreed about where the tracker belonged, with the worse value winning. The offset is now derived from the bar geometry in one place both readers share
  * chg: **nameplate debuffs centre above the plate** instead of anchoring to its left edge and overflowing past its right; centred anchor presets are available for every aura row
  * chg: **the world-map errors are documented as a Blizzard engine bug** — the blocked `SetPassThroughButtons` on opening the map, the secret-value errors on POI tooltips, and the quest-offer pin errors are all one confirmed engine fault ([WoWUIBugs #453](https://github.com/Stanzilla/WoWUIBugs/issues/453)) that fires for any addon with map pins; a controlled elimination of seven RealUI-side candidates confirmed none of it is fixable from an addon. A redundant super-tracking subscription found during that work was removed — it ran a full point-of-interest rebuild twice per change
  * chg: Aurora updated to 12.1.0.6 — the world-map hooks that tainted the map-open path are gone (the NavBar nudge and border restyle now ride Blizzard's own minimize/maximize events); the chat system is no longer tainted at every login (chat-config tabs are skinned on the frame's OnShow instead of wrapping the tab pool Blizzard acquires from); auction house and item-link comparison tooltips have their backdrop again via GameTooltip's taint-safe path; community and guild list entries are skinned again through Blizzard's own per-element callback; the battleground scoreboard builds without errors and its reward icons are square
  * chg: Aurora updated to 12.1.0.7 — hovering a talent button no longer poisons the action-bar highlight system for the rest of the session; the cosmetic hook responsible is removed outright, so the rotating gold sheen on talent nodes returns until a taint-free suppression lands

### Fixed ###

  * fix: **the delve objective-tracker error** — "Auras cannot be accessed when secret while tainted by 'RealUI_Skins'" fired in delves and aborted tracker layout. Two things had to be true: Aurora wrote four shared font globals (any addon writing a global taints it permanently, and every later reader inherits that), and the tracker skin stored fields directly on `ScenarioStageBlock` — the very frame whose `LayoutContents` reads auras. Removing the frame writes broke the chain; the chat skin, force-disabled while this was chased, is back under its own setting. Verified across a full delve with `taintLog 2`
  * fix: **layout switching no longer resets your settings** — three separate causes: HuD positioning overwrote saved values with recalculated defaults on every switch (UI vertical position, action bar heights, cast bar offsets); the profile coordinator still only switched Bartender4's database, so `RealUI_ActionBarsDB` never followed RealUI ↔ RealUI-Healing; and frame positions were restored against the previous profile's saved coordinates, which is what stranded focus and focus-target frames. `RealUI_ActionBars` also stopped force-writing button size, padding and scale on every recompute
  * fix: **bar profiles never followed layout switches at all** — the scope-link defaults were declared per-profile while the coordinator reads them per-character, so the table never existed and every scope read as unlinked
  * fix: **world markers did nothing when clicked** — the buttons carried the right secure attributes but never registered for clicks, so the secure handler was never dispatched. Both click phases are registered, since the handler acts on down or up depending on the "cast on key down" setting
  * fix: unit frame **buffs and debuffs no longer overlap** where they meet in the middle of the target frame, and their timers are legible
  * fix: **spell alerts** no longer move with the HuD vertical slider
  * fix: **the LFG eye** stays docked to the minimap — Blizzard's micro-menu layout pass re-anchors it on every update, which RealUI's one-shot setup never survived — and now follows the minimap's configured corner
  * fix: **minimap buttons from LibDBIcon** (Details and others) are collected into the button collector instead of staying stuck to the minimap
  * fix: **infobar tooltips** for Currency, Friends and Guild rendered far larger than the rest — those three use a text-table provider that ran its widths and row heights through physical-pixel scaling while LibQTip lays out in UI units
  * fix: **the hearthstone infobar block can be dragged** like every other block; its secure casting overlay was swallowing the drag
  * fix: **action bars** — side bars sit fully on screen with abbreviated keybind text, the vertical slider works on every layout, cooldown swipes fill the button face, the assisted-combat spinner is constrained to its button, and configured padding is now the actual visible gap (borders were not counted, so 0 overlapped and 4 gave 2px)
  * fix: **party frame** role, leader and raid-marker icons render above the health fill instead of behind it
  * fix: **boss frame debuffs** anchor to the frame's left edge and grow left
  * fix: **nameplate** aura timers are legible and the classification icon no longer overlaps castbar icons
  * fix: focus, focus target, target-of-target and pet name text sits on the bar baseline
  * fix: WoW 12 secret-value hardening across the HuD — `UnitIsPVP`/`UnitClassification`/health-color chain guards (secret table keys error like secret booleans), status/end-box unit queries guarded with `issecretvalue`, secret-safe PvPIndicator override for boss/arena frames (upstream oUF passes a secret honor level to `C_PvP.GetHonorRewardInfo`; logged upstream)
  * fix: RealUI_Auras no longer errors when the aura LIST itself is secret for tainted code (hostile/target units in combat) — the scan degrades to empty for that redraw; the full secure-container migration is tracked for a follow-up
  * fix: EditMode layout writes gated behind user-initiated scopes — automatic SaveLayouts calls tainted layoutInfo and made CooldownViewer throw on every UNIT_AURA
  * fix: config setup error when nameplates are activated
  * fix: `/auroraInsertFrame` registration no longer errors when RealUI_Skins loads before the RealUI core addon
  * fix: **RealUI_Auras options never appeared** — the addon errored on load looking up AceConfigRegistry, which lives in the load-on-demand config addon; the Auras group is now pulled into the options tree by RealUI_Config rather than pushed into it, so it no longer races the registration
  * fix: RealUI_Tracker options had the same problem more quietly — its config never reached the options tree at all
  * fix: **dragging an infobar block broke it** — the block was unanchored mid-drag, which then errored every frame until it was dropped, and left the block's tooltip anchored to nothing
  * fix: friends list errored on Battle.net friends who are online but not in a game
  * fix: spell alert and other HuD config sliders no longer error on a partly-populated layout
  * fix: **item icons in bags and at vendors kept Blizzard's rounded quality border** instead of RealUI's square one
  * fix: regular bag slots were never skinned at all — they now get the same treatment as bank slots, which also restores the yellow quest-item border
  * fix: action bar buttons show their backdrop again (empty slots were fully transparent), and the hover, pushed, and checked overlays are flat and square instead of Blizzard's oversized rounded glow
  * fix: **party/raid frames no longer default on top of the action bars** — they use per-layout positions measured from a hand-tuned reference layout: left edge at mid-height for DPS/tank, and for healing the group block sits in the gap between the action bars. Party and raid share the same region so the block does not move as the group grows, but each is independently movable
  * fix: **every frame you had not moved jumped to screen centre when switching layout** — the profile-switch path restored positions unconditionally, and the window library centres any frame with no saved position ("smack it in the center", as its own source puts it). A reload corrected it because the startup path had the guard the switch path was missing. Group frames showed this most obviously, but it applied to every movable frame
  * fix: **cast bars and the class resource pinned to a unit frame lost their pin on every layout switch** — the same profile-switch path never re-applied unit-frame anchoring, so pinned elements fell back to screen positioning
  * fix: **action bars sat about 150px too high in the Healing layout** — `HuDY` and `ActionBarsY` were absent from that profile and were read as zero rather than falling back to the layout's own defaults, so the bars were positioned against screen origin instead of the intended baseline
  * fix: **the vehicle exit button never appeared** — Blizzard parents it to the main action bar, which RealUI hides wholesale, so no amount of showing it could make it render. It is now re-parented and positioned by RealUI
  * fix: **`/naga` did nothing** — the Naga bar stayed hidden however often it was toggled. WoW's secure state driver only writes a visibility attribute when the value *changes*, and the cached hidden state survived unregistering the driver, so a re-enabled bar was told to hide forever. The command also called a bar-refresh function that did not exist, and a layout refresh was re-hiding the bar behind it
  * fix: reload prompts no longer stack on top of the install wizard during first-time setup
  * fix: the inventory "Choose bag" menu no longer drops every remaining filter when one entry is missing, and menu labels no longer overdraw their checkbox
  * fix: removed leftover debug output that printed to chat for every item on every bag update
  * fix: spell alert width slider minimum no longer floors above its own default
  * fix: guarded the cooldown hook against forbidden cooldown frames
  * fix: **the small green box on the action bars** — it was the action bar library's equipped-item indicator, a green border drawn on any button holding currently equipped gear, re-shown on every button update past the skin's one-time hide. It stays hidden now; the empty-slot "add row" artwork is suppressed on every update as well
  * fix: **dispellable debuffs on the target frame no longer draw a doubled icon** — the engine stamped its full-size border artwork over the cropped icon whenever a debuff carried a dispel type. The border texture is now preserved as RealUI's own 1px button border and the engine only colors it, so a dispellable debuff reads as a color-coded border instead of two stacked squares (raid frames use the same path)
  * fix: the HuD config's "AddOn Control" and "Display Setup" buttons toggle their panel closed on a second press, matching "Advanced Options"
  * fix: **categorized bags can be dragged** — dragging any bag moves the whole cluster; previously only the primary bag responded
  * fix: **both unit frames slid to the middle of the screen** whenever anything recalculated HuD positions — most visibly on touching the HuD Vertical slider. A missing width value was read as zero instead of falling back to the shipped default, collapsing the unit frame spacing from 380 to 80. The frames looked right at login only because they are placed before the first recalculation runs
  * fix: **the HuD Vertical slider did nothing on some characters, and "Link Layouts" did not link** — the config panel and the positioning code resolved the current layout differently, so slider writes landed in one layout's table and were read back from the other; and the link itself was only ever a one-shot copy taken at the moment you ticked it, so every later slider move applied to just one layout. Position edits now mirror to both while linked
  * fix: saved HuD positions survive reloads and spec swaps reliably — the same missing-value handling was also placing the Healing layout's action bars incorrectly
  * fix: **the spellbook "not on any action bar" indicator** is square like the rest of the UI, instead of a rounded glow overhanging the icon by several pixels
  * fix: dragging a frame whose position is locked no longer throws an error
  * fix: the bottom action bar row derives its clearance from the larger of the live Infobar height and the scaled bar constant, so an Infobar caught mid-construction can no longer seat the row on top of it
  * fix: **target-of-target and focus-target no longer flicker** or change height when other unit frames are adjusted. Three separate faults stacked here: an eventless status poll was disabling bar smoothing and re-tessellating the angled fill every tick, the trapezoid vertex writes were unguarded, and `SetReverseFill` re-anchored the fill even when the direction had not changed
  * fix: **copying chat came out completely blank** whenever the buffer held a Battle.net friend name — one protected `|K` sequence makes the edit box refuse the whole `SetText`, so a single line silently emptied the window. Those sequences are replaced with `[BNet]`, and the copy window scrolls back to the top instead of opening parked past short content
  * fix: **frames could get stuck mid-drag in config mode** — the player and focus cast bars especially would not release, and blocked clicks everywhere else until a reload. The drag now always stops the move, and coordinate reads are guarded against the secret values that were throwing mid-drag
  * fix: **the class resource teleported after being dragged** while pinned to a unit frame — screen coordinates were being written into an anchor-relative setting, so the next refresh read them as an offset from the frame
  * fix: **the pet and stance bar decorations are back** — the event that draws them was registered inside a branch that only ran when Bartender4 was installed, so once it was gone they never appeared at all
  * fix: **auto-attack no longer flashes a red box larger than its button** — the flash overlay is atlas-sized artwork and overhung RealUI's 27px buttons
  * fix: **an error storm in battlegrounds** — nameplate class colours, role and classification reads went through values the engine hides in combat; they are now guarded, and fonts are set when the plate is created rather than on every update
  * fix: movers for unnamed frames show a readable label built from the module and setting instead of a frame path ending in a hex address
  * fix: the objective tracker and chat config panel are exempt from the config-mode frame stripes — the stripe textures were addon-owned writes onto frames whose updates are secure
  * fix: **the nameplate absorb bar tracks in combat** — it now runs on the engine's heal-prediction calculator (the same one the health element uses) instead of computing health + absorb in addon code, which WoW 12 forbids mid-combat; the overlay spans from the health fill's edge so no arithmetic is needed anywhere
  * fix: the secret-value guards on nameplate texts, raid cell texts, the castbar interrupt check and cooldown timers now check accessibility up front instead of catching the engine's refusal — same behaviour, but ~2,400 taint-log entries per session stop being generated, which is what made the remaining log readable enough to find real taint bugs
  * fix: **a session-wide taint source in the skin engine is closed** — a global `SetCVar` hook marked every Blizzard execution that set any CVar as addon-tainted; it is replaced by an event listener. Decorative stripe textures are also no longer added inside the objective tracker or chat config, where secure code picking them up spread the taint further
  * fix: the Omnium Folio / expansion landing page button docks to the minimap corner again — each overlay refresh re-anchored it to Blizzard's default position, leaving it floating below the map
  * fix: **saved HuD positions stop disappearing** — the settings system deleted any saved position that happened to match its own default, silently, on reloads and spec swaps; this is very likely behind every "my layout reset itself" report of the beta cycle. Two accomplices went with it: linked changes never actually reached the other spec's settings, and a stale per-spec snapshot overwrote them again on every swap. Positions already lost to it cannot be restored, but they stay put now
  * fix: **linked action bars land in the same place in both specs** — the two layouts measure bar height from different baselines, so copying the number verbatim put the Healing bars about 46px lower, on top of the Infobar; linked position writes are now translated through each layout's own baseline
  * fix: **"Use Large HuD" could differ between your specs without you changing it**, which made identical position numbers render in visibly different places; linked layouts now link the HuD size as well, so they look the same rather than merely holding the same numbers
  * fix: **blocked-action errors on the action bars in combat**, most often in delves — `SetShown` blocked, cooldown spirals refusing to draw. RealUI parked Blizzard's own bars but never silenced them, so Blizzard's code kept running on the hidden frames in the background
  * fix: **the stance and pet bars were unskinned** with Bartender4 out of the picture — once its support was removed, nothing in the package was skinning the adopted Blizzard buttons at all
  * fix: gold "new spell" boxes no longer overhang their buttons onto their neighbours after a spec swap
  * fix: **a fresh install no longer breaks half-way through starting up** — a brand-new install hit an error during initialization and everything after that point silently never ran, including every slash command, so `/realui` and `/rl` simply did not exist. Existing installs were unaffected
  * fix: **the gap between aura icons is the gap you see** — the configured spacing was passed where the layout engine never read it, and each icon's border sits outside its own rect, so icons rendered flush with overlapping borders; they now sit 2px apart, matching the action bars
  * fix: the minimap info labels line up when the minimap is anchored to a right-hand corner
  * fix: world markers follow the minimap to whichever side faces the screen interior instead of running off the edge
  * fix: hovering points of interest while flying no longer errors from the tooltip skin
  * fix: **the install wizard and the "new defaults" window look like RealUI** — borders, buttons, checkboxes and the dropdown were all stock Blizzard widgets
  * fix: the wizard's action bar schematic draws two right-hand side bars stacked in one column, which is what the layout engine actually builds — it used to show them side by side
  * fix: **the install wizard leaves an upgrading character on current defaults** — four stacked faults, each masking the next: the chat placement step no-opped on a flag every upgrading character carries; the Edit Mode template held a stale exported chat position that put the frame back on every login; nothing in the install path applied the bag default at all; and the targeted fix for the template could not find its entry because saved layout data indexes systems differently than the template does. All four are fixed, and the new-defaults picker now stays silent after a wizard run unless something is genuinely left to offer
  * fix: **the optional GCD bar no longer errors on every global cooldown** — oUF 14 hands the callback a duration object rather than a number of seconds, and reading it as a number threw on every global once the bar was enabled; the window is now timed from the cooldown data itself
  * fix: leaving combat no longer prints a burst of `UnitIsPVP` errors — the PvP indicator override tolerates the unitless events oUF registers it for
  * fix: infobar odds and ends — hovering a block no longer errors before the skin database exists, the "all blocks" toggle in `/realadv` works through every state, and the SimulationCraft block no longer draws its own name twice ("Show label" now controls it)
  * fix: **Infobar font size 0 actually follows the chat font now** — the chat-size read truncated a multiple return, so it always came back empty and size 0 silently used the fixed fallback instead; close enough to the default chat size that it looked right



## Detailed Changes ##
[Unreleased]: https://github.com/RealUI/RealUI/compare/4.5.0...develop
[4.5.1]: https://github.com/RealUI/RealUI/compare/4.5.0...4.5.1
[4.5.0]: https://github.com/RealUI/RealUI/compare/4.4.1...4.5.0
[4.4.1]: https://github.com/RealUI/RealUI/compare/4.4.0...4.4.1
[4.4.0]: https://github.com/RealUI/RealUI/compare/4.3.3...4.4.0
[4.3.3]: https://github.com/RealUI/RealUI/compare/4.3.2...4.3.3
[4.3.2]: https://github.com/RealUI/RealUI/compare/4.3.1...4.3.2
[4.3.1]: https://github.com/RealUI/RealUI/compare/4.3.0...4.3.1
[4.3.0]: https://github.com/RealUI/RealUI/compare/4.2.9...4.3.0
[4.2.9]: https://github.com/RealUI/RealUI/compare/4.2.8...4.2.9
[4.2.8]: https://github.com/RealUI/RealUI/compare/4.2.7...4.2.8
[4.2.7]: https://github.com/RealUI/RealUI/compare/4.2.6...4.2.7
[4.2.6]: https://github.com/RealUI/RealUI/compare/4.2.5...4.2.6
[4.2.5]: https://github.com/RealUI/RealUI/compare/4.2.4...4.2.5
[4.2.4]: https://github.com/RealUI/RealUI/compare/4.2.3...4.2.4
[4.2.3]: https://github.com/RealUI/RealUI/compare/4.2.2...4.2.3
[4.2.2]: https://github.com/RealUI/RealUI/compare/4.2.1...4.2.2
[4.2.1]: https://github.com/RealUI/RealUI/compare/4.2.0...4.2.1
[4.2.0]: https://github.com/RealUI/RealUI/compare/4.1.1...4.2.0
[4.1.0]: https://github.com/RealUI/RealUI/compare/4.0.3...4.1.0
[4.0.3]: https://github.com/RealUI/RealUI/compare/4.0.2...4.0.3
[4.0.2]: https://github.com/RealUI/RealUI/compare/4.0.1...4.0.2
[4.0.1]: https://github.com/RealUI/RealUI/compare/4.0.0...4.0.1
[4.0.0]: https://github.com/RealUI/RealUI/compare/3.4.0...4.0.0
