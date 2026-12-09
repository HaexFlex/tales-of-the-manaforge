# Nightly audit: `d_assets_upload` (2026-12-09)

**Repo:** `HaexFlex/tales-of-the-manaforge`  
**Base branch:** `sprint/cleanup-r1`  
**Base tip:** `e9fae38e40b13ce931f885917f451bdfc4442332` (unchanged after `git fetch origin sprint/cleanup-r1`)  
**Audit branch:** `audit/assets-upload-2026-12-09`  
**Godot:** `4.7.2.stable.official.ed1daf0bf` (`/home/ubuntu/bin/godot/Godot_v4.7.2-stable_linux.x86_64`)

## Method

1. Confirmed `origin/sprint/cleanup-r1` at expected tip; branched `audit/assets-upload-2026-12-09` from it.
2. Listed tracked inbox contents: `git ls-tree -r origin/sprint/cleanup-r1 -- "Assets upload"`.
3. Searched repo root for case/spacing variants (`assets upload/`, `Assets_upload/`, `assets_upload/`): none tracked.
4. Walked inbox history on the base branch: `git log --format=%H%n%s --name-status -M -- "Assets upload"`.
5. For each art file removed from the inbox, compared pre-removal blob SHA to `git ls-tree -r HEAD` (duplicate under `assets/`?).
6. Read `scripts/verify_headless.gd` (lines 1813–1828) and ran a one-off headless script mirroring the DirAccess loop on Godot 4.7.2.
7. Checked all three presets in `export_presets.cfg` for `Assets upload/*` in `exclude_filter`.
8. Compared `Assets upload/README.md` and `docs/ASSETS_UPLOAD.md` to the allowed-contents rule.
9. Ran import + SANITY per nightly checklist; did **not** run full VERIFY (time window).

## Inbox listing (base tip)

```text
$ git ls-tree -r origin/sprint/cleanup-r1 -- "Assets upload"
100644 blob 469540c4703de7aaf2cb53aeb3bca58726d67c48    Assets upload/.gdignore
100644 blob 3cb1f1c36cd0cb62d3d416c41336bb68a0b64b76    Assets upload/README.md
```

**Result:** No leftovers. Only `README.md` and `.gdignore` (allowed).

## History: moves vs deletes

All art that left the inbox was relocated with `git mv` (`R100`) in the clearing commits, not destroyed:

| Commit | Summary |
|--------|---------|
| `fa4d66b5` | Initial Haex forest + keeper drops added to inbox |
| `f197ffee` | Forest sheets → `assets/library/` + `assets/library/raw_refs/`; keeper frames → `assets/library/keeper_inbox/` |
| `7058a711` | Large art-drop batch → `assets/library/art_drop_c9fda76/` (later under `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/`) |
| `9d4a58eb` | Added `Assets upload/.gdignore` |
| `656f5b5f` | Minor `.gdignore` content update |

Non-art removals in `f197ffee`: `Assets upload/keeper/README.md` (process text), `keeper/.gitkeep` (empty placeholder). Not counted as deleted art.

### History table (art files)

Columns: inbox path, commit that removed it from inbox, primary current path, identical blob under `assets/` at HEAD?

