# More Burnables / 更多可燃物

![More Burnables poster](poster.png)

Project Zomboid **B42** mod, version **0.1.2**, checked on **42.22.2** (revision `3d39148846`). It extends the campfire / fireplace / wood stove / BBQ fuel whitelist with items that are realistically combustible, and fixes vanilla items that already carry the `IsFireFuel` tag but are rejected by the fuel filter.

Let's you burn wooden offcuts, paper bundles, cloth/fabric rolls, leather and hide goods, footwear, wallets, and selected plastic/rubber household items. It also removes the table/surface requirement from the two vanilla firewood-chopping recipes (`ChopLog` and `ChopLargeBranch`) and makes adding fuel instant. No new items, recipes, textures or sounds.

## What it changes / 改动内容

- **Vanilla tag fix**: 213 items have `base:isfirefuel` but no `FabricType`, so vanilla `shouldBurn` refuses them (baseball caps, bras, corsets, magazine armor, etc.). This mod lets them burn if dry, not equipped/favorited, and containers are empty.
- **Material additions**: wood/cork, paper/cardboard/book sets, natural fibers/cloth, leather/hide, all footwear, wallets, selected plastic/rubber/tarp goods.
- **No-table firewood chopping**: at runtime, `ChopLog` and `ChopLargeBranch` are re-tagged from `AnySurfaceCraft` to `InHandCraft`. Inputs, outputs, tools and the light requirement are unchanged.
- **Whole-item burn for drainables**: whitelisted towels, cloths, rolls, thread, paper, etc. are removed entirely in one add-fuel action; they are not "used" (which previously left a wet towel or transformed item). Vanilla paper-like fuels `TissueBox` and `PaperNapkins2` are also consumed whole; `Tissue`/`ToiletPaper` already have the vanilla single-use tag and were already destroyed. Other vanilla drainable fuels (lighter fluid, starter fluid, wallpaper, steel wool) keep their vanilla behavior.
- **Instant add fuel**: campfire and BBQ add-fuel timed actions are 1 tick. The vanilla progress bar can be restored with the sandbox option.
- **Batch add-all**: adding all of one item type (or all fuel at once) collects all fitting items, removes them together and adds the total fuel in a single action instead of one action per item. Multi-use vanilla fuels (lighter fluid, wallpaper, steel wool) keep their vanilla per-use path.
- Original fuel items and original burn durations are untouched.
- Wet clothing, equipped/favorited items, non-empty containers and filled fluid containers remain invalid.
- Moveable furniture (`Mov_*`), food, medicine, ammo, explosives, electronics, metal/ceramic/glass/stone items are out of scope.

Static analysis of 42.21 item scripts: 5,092 unique items; 1,274 are vanilla fuel-eligible. This mod adds up to **618** more item types (213 tag fixes + 408 material additions, with 3 overlaps), assuming dry/unequipped/empty state.

## Install / 安装

Copy the `MoreBurnables` folder into `C:\Users\<you>\Zomboid\mods\MoreBurnables`, enable it in the in-game mod list, and start a new game or load an existing save. Restart the game after changing mod files; Lua and recipe patches are loaded at game boot. The mod writes no `modData` and does not alter save structure; removing it restores vanilla fuel behavior.

Multiplayer: install the mod on the server and every client. Batch item IDs are constructor parameters so B42 network actions can reconstruct the batch on the server. The authority resolves owned items again, checks their current fuel eligibility and capacity, and recomputes fuel before removing the batch. Batches over 1,024 items and multi-use vanilla fuels fall back to the original per-item actions. No new server commands are added.

Version 0.1.2 escapes literal percent signs in the English and Chinese Fuel duration sandbox labels so Java's formatter displays `%` without a format exception. Version 0.1.1 also makes the master Enabled option restore normal action duration and disable batching, and provides `MoreBurnables.uninstall()` to restore wrapped functions, recipe tags and event registrations for development. Console regression covers the current item catalogue, state restrictions, option fallbacks, both batch action types and invalid/stale requests. Real menu interactions, animations and multiplayer transport have not been tested with a graphical client.

## Sandbox options / 沙盒选项

| Option | Default | Meaning |
|---|---|---|
| Enable More Burnables | on | Master switch; off = vanilla behavior |
| Fix vanilla tagged fuels | on | Allow `IsFireFuel`-tagged items without FabricType |
| Allow leather and hide | on | Leather/hide clothing, hides, strips, bags, wallets |
| Allow footwear | on | Shoes/boots/sneakers/sandals (dry, not equipped) |
| Allow plastic, rubber and tarps | on | Selected plastic/rubber/tarp goods (no toxic smoke in-game) |
| Fuel duration (%) | 100 | Multiplier for this mod's added items; vanilla items unaffected |
| Chop firewood without a table | on | Removes the surface/table requirement from `ChopLog` and `ChopLargeBranch`; light requirement remains |
| Instant add fuel | on | Sets campfire/BBQ add-fuel timed actions to 1 tick; off restores the vanilla progress bar |
| Batch add-all in one action | on | "Add all" of a type or all fuel uses one action; off restores one action per item |

## Known limitations / 已知限制

- `Base.SmokingPipe` is the same item produced by both the pottery kiln and the wood-carving recipe `CarvePipe`; its script has no material tag and its model/icon are ceramic. It is included as a carved-wood item for player-facing consistency. Remove `Base.SmokingPipe` from `WOOD` if you want strict ceramic behavior.
- Items with no script weight (many clothing/footwear entries) use a fallback weight for duration (0.5 kg for clothing/footwear/leather, 0.3 kg for fiber, etc.). Durations are approximate.
- Whitelisted drainable items are burned as a whole item: the menu offers one action, the duration is the whole-item value, and the item is removed. This fixes dry towels turning into wet towels. `TissueBox` (20 uses) and `PaperNapkins2` are also consumed whole; `Tissue`/`ToiletPaper` are already single-use. Other vanilla drainable fuels are unaffected.
- Burning plastic/rubber has no toxic-smoke or smell simulation in PZ.
- Moveable furniture is not included in v1.
- This mod wraps `ISCampingMenu.shouldBurn`, `isValidFuel`, `getFuelDurationForItemInHours`, `getFuelItemUses`, and the batch add-all menu functions while preserving the previous functions. Another mod that replaces the same functions later will win; load order matters.
- Batch add-all only batches items with one use. Vanilla multi-use fuels (lighter fluid, starter fluid, wallpaper, steel wool) fall back to the vanilla per-use actions.
- The no-table chopping patch modifies `CraftRecipe` tags at runtime through `setTags`; it keeps the vanilla light requirement. Another mod that adds/removes the same recipe tags after this mod may override the result. Restart the game after changing the mod files.

## Files / 文件

- `42.21/media/lua/shared/MoreBurnables/MoreBurnables.lua` — item lists, material rules, menu wrappers.
- `42.21/media/lua/shared/MoreBurnables/MoreBurnables_NoSurfaceChop.lua` — removes the table/surface tag from the two firewood recipes.
- `42.21/media/lua/shared/MoreBurnables/MoreBurnables_FuelActions.lua` — whole-item consumption, 1-tick actions, and one-action batch add-all.
- `42.21/media/sandbox-options.txt` — sandbox options.
- `42.21/media/lua/shared/Translate/{EN,CN}/Sandbox.json` — option text.
- `icon.png` / `poster.png` — mod list icon and poster (also copied into `42.21/`).
- Client menus, item consumption, animations and multiplayer synchronization still require in-game verification.
