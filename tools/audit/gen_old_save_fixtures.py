#!/usr/bin/env python3
"""One-shot generator for audit_old_saves JSON fixtures. Run from repo root."""
from __future__ import annotations

import copy
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "tests/fixtures/audit_old_saves"
OUT.mkdir(parents=True, exist_ok=True)

STAT_RIDS = ["might", "arcana", "resilience", "ward", "vitality", "swiftness", "fate"]


def load_json(rel: str) -> dict:
    with open(ROOT / rel, encoding="utf-8") as f:
        return json.load(f)


def save_fixture(name: str, root: dict, synthetic: bool) -> None:
    meta = root.setdefault("_audit_meta", {})
    meta["synthetic"] = synthetic
    path = OUT / name
    with open(path, "w", encoding="utf-8") as f:
        json.dump(root, f, indent="\t")
        f.write("\n")


def strip_state(state: dict, keys: list[str]) -> None:
    for k in keys:
        state.pop(k, None)


def root_from_state(version: int | None, state: dict, *, omit_version: bool = False) -> dict:
    root = {
        "kind": "manual",
        "slot": 6,
        "timestamp": 1760000000.0,
        "save_id": 600000 + (version or 0),
        "state": state,
    }
    if not omit_version and version is not None:
        root["save_version"] = version
    return root


# --- Real fixtures (copied or lightly relabeled) ---
save_v11 = load_json("tests/fixtures/save_v11_main.json")
save_fixture(
    "save_v11_main.json",
    copy.deepcopy(save_v11),
    synthetic=False,
)

batch_v10 = load_json("tests/fixtures/batch_migration_6efbcab.json")
save_fixture(
    "save_v10_batch.json",
    copy.deepcopy(batch_v10),
    synthetic=False,
)

echo2 = load_json("tools/debug/snapshots/echo2_ready.json")
echo2_root = {
    "kind": "manual",
    "slot": 6,
    "timestamp": echo2["timestamp"],
    "save_id": 613001,
    "save_version": 13,
    "state": copy.deepcopy(echo2["state"]),
}
save_fixture("save_v13_echo2.json", echo2_root, synthetic=False)

veteran = load_json("tools/debug/snapshots/veteran_reacher.json")
v15_root = {
    "kind": "manual",
    "slot": 6,
    "timestamp": veteran["timestamp"],
    "save_id": 615001,
    "save_version": 15,
    "state": copy.deepcopy(veteran["state"]),
}
save_fixture("save_v15_veteran.json", v15_root, synthetic=False)

# v16: v15 veteran + companion legacy fields (values reused from veteran / v11 patterns)
v16_state = copy.deepcopy(veteran["state"])
v16_state["companion_chores"] = {"elaia": "harvest_wood", "mossback": "tend_tree"}
v16_state["echo_03_resolved"] = False
v16_state["puff_in_party"] = False
save_fixture(
    "save_v16_veteran.json",
    root_from_state(16, v16_state),
    synthetic=True,
)

# v12: v13 echo2 without rooms_attempted
v12_state = copy.deepcopy(echo2["state"])
reach = v12_state.get("reach", {})
if isinstance(reach, dict):
    reach = copy.deepcopy(reach)
    reach.pop("rooms_attempted", None)
    v12_state["reach"] = reach
save_fixture("save_v12_echo2.json", root_from_state(12, v12_state), synthetic=True)

# v14: v15 without v15-only shop / milestone flags
v14_state = copy.deepcopy(veteran["state"])
for k in [
    "shop_hide_locked",
    "shop_hide_maxed",
    "shop_spoiler_shown_count",
    "first_wisp_gained",
    "first_tool_crafted",
    "first_pack_lost",
    "first_minigame_played",
]:
    v14_state.pop(k, None)
save_fixture("save_v14_veteran.json", root_from_state(14, v14_state), synthetic=True)

# v9..v8 from v10 batch state
v10_state = copy.deepcopy(batch_v10["state"])

v9_state = copy.deepcopy(v10_state)
strip_state(
    v9_state,
    [
        "active_since_load_sec",
        "offline_closed_sec",
        "harvest_accum",
        "item_categories",
        "idle_timestamp",
        "keeper_task",
        "forge_workers",
        "forge_jobs",
        "ancient_remaining_sec",
    ],
)
save_fixture("save_v9_batch.json", root_from_state(9, v9_state), synthetic=True)