| Inbox file | Remove commit | Current location | Identical copy |
|------------|---------------|------------------|----------------|
| `Big Bushes.jpg` | `f197ffee` | `assets/library/raw_refs/Big Bushes.jpg` | yes |
| `Big Bushes.png` | `f197ffee` | `assets/library/legacy/library_tidy_2026-10-02/Big Bushes.png` | yes |
| `Big Trees.jpg` | `f197ffee` | `assets/library/raw_refs/Big Trees.jpg` | yes |
| `Big Trees.png` | `f197ffee` | `assets/library/legacy/library_tidy_2026-10-02/Big Trees.png` | yes |
| `Small Bushes.jpg` | `f197ffee` | `assets/library/raw_refs/Small Bushes.jpg` | yes |
| `Small Trees.jpg` | `f197ffee` | `assets/library/raw_refs/Small Trees.jpg` | yes |
| `Small Trees.png` | `f197ffee` | `assets/library/legacy/library_tidy_2026-10-02/Small Trees.png` | yes |
| `small bushes.png` | `f197ffee` | `assets/library/legacy/library_tidy_2026-10-02/small bushes.png` | yes |
| `keeper/idle_south.png` | `f197ffee` | `assets/library/legacy/library_tidy_2026-10-02/keeper_inbox/idle_south.png` (+ gameplay copies under `assets/art/keeper/`) | yes |
| `keeper/walk_south_01.png` … `walk_south_09.png` | `f197ffee` | `assets/library/legacy/library_tidy_2026-10-02/keeper_inbox/` (+ `assets/art/keeper/native/`) | yes |
| `Elaia front.png` | `7058a711` | `assets/art/echo/elaia_front.png` (+ legacy copy in `art_drop_c9fda76/`) | yes |
| `Fertilizer.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Fertilizer.png` | yes |
| `Grass and fern.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Grass and fern.png` | yes |
| `Manashards and Essence.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Manashards and Essence.png` | yes |
| `Pause and backpackUI.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Pause and backpackUI.png` | yes |
| `Resources (2).png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Resources (2).png` | yes |
| `Resources.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Resources.png` | yes |
| `Runestones.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Runestones.png` (+ unrelated sheet under `assets/library/legacy/nodes_refresh_2026-09-29/…`) | yes |
| `Stage 0` … `Stage 4 Manatree *.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/` (same filenames) | yes |
| `Stone_resource node.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Stone_resource node.png` | yes |
| `Titlescreen.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Titlescreen.png` | yes |
| `Tool and fishing rod.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Tool and fishing rod.png` | yes |
| `Toolheads.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Toolheads.png` | yes |
| `Tree Resource_Node.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/Tree Resource_Node.png` | yes |
| `backpacks and pausebuttons.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/backpacks and pausebuttons.png` | yes |
| `misc Items.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/misc Items.png` | yes |
| `small bushes.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/small bushes v2 (256).png` | yes |
| `small trees 1.png` | `7058a711` | `assets/library/legacy/library_tidy_2026-10-02/art_drop_c9fda76/small trees 1.png` | yes |

**Deleted art:** **0** — every inbox art blob still exists somewhere in the tree at HEAD (40/40 paths checked).

## VERIFY assertion (`Assets upload empty after ship`)

Source (`scripts/verify_headless.gd` ~1816–1827): opens the inbox via `ProjectSettings.globalize_path("res://Assets upload")`, iterates `DirAccess.get_next()`, counts entries other than `.`, `..`, and `README.md` as “loose”, asserts `loose == 0`.

| Question | Finding |
|----------|---------|
| Is `.gdignore` counted as loose? | **Source:** not whitelisted — if enumerated, it would increment `loose`. **Godot 4.7.2 headless on this tree:** `DirAccess` listed only `README.md` (no dotfiles); `INBOX_LOOSE_COUNT: 0`. Hidden/dot entries are not returned by `get_next()` on Linux here. |
| Top-level only? | **Yes.** No recursion into subfolders; nested drops would not be detected. Current inbox has no subdirectories. |

**VERIFY: not run** (nightly window is before 22:30 Zurich).

## Export presets

| Preset | `Assets upload/*` excluded? |
|--------|----------------------------|
| Windows Testing / Experimental (`preset.0`) | yes |
| Windows Release / Stable (`preset.1`) | yes |
| Android Test (Experimental) (`preset.2`) | yes |

## Docs consistency

| Document | Allowed-contents rule in audit |
|----------|-------------------------------|
| Audit spec | `README.md` + `.gdignore` only |
| `Assets upload/README.md` | “README-only” after ship; does not mention `.gdignore` |
| `docs/ASSETS_UPLOAD.md` | Checklist: “No files … except `README.md`”; does not mention `.gdignore` |

**Contradiction (documentation only):** `.gdignore` is tracked and required for export/import hygiene but is omitted from both README and `docs/ASSETS_UPLOAD.md`. No doc edits in this audit (report only).

## Fixes applied

**None.** Inbox already clean; no bugs requiring `git mv` or script changes.

## Checks run

| Step | Command | Exit | Marker / notes |
|------|---------|------|----------------|
| Godot version | `godot --version` | 0 | `4.7.2.stable.official.ed1daf0bf` |
| Import | `godot --headless --path . --import` | 0 | — |
| Import settle | `godot --headless --path . --quit` | 0 | — |
| SANITY | `godot --headless --path . --script res://tools/scene_sanity.gd` | 0 | **SANITY_OK** |
| VERIFY | (skipped) | — | VERIFY: not run (nightly window is before 22:30 Zurich) |
| Inbox DirAccess probe | one-off headless script (not committed) | 0 | `INBOX_ENTRIES:README.md`, `INBOX_LOOSE_COUNT:0` |

Import-generated `.import` churn was reverted (`git checkout -- .`; removed untracked `*.import` from `git clean`); not committed.