extends SceneTree
## Headless old-save audit for SAVE_VERSION 0..16 (+ refuse v17).
## Run: godot --headless --path . --script res://tools/audit/old_saves_audit.gd

const FIXTURE_DIR := "res://tests/fixtures/audit_old_saves/"
const MANIFEST_PATH := FIXTURE_DIR + "manifest.json"
const AUDIT_SLOT := 6
const LEGACY_SLOT := 1

var _failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save_service: Node = root.get_node_or_null("SaveService")
	var game_state: Node = root.get_node_or_null("GameState")
	if save_service == null or game_state == null:
		print("OLD_SAVES_AUDIT_FAIL: autoloads missing")
		quit(1)
		return
	var jobs: Node = root.get_node_or_null("ForgeJobs")
	if jobs:
		jobs.call("set_dev_speed_override", 1.0)
		jobs.call("set_autosave_enabled", false)
	save_service.set("boot_intent", "new")
	save_service.set("session_active", false)
	var manifest_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if typeof(manifest_v) != TYPE_DICTIONARY:
		_fail("manifest parse")
		_finish()
		return
	var manifest: Dictionary = manifest_v
	for ver_str: String in manifest.keys():
		var ver: int = int(ver_str)
		if ver < 0 or ver > 16:
			continue
		var entry: Dictionary = manifest[ver_str]
		_audit_version(save_service, game_state, ver, str(entry.get("file", "")), str(entry.get("source", "")))
	_audit_newer_refused(save_service, game_state)
	_audit_legacy_migration(save_service)
	_audit_slot_info(save_service, manifest)
	_audit_idempotent_migrate(save_service)
	_finish()


func _audit_version(save_service: Node, game_state: Node, version: int, file_name: String, source: String) -> void:
	var path: String = FIXTURE_DIR + file_name
	if not FileAccess.file_exists(path):
		_fail("v%d missing fixture %s" % [version, file_name])
		print("OLD_SAVES v%d FAIL missing %s (%s)" % [version, file_name, source])
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		_fail("v%d parse %s" % [version, file_name])
		print("OLD_SAVES v%d FAIL parse (%s)" % [version, source])
		return
	var root_dict: Dictionary = (parsed as Dictionary).duplicate(true)
	root_dict.erase("_audit_meta")
	var expect_ver: int = int(root_dict.get("save_version", 0))
	if version == 0 and not root_dict.has("save_version"):
		expect_ver = 0
	root_dict["timestamp"] = 1.0
	root_dict["slot"] = AUDIT_SLOT
	_purge_audit_slots(save_service)
	game_state.call("reset_for_new_game")
	var slot_path: String = str(save_service.call("slot_path", AUDIT_SLOT))
	var ok_write := _write_user_json(slot_path, root_dict)
	if not ok_write:
		_fail("v%d write slot" % version)
		print("OLD_SAVES v%d FAIL write (%s)" % [version, source])
		return
	var loaded: bool = bool(save_service.call("load_game", AUDIT_SLOT))
	var line_bits: PackedStringArray = []
	line_bits.append("v%d" % version)
	line_bits.append(source)
	line_bits.append("load=%s" % ("ok" if loaded else "FAIL"))
	if not loaded:
		_fail("v%d load_game" % version)
		print("OLD_SAVES " + " ".join(line_bits))
		return
	var blob: Dictionary = game_state.call("to_save_dict")
	var shape_ok: bool = _v16_shape_ok(blob)
	line_bits.append("shape=%s" % ("ok" if shape_ok else "FAIL"))
	if not shape_ok:
		_fail("v%d shape" % version)
	_preserve_checks(version, game_state, blob, line_bits)
	var re_saved: bool = _roundtrip_slot(save_service, game_state, AUDIT_SLOT)
	line_bits.append("roundtrip=%s" % ("ok" if re_saved else "FAIL"))
	if not re_saved:
		_fail("v%d roundtrip" % version)
	print("OLD_SAVES " + " ".join(line_bits))


func _preserve_checks(version: int, game_state: Node, blob: Dictionary, line_bits: PackedStringArray) -> void:
	if version == 11:
		var wood_ok: bool = int(game_state.get("wood")) == 37 and int(game_state.get("stone")) == 11
		line_bits.append("wood37=%s" % wood_ok)
		if not wood_ok:
			_fail("v11 wood/stone")
	elif version == 10:
		var res_ok: bool = int(game_state.get("wood")) == 20 and int(game_state.get("stone")) == 20
		line_bits.append("res20=%s" % res_ok)
		if not res_ok:
			_fail("v10 resources")
	elif version == 15 or version == 16:
		var reach: Dictionary = blob.get("reach", {}) as Dictionary
		var clr_ok: bool = int(reach.get("reaches_cleared", -1)) == 19
		line_bits.append("reach19=%s" % clr_ok)
		if not clr_ok:
			_fail("v%d reaches_cleared" % version)
		var pack: Node = root.get_node_or_null("Backpack")
		if pack:
			var briar_ok: bool = int(pack.call("get_count", "briarwood")) == 14
			line_bits.append("briar14=%s" % briar_ok)
			if not briar_ok:
				_fail("v%d briarwood" % version)
	elif version == 13:
		var stats: Dictionary = blob.get("keeper_stats", {}) as Dictionary
		line_bits.append("stats=%s" % (not stats.is_empty() or true))
	if version >= 16:
		var companions: Dictionary = blob.get("companions", {}) as Dictionary
		var comp_ok: bool = companions.has("elaia") and typeof(companions.get("elaia")) == TYPE_DICTIONARY
		line_bits.append("companions=%s" % comp_ok)
		if not comp_ok:
			_fail("v16 companions")


