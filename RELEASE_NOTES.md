# BetterBlizzPlates 2.2.6e
## All versions
### Tweak
- Updated the Discord invite link.
### Bugfix
- Interrupt CD Color: Fix castbars flashing their default color when a cast ends while your interrupt is on cooldown.
## Retail & Forever
### Tweak
- Totem Indicator: Turning off "Hide HP" now asks for a reload.
### Bugfix
- Interrupt CD Color: Fix uninterruptible casts changing to the interrupt color when they end.
- Totem Indicator: Fix the healthbar color showing on totems with "Hide HP" on in bgs sometimes.
## Retail
### Bugfix
- Fix Interrupt CD Color not working after 12.1.7.

# BetterBlizzPlates 2.2.6d
## All versions
### Tweak
- Level Options: Hide Level now has Enemy Players, Enemy NPCs, Friendly Players and Friendly NPCs. The old "Hide level onf riendly" setting is moved into that.
- Fix bgs like Arathi Basin, Darkspear Isles, EoTS etc counting as Epic BGs.
## Retail & Forever
### Bugfix
- Fix real CC and Important Buff icons sitting slightly to the right when anchored on top with a limit of 1, while test mode showed it centered properly.
- Fix a lua error from 12.1.7
## Forever
### Tweak
- Update Snupy profile (www.twitch.tv/snupy). Thank you for sharing!
### Bugfix
- Fix level showing next to the name on totem nameplates with a hidden healthbar.

# BetterBlizzPlates 2.2.6c
## Forever
### Bugfix
- Fix timing issue moving guild name before rdy causing a lua error

# BetterBlizzPlates 2.2.6b
## All versions
### New
- New popup systems to avoid using Blizzards
## Forever
### Bugfix
- Fix some lua errors from 2.2.6

# BetterBlizzPlates 2.2.6
## Forever
### New
- BBP's default settings now match Blizzard's new nameplates better.
- BBP now follows Blizzard's "Nameplate Size" setting when making changes in their settings.
- Level Options: "Center Nameplate Healthbar" is now "Level Share Width With Health". The level now sits on the side like Blizzard's by default but this will make it share total width. Ctrl+Click to change it for Classic Nameplates.
- Level Options: New "Keep Background Aspect Ratio" setting, makes the level background stay a certain aspect ratio instead of how Blizzard normally handles it.
- Classic Nameplates: Right-click to keep the default Target Border Glow from Forever.
- Clicking & Stacking: New Test Boxes Opacity slider.
### Tweak
- Name font now scales with nameplates and is bigger by default.
- Level is now hidden when Class Indicator or Party Pointer hides the name.
- Totem Indicator: The Healing Stream color is now "Aura Totems". In battlegrounds all totems with an aura use it.
- Tweak Blizzards default castbar background so its not too short on the right side and with crunchy pixels.
### Bugfix
- Fix GCD and wand triggering "Interrupt CD Color" for castbars causing color flickers as if it went on CD.
- Fix totem aura overlay showing when Totem Indicator hides the healthbar.
## All versions
### New
- Hide Healthbar (friendly) now has a "Hide Options" dropdown to choose whose healthbar hides and where. Replaces the old NPC, right-click and "Don't hide in PvE" settings.
- Hide Healthbar's Hide Options: New "Show healthbars below % HP" setting.
- Class Indicator & Party Pointer: New "Visibility" dropdown to choose who it shows on and where. Replaces Arena Only, BG Only, Party Only, etc.
- Arena Names: Now has its own checkbox under Extra Features instead of its own thing at the top. And its settings moved into the Advanced Settings section.
- Friendly Healthbar Color Options: New "Party Members" and "PvP Tagged" color options.
- Level Options: New "Level Font Follows Name Font" setting that is now on by default.
- Hide Heal Prediction: Right-click to also hide it in PvE but this will also hide absorbs there so keep that in mind.
- Change the nameplate font: New "Font Options" dropdown with Outline, Thick Outline and Shadow. The shadow setting finally fixed too.
- Threat Colors: New "DPS/Heal: Gaining Aggro" color.
- Threat Colors: New "DPS/Heal: Only Gaining Aggro" and "Tank: Only Losing Aggro" settings that will make it so it only colors when gaining (dps) or losing (tank) aggro.
- New "Show Tradeskill Casts" setting in Misc. Shows crafting and gathering casts on castbars. On by default.
- Target Indicator: New "Show on Enemies" and "Show on Friendly" settings in More Options.
- Target Indicator: Now also shows when the healthbar is hidden and on name-only nameplates.
### Tweak
- Castbar test mode is now tidied up a bit and more accurate.
- Class Indicator & Party Pointer: Pet options moved into the Visibility dropdown as "Others Pets" and "Always Show Pet".
- Totem Indicator: Icon now anchors above the healthbar instead of the name when Name Reposition puts the name off-center.
### Bugfix
- Fix castbar target text getting class colors for some NPCs, now players only.
- Color Name: Fix "Follow Healthbar Color" sometimes showing the wrong color.
## Retail & Forever
### New
- Fix Blizzards nameplate borders and healthbar looking warped as shit on small nameplates, now follows them accurately.
- Castbar: New "Add Castbar Border" setting. Gives castbars the same border as the healthbar.
- Pre-Midnight Nameplates: New "Second Target Border" setting. Right-click the checkbox for options like gap and to enable it.
- Move & Size Castbar Text: Spell name and cast timer now have separate size and offsets for friendly nameplates.
- New Nepminjoong profile (www.youtube.com/@nepminjoong). Thank you for sharing!
### Tweak
- Castbar shield position tweaked slightly.
### Bugfix
- Fix Class Indicator "Others Pets" changing the Party Pointer setting instead after a copypaste mistake.
- Classic Castbar: Fix the background and border edges being slightly off (Blizzard).
- Fix long castbar spell names wrapping to a second line. They now get cut short unless Full Text Width is on.
- Hide Castbar Text: Fix "Hide Interrupted Text" not being selectable. It is now in the Hide Options dropdown.
## Retail
### New
- Change Nameplate Border Size: New Target Border Size and Target Border Inset sliders for the default borders.
### Tweak
- Classic Nameplates: Level text now has outline and properly scales with the nameplate.
- Update Hansol profile (www.twitch.tv/hansol). Thank you for sharing!
## Classics
### Bugfix
- Fix red castbar background on non-interruptible casts not working.