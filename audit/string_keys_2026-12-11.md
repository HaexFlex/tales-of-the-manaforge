# String keys audit — 2026-12-11

Branch: `audit/string-keys-2026-12-11` (base `sprint/cleanup-r1` @ `e9fae38e40b13ce931f885917f451bdfc4442332`).

## String tables

| File | Role | Key count |
|------|------|-----------|
| `data/strings_v01.json` | Primary `ContentStrings` table (`touch` nested object merged at runtime) | 1010 top-level + 22 touch |
| `data/offline_summary_v2_FINAL.json` | offline away-panel overlay | 34 keys merged into `ContentStrings` |
| `data/sprint_r3_lore_DRAFT_v1.json` | sprint R3 lore overlay | 21 keys merged into `ContentStrings` |
| `data/forge_copy.json` | Forge/bench copy via `ForgeJobs.copy_text()` | 19 |

Runtime merge order matches `scripts/autoload/content_strings.gd`: `strings_v01.json` → `offline_summary_v2_FINAL.json` → `sprint_r3_lore_DRAFT_v1.json` (skips `_`-prefixed keys).

## Method

- Collected references from `scripts/`, `scenes/`, `tools/`: `ContentStrings.get_text`, `touch_label`, `call("get_text", …)`, `_text` / `_log_text` (word-boundary on `_text` to avoid `_actor_status_text` false positives), `ForgeJobs.copy_text`, and `*_{key}` fields in `data/*.json` (excluding `forge_copy.json`).
- Added known dynamic families: `bench_saying_01`–`10`, `echo_01_*` / `echo_02_*` suffixes from `_echo_line()`, `examine_{station}` for forge stations.
- Orphans: keys present in the merged `ContentStrings` table whose id does not appear as a quoted literal in `scripts/`, `scenes/`, `tools/`, or non-strings `data/*.json` (variable `get_text(key)` lookups are not resolved).

## Delta vs PR #73 (`audit/string_keys_2026-12-07.md`)

| Metric | 2026-12-07 | 2026-12-11 |
|--------|------------|------------|
| Missing from `ContentStrings` (actionable) | 6 | 6 |
| Orphan keys (quoted-literal scan) | 178 | 200 |
| New orphan keys vs prior list | — | 22 (`bench_saying_*`, `fruit_farewell_02`–`08`, `offline_verdict_*`, `wisp_favourite_toast_1` — dynamic lookup only) |
| Removed from orphan list | — | 0 |

Same six actionable gaps as 2026-12-07; no new missing keys on this base SHA.

## 1. Referenced but missing from `ContentStrings`

**6 keys** are referenced for `ContentStrings` but absent from the merged table (and not satisfied by `forge_copy.json`). UI falls back to the raw key or hardcoded `_text(..., fallback)` copy.

| Key | Referenced from | Notes |
|-----|-----------------|-------|
| `adv_braced` | scripts/battle/battle_view.gd | Status chip; hardcoded fallback "Braced" in `battle_view.gd` |
| `adv_menu_ability` | scripts/battle/battle_view.gd | Action button; fallback "Ability" |
| `adv_poisoned` | scripts/battle/battle_view.gd | Status chip; fallback "Poisoned" |
| `adv_rootbound` | scripts/battle/battle_view.gd | Status chip; fallback "Rootbound" |
| `adv_shielded` | scripts/battle/battle_view.gd | Status chip; fallback "Shield" |
| `item_moss_tonic` | data/handcraft_recipes.json | `handcraft_recipes.json` item id `moss_tonic`; related `moss_tonic_toast` exists |

### Intentionally removed (negative tests only)

| Key | Referenced from | Notes |
|-----|-----------------|-------|
| `tree_water_no_food` | `scripts/verify_headless.gd` | Expect key-echo fallback; must stay removed |
| `tree_offer_wood` | `scripts/verify_headless.gd` | Expect key-echo fallback; must stay removed |

## 2. Missing from `forge_copy.json`

None — all `copy_text("…")` literals and dynamic `examine_{station}` keys are present.

## 3. Orphan keys in merged `ContentStrings` (200)

Present in `strings_v01.json` (+ overlays) but **no quoted literal** in game code or other data JSON. Many are legacy placeholders, superseded keys, or only reachable via dynamic `get_text(variable)` (not traced here).