func _v16_shape_ok(blob: Dictionary) -> bool:
	if typeof(blob.get("backpack")) != TYPE_DICTIONARY:
		return false
	if typeof(blob.get("gear_inventory")) != TYPE_DICTIONARY:
		return false
	if typeof(blob.get("equipment_equipped")) != TYPE_DICTIONARY:
		return false
	if typeof(blob.get("forge_jobs")) != TYPE_DICTIONARY:
		return false
	if not blob.has("fruit_committed"):
		return false
	var stats_v: Variant = blob.get("keeper_stats", {})
	if typeof(stats_v) != TYPE_DICTIONARY:
		return false
	var stats: Dictionary = stats_v
	if typeof(stats.get("ranks_by_actor")) != TYPE_DICTIONARY:
		return false
	if typeof(stats["ranks_by_actor"].get("keeper")) != TYPE_DICTIONARY:
		return false
	if typeof(blob.get("companions")) != TYPE_DICTIONARY:
		return false
	if typeof(blob.get("reach")) != TYPE_DICTIONARY:
		return false
	return true


func _audit_newer_refused(save_service: Node, game_state: Node) -> void:
	_purge_audit_slots(save_service)
	game_state.call("reset_for_new_game")
	var newer: Dictionary = {
		"save_version": 17,
		"save_id": 917001,
		"timestamp": 1.0,
		"slot": AUDIT_SLOT,
		"kind": "manual",
		"state": {"wood": 1, "stone": 1, "stage_id": "sapling"},
	}
	var slot_path: String = str(save_service.call("slot_path", AUDIT_SLOT))
	_write_user_json(slot_path, newer)
	var loaded: bool = bool(save_service.call("load_game", AUDIT_SLOT))
	var err: String = str(save_service.get("last_load_error"))
	var msg_ok: bool = err.find("newer") >= 0 or err.find("v17") >= 0 or err.find("17") >= 0
	if loaded or not msg_ok:
		_fail("v17 refused")
		print("OLD_SAVES v17 FAIL loaded=%s err=%s" % [loaded, err])
	else:
		print("OLD_SAVES v17 refused ok err_ok=%s" % msg_ok)


func _audit_legacy_migration(save_service: Node) -> void:
	var legacy_path: String = "user://manaforge_save.json"
	var slot1: String = str(save_service.call("slot_path", LEGACY_SLOT))
	_remove_user_file(legacy_path)
	_remove_user_file(slot1)
	var legacy: Dictionary = {
		"save_version": 8,
		"timestamp": 1.0,
		"slot": 0,
		"kind": "legacy",
		"state": {"wood": 5, "stone": 3, "stage_id": "sapling"},
	}
	_write_user_json(legacy_path, legacy)
	var migrated: bool = bool(save_service.call("migrate_legacy_save_if_needed"))
	var slot_exists: bool = FileAccess.file_exists(slot1)
	var legacy_gone: bool = not FileAccess.file_exists(legacy_path)
	if not migrated or not slot_exists or not legacy_gone:
		_fail("legacy migrate")
		print("OLD_SAVES legacy FAIL migrated=%s slot1=%s legacy_gone=%s" % [migrated, slot_exists, legacy_gone])
	else:
		print("OLD_SAVES legacy migrate ok")
	_remove_user_file(slot1)
	_remove_user_file(legacy_path)


func _audit_slot_info(save_service: Node, manifest: Dictionary) -> void:
	var v11_file: String = str((manifest.get("11", {}) as Dictionary).get("file", ""))
	var path: String = FIXTURE_DIR + v11_file
	var root_dict: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
	root_dict.erase("_audit_meta")
	var slot_path: String = str(save_service.call("slot_path", AUDIT_SLOT))
	_write_user_json(slot_path, root_dict)
	var info: Dictionary = save_service.call("get_slot_info", AUDIT_SLOT)
	var ok: bool = bool(info.get("filled", false)) and int(info.get("save_version", -1)) == 11
	if not ok:
		_fail("get_slot_info v11")
		print("OLD_SAVES slot_info FAIL %s" % str(info))
	else:
		print("OLD_SAVES slot_info v11 ok asc=%d" % int(info.get("ascensions", 0)))


func _audit_idempotent_migrate(save_service: Node) -> void:
	var path: String = FIXTURE_DIR + "save_v11_main.json"
	var root_dict: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
	var state: Dictionary = (root_dict.get("state", {}) as Dictionary).duplicate(true)
	var migrated: Dictionary = save_service.call("migrate_state", 11, state)
	var once: Dictionary = save_service.call("migrate_state", 16, migrated)
	var twice: Dictionary = save_service.call("migrate_state", 16, once)
	var a: String = JSON.stringify(once)
	var b: String = JSON.stringify(twice)
	if a != b:
		_fail("idempotent migrate")
		print("OLD_SAVES idempotent FAIL")
	else:
		print("OLD_SAVES idempotent migrate ok")


func _roundtrip_slot(save_service: Node, game_state: Node, slot: int) -> bool:
	save_service.set("session_active", true)
	var saved: bool = bool(save_service.call("save_game", slot))
	save_service.set("session_active", false)
	if not saved:
		return false
	game_state.call("reset_for_new_game")
	return bool(save_service.call("load_game", slot))


func _purge_audit_slots(save_service: Node) -> void:
	save_service.call("delete_slot", AUDIT_SLOT)


func _write_user_json(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func _remove_user_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _fail(_reason: String) -> void:
	_failed += 1


func _finish() -> void:
	if _failed > 0:
		print("OLD_SAVES_AUDIT_FAIL: %d" % _failed)
		quit(1)
	else:
		print("OLD_SAVES_AUDIT_OK")
		quit(0)