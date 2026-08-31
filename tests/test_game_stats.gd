extends "res://tests/TestBase.gd"

func _before() -> void:
	GameStats.reset()


func test_reset_values() -> void:
	_before()
	eq(GameStats.credits, GameStats.STARTING_CREDITS, "starting credits")
	eq(GameStats.energy_cap, GameStats.STARTING_ENERGY_CAP, "starting cap")
	eq(GameStats.energy_used, 0, "no used at start")
	eq(GameStats.energy_available(), GameStats.STARTING_ENERGY_CAP, "avail = cap")


func test_spend_and_grant() -> void:
	_before()
	var start := GameStats.credits
	ok(GameStats.spend(50), "spend 50 ok")
	eq(GameStats.credits, start - 50, "credits after spend")
	GameStats.grant(30)
	eq(GameStats.credits, start - 50 + 30, "credits after grant")


func test_spend_insufficient() -> void:
	_before()
	var start := GameStats.credits
	ok(not GameStats.spend(start + 1), "cannot overspend")
	eq(GameStats.credits, start, "credits unchanged on failed spend")


func test_can_afford() -> void:
	_before()
	ok(GameStats.can_afford(GameStats.STARTING_CREDITS), "afford exact")
	ok(GameStats.can_afford(0), "afford 0")
	ok(not GameStats.can_afford(GameStats.STARTING_CREDITS + 1), "not afford more")


func test_energy_add_remove() -> void:
	_before()
	# A generator: +8 produce, 0 use.
	GameStats.add_building(8, 0)
	eq(GameStats.energy_cap, GameStats.STARTING_ENERGY_CAP + 8, "cap after gen")
	eq(GameStats.energy_used, 0, "used still 0")
	eq(GameStats.energy_available(), GameStats.STARTING_ENERGY_CAP + 8, "avail after gen")
	# An extractor: 0 produce, 2 use.
	GameStats.add_building(0, 2)
	eq(GameStats.energy_used, 2, "used after extractor")
	eq(GameStats.energy_available(), GameStats.STARTING_ENERGY_CAP + 8 - 2, "avail after both")
	# Remove the generator.
	GameStats.remove_building(8, 0)
	eq(GameStats.energy_cap, GameStats.STARTING_ENERGY_CAP, "cap restored")
	eq(GameStats.energy_used, 2, "used unchanged")


func test_energy_never_negative() -> void:
	_before()
	GameStats.add_building(0, 5)
	GameStats.remove_building(0, 5)
	eq(GameStats.energy_used, 0, "used clamps at 0")