| Prefix | Count |
|--------|-------|
| `upgrade_*` | 30 |
| `tree_*` | 22 |
| `fruit_*` | 21 |
| `wisp_*` | 20 |
| `bench_*` | 10 |
| `item_*` | 7 |
| `portal_*` | 6 |
| `ancient_*` | 5 |
| `battle_*` | 5 |
| `handcraft_*` | 5 |
| `node_*` | 5 |
| `backpack_*` | 4 |
| `btn_*` | 4 |
| `options_*` | 4 |
| `stage_*` | 4 |
| `tooltip_*` | 4 |
| `bramble_*` | 3 |
| `echo_*` | 3 |
| `foe_*` | 3 |
| `forge_*` | 3 |
| `keeper_*` | 3 |
| `pause_*` | 3 |
| `adv_*` | 2 |
| `ascend_*` | 2 |
| `board_*` | 2 |
| `game_*` | 2 |
| `gear_*` | 2 |
| `offline_*` | 2 |
| `stat_*` | 2 |
| `beast_*` | 1 |
| `char_*` | 1 |
| `equip_*` | 1 |
| `fertilizer_*` | 1 |
| `harvest_*` | 1 |
| `hud_*` | 1 |
| `load_*` | 1 |
| `new_*` | 1 |
| `runestone_*` | 1 |
| `sapstaff_*` | 1 |
| `save_*` | 1 |
| `stone_*` | 1 |

<details><summary>Full orphan list</summary>