v8_state = copy.deepcopy(v9_state)
strip_state(
    v8_state,
    [
        "portal_unlocked",
        "portal_fee_paid",
        "echo_01_resolved",
        "echo_01_redeemed",
        "forge_key",
        "echo_01_narrator_heard",
    ],
)
save_fixture("save_v8_batch.json", root_from_state(8, v8_state), synthetic=True)

# v7: pre-gear schema — keep flat keeper_stats from v10 but drop v7+ gear tables
v7_state = copy.deepcopy(v8_state)
strip_state(
    v7_state,
    [
        "keeper_stats",
        "equipment_unlocked",
        "equipment_equipped",
        "gear_inventory",
        "backpack",
        "owns_stone_axe",
        "owns_stone_pickaxe",
        "owns_wooden_basket",
        "owns_stone_watering_can",
    ],
)
v7_state["equipment"] = {"weapon": None, "relic": None}
save_fixture("save_v7_legacy_equipment.json", root_from_state(7, v7_state), synthetic=True)

# v6: before backpack/tool ownership fields
v6_state = {
    "wood": v10_state["wood"],
    "stone": v10_state["stone"],
    "food": v10_state["food"],
    "manashards": v10_state["manashards"],
    "essence": v10_state["essence"],
    "stage_id": v10_state["stage_id"],
    "ascensions": v10_state["ascensions"],
    "welcome_shown": v10_state["welcome_shown"],
    "wisp_count": 0,
    "wisp_assignments": {},
}
save_fixture("save_v6_minimal.json", root_from_state(6, v6_state), synthetic=True)

v5_state = copy.deepcopy(v6_state)
v5_state.pop("wisp_count", None)
v5_state.pop("wisp_assignments", None)
save_fixture("save_v5_minimal.json", root_from_state(5, v5_state), synthetic=True)

v4_state = copy.deepcopy(v5_state)
v4_state["growth"] = 0
v4_state["lifetime_offered"] = 0
save_fixture("save_v4_minimal.json", root_from_state(4, v4_state), synthetic=True)

v3_state = copy.deepcopy(v4_state)
strip_state(
    v3_state,
    [
        "lifetime_shards_from_water",
        "lifetime_essence_from_water",
        "lifetime_harvested",
    ],
)
save_fixture("save_v3_minimal.json", root_from_state(3, v3_state), synthetic=True)

v2_state = {
    "wood": 12,
    "stone": 8,
    "food": 4,
    "essence": 2,
    "stage_id": "sapling",
    "lifetime_food_watered": 3,
}
save_fixture("save_v2_minimal.json", root_from_state(2, v2_state), synthetic=True)

v1_state = copy.deepcopy(v2_state)
v1_state["lifetime_waters"] = 1
v1_state.pop("lifetime_food_watered", None)
save_fixture("save_v1_minimal.json", root_from_state(1, v1_state), synthetic=True)

v0_state = copy.deepcopy(v1_state)
save_fixture("save_v0_minimal.json", root_from_state(0, v0_state, omit_version=True), synthetic=True)

manifest = {
    "0": {"file": "save_v0_minimal.json", "source": "synthetic"},
    "1": {"file": "save_v1_minimal.json", "source": "synthetic"},
    "2": {"file": "save_v2_minimal.json", "source": "synthetic"},
    "3": {"file": "save_v3_minimal.json", "source": "synthetic"},
    "4": {"file": "save_v4_minimal.json", "source": "synthetic"},
    "5": {"file": "save_v5_minimal.json", "source": "synthetic"},
    "6": {"file": "save_v6_minimal.json", "source": "synthetic"},
    "7": {"file": "save_v7_legacy_equipment.json", "source": "synthetic"},
    "8": {"file": "save_v8_batch.json", "source": "synthetic"},
    "9": {"file": "save_v9_batch.json", "source": "synthetic"},
    "10": {"file": "save_v10_batch.json", "source": "real"},
    "11": {"file": "save_v11_main.json", "source": "real"},
    "12": {"file": "save_v12_echo2.json", "source": "synthetic"},
    "13": {"file": "save_v13_echo2.json", "source": "real"},
    "14": {"file": "save_v14_veteran.json", "source": "synthetic"},
    "15": {"file": "save_v15_veteran.json", "source": "real"},
    "16": {"file": "save_v16_veteran.json", "source": "synthetic"},
}
with open(OUT / "manifest.json", "w", encoding="utf-8") as f:
    json.dump(manifest, f, indent="\t")
    f.write("\n")

print("Wrote", len(list(OUT.glob("save_*.json"))), "fixtures to", OUT)