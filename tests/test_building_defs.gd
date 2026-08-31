extends "res://tests/TestBase.gd"

func test_all_defs_present() -> void:
	for t in [BuildingDefs.Type.HQ, BuildingDefs.Type.EXTRACTOR, BuildingDefs.Type.GENERATOR,
			  BuildingDefs.Type.TURRET, BuildingDefs.Type.BARRACKS]:
		var d := BuildingDefs.get_def(t)
		neq(d, null, "def for type %d" % t)
		ok(d.max_hp > 0, "%s hp>0" % d.name)
		ok(d.height > 0.0, "%s height>0" % d.name)

func test_key_lookup() -> void:
	eq(BuildingDefs.get_def_by_key("hq").type, BuildingDefs.Type.HQ, "hq key")
	eq(BuildingDefs.get_def_by_key("turret").type, BuildingDefs.Type.TURRET, "turret key")
	eq(BuildingDefs.get_def_by_key("nope"), null, "unknown key -> null")

func test_hq_is_free() -> void:
	# The HQ is the starting building; it must cost nothing.
	eq(BuildingDefs.get_def(BuildingDefs.Type.HQ).cost, 0, "HQ cost 0")

func test_extractor_generates_income() -> void:
	var d := BuildingDefs.get_def(BuildingDefs.Type.EXTRACTOR)
	gt(d.income_per_sec, 0, "extractor income > 0")

func test_generator_produces_power() -> void:
	var d := BuildingDefs.get_def(BuildingDefs.Type.GENERATOR)
	gt(d.power_produce, 0, "generator produces power")
	eq(d.power_use, 0, "generator uses no power")

func test_turret_combat_stats() -> void:
	var d := BuildingDefs.get_def(BuildingDefs.Type.TURRET)
	gt(d.attack_damage, 0, "turret damage > 0")
	gt(d.attack_range, 0, "turret range > 0")
	gt(d.attack_cooldown, 0.0, "turret cooldown > 0")

func test_barracks_trains_soldier() -> void:
	var d := BuildingDefs.get_def(BuildingDefs.Type.BARRACKS)
	eq(d.train_unit, "soldier", "barracks trains soldier")
	gt(d.train_time, 0.0, "barracks train time > 0")

func test_power_balance() -> void:
	# 1 generator (+8) and 1 extractor (-2) -> +6
	var bal := BuildingDefs.power_balance([BuildingDefs.Type.GENERATOR, BuildingDefs.Type.EXTRACTOR])
	eq(bal, 6, "gen+extractor = +6")
	# 2 turrets (-3 each) = -6
	var bal2 := BuildingDefs.power_balance([BuildingDefs.Type.TURRET, BuildingDefs.Type.TURRET])
	eq(bal2, -6, "2 turrets = -6")

func test_all_keys_count() -> void:
	eq(BuildingDefs.all_keys().size(), 5, "5 building keys")