- `adv_boss_mark`
- `adv_end_flee_body`
- `ancient_confirm_forge_warning`
- `ancient_countdown_hud`
- `ancient_grow_confirm_no`
- `ancient_grow_confirm_title`
- `ancient_grow_confirm_yes`
- `ascend_keep_tools_toast`
- `ascend_prompt`
- `backpack_craft_cant`
- `backpack_craft_ok`
- `backpack_craft_unique`
- `backpack_handcraft_title`
- `battle_enemy_turn`
- `battle_mode_mag`
- `battle_mode_phys`
- `battle_reward_toast`
- `battle_vs`
- `beast_wilt_wisp_desc`
- `bench_saying_01`
- `bench_saying_02`
- `bench_saying_03`
- `bench_saying_04`
- `bench_saying_05`
- `bench_saying_06`
- `bench_saying_07`
- `bench_saying_08`
- `bench_saying_09`
- `bench_saying_10`
- `board_depart_bad_loadout`
- `board_need_party`
- `bramble_join_1`
- `bramble_join_2`
- `bramble_join_toast`
- `btn_cancel_channel`
- `btn_load`
- `btn_menu`
- `btn_save`
- `char_sheet_equip_header`
- `echo_02_defeat`
- `echo_02_flee`
- `echo_02_spare`
- `equip_unequip`
- `fertilizer_craft_cost`
- `foe_wilt_wisp_calmed`
- `foe_wilt_wisp_desc`
- `foe_wilt_wisp_name`
- `forge_enter_hidden`
- `forge_enter_hint`
- `forge_enter_hint_elder`
- `fruit_choose_confirm`
- `fruit_choose_confirm_no`
- `fruit_choose_confirm_yes`
- `fruit_choose_hint`
- `fruit_choose_ok`
- `fruit_choose_required`
- `fruit_confirm`
- `fruit_confirm_cancel`
- `fruit_confirm_no`
- `fruit_confirm_step1_title`
- `fruit_confirm_yes`
- `fruit_essence_hud`
- `fruit_farewell_02`
- `fruit_farewell_03`
- `fruit_farewell_04`
- `fruit_farewell_05`
- `fruit_farewell_06`
- `fruit_farewell_07`
- `fruit_farewell_08`
- `fruit_panel_step`
- `fruit_panel_subtitle`
- `game_subtitle`
- `game_title`
- `gear_open`
- `gear_tab_weapons`
- `handcraft_confirm`
- `handcraft_confirm_no`
- `handcraft_confirm_yes`
- `handcraft_row_costs_only`
- `handcraft_row_weapon_rod_short`
- `harvest_busy_other`
- `hud_need`
- `item_stone_axe`
- `item_stone_fragments`
- `item_stone_pickaxe`
- `item_stone_watering_can`
- `item_wooden_basket`
- `item_wooden_planks`
- `item_wooden_tool_rod`
- `keeper_busy`
- `keeper_deselect`
- `keeper_required_wisp`
- `load_toast`
- `new_game_confirm`
- `node_food_busy`
- `node_food_cancel`
- `node_stone_busy`
- `node_stone_cancel`
- `node_wood_cancel`
- `offline_verdict_good`
- `offline_verdict_short`
- `options_audio`
- `options_rebind_character`
- `options_rebind_inventory`
- `options_rebind_pause`
- `pause_options_soon`
- `pause_options_stub`
- `pause_slot_filled`
- `portal_denied`
- `portal_enter_ok`
- `portal_fee_default`
- `portal_hint`
- `portal_prompt`
- `portal_reentry_free`
- `runestone_hint`
- `sapstaff_craft_cost`
- `save_toast`
- `stage_up_ancient`
- `stage_up_elder`
- `stage_up_mature`
- `stage_up_young`
- `stat_rank`
- `stat_value`
- `stone_sword_craft_cost_default`
- `tooltip_food`
- `tooltip_manashards`
- `tooltip_stone`
- `tooltip_wood`
- `tree_advance`
- `tree_advance_cant_afford`
- `tree_advance_confirm`
- `tree_advance_confirm_no`
- `tree_advance_confirm_yes`
- `tree_advance_ok`
- `tree_examine_generic`
- `tree_fruit_open`
- `tree_grow_confirm_no`
- `tree_grow_confirm_yes`
- `tree_grow_cost_elder`
- `tree_grow_cost_mature`
- `tree_next_stage_needs_line`
- `tree_pay_cant_afford`
- `tree_pay_confirm`
- `tree_pay_confirm_no`
- `tree_pay_confirm_yes`
- `tree_stage_blocked_mats`
- `tree_stage_hud`
- `tree_tend`
- `tree_water_cooldown`
- `tree_water_ok`
- `upgrade_bless`
- `upgrade_bonus_wisp_desc`
- `upgrade_buy`
- `upgrade_deep_roots_desc_PENDING_HAEX`
- `upgrade_deep_roots_name`
- `upgrade_dojo_echo_desc`
- `upgrade_dojo_echo_name`
- `upgrade_expedition_satchel_desc`
- `upgrade_expedition_satchel_name`
- `upgrade_forager_name`
- `upgrade_forge_warmth_desc`
- `upgrade_forge_warmth_name`
- `upgrade_green_thumb_name`
- `upgrade_keep_forge_jobs_desc`
- `upgrade_keep_forge_jobs_name`
- `upgrade_keep_manashards_desc`
- `upgrade_keeper_stride_name`
- `upgrade_minigame_knack_desc`
- `upgrade_minigame_knack_name`
- `upgrade_party_banner_desc`
- `upgrade_party_banner_name`
- `upgrade_quiet_hours_desc`
- `upgrade_quiet_hours_name`
- `upgrade_select`
- `upgrade_selected`
- `upgrade_shard_sight_name`
- `upgrade_sturdy_pack_desc`
- `upgrade_sturdy_pack_name`
- `upgrade_tooltip_hint`
- `upgrade_wisp_haste_desc`
- `wisp_dawn_01`
- `wisp_dawn_02`
- `wisp_dawn_03`
- `wisp_dawn_04`
- `wisp_dawn_05`
- `wisp_dawn_06`
- `wisp_dusk_01`
- `wisp_dusk_02`
- `wisp_dusk_03`
- `wisp_dusk_04`
- `wisp_dusk_05`
- `wisp_dusk_06`
- `wisp_favourite_toast_1`
- `wisp_favourite_toast_2`
- `wisp_favourite_toast_3`
- `wisp_full`
- `wisp_gathering_hud`
- `wisp_none`
- `wisp_select`
- `wisp_unassign`

</details>

## Fixes applied this audit

None. No safe typo-only repairs identified; missing adventure status keys and `item_moss_tonic` require authored copy.

## Follow-ups (not done here)

- Add `item_moss_tonic` and adventure status/menu keys (`adv_braced`, `adv_poisoned`, `adv_shielded`, `adv_rootbound`, `adv_menu_ability`) to `strings_v01.json` with FINAL copy.
- Review orphan list for keys safe to delete vs. keys still needed for dynamic lookup.