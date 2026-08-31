# BuildingDefs.gd
# Static registry of building definitions. Pure data -> unit-testable.
class_name BuildingDefs
extends RefCounted

enum Type { HQ, EXTRACTOR, GENERATOR, TURRET, BARRACKS }

class Def:
	var type: int
	var key: String
	var name: String
	var cost: int = 0           # credits to build
	var power_use: int = 0      # energy consumed (>=0). Generators produce energy.
	var power_produce: int = 0  # energy produced (only generators)
	var max_hp: int = 100
	var height: float = 24.0    # visual 2.5D box height
	var top_color: Color = Color.WHITE
	var left_color: Color = Color.GRAY
	var right_color: Color = Color.DIM_GRAY
	# Combat (turret).
	var attack_damage: int = 0
	var attack_range: int = 0     # in grid (Manhattan) units
	var attack_cooldown: float = 0.0
	# Economy (extractor).
	var income_per_sec: int = 0
	# Production (barracks).
	var train_time: float = 0.0
	var train_unit: String = ""

static var _defs: Dictionary = {}
static var _initialized: bool = false

static func _init_defs() -> void:
	if _initialized:
		return
	_initialized = true
	var d: Def

	# HQ — the core. Lose it => lose the game.
	d = Def.new()
	d.type = Type.HQ; d.key = "hq"; d.name = "Command Center"
	d.cost = 0; d.power_use = 0; d.max_hp = 600; d.height = 58.0
	d.top_color = Color("#c9b896"); d.left_color = Color("#9c8a6c"); d.right_color = Color("#766651")
	_defs[Type.HQ] = d

	# Extractor — generates credits.
	d = Def.new()
	d.type = Type.EXTRACTOR; d.key = "extractor"; d.name = "Mineral Extractor"
	d.cost = 60; d.power_use = 2; d.max_hp = 120; d.height = 30.0
	d.income_per_sec = 6
	d.top_color = Color("#e0a23a"); d.left_color = Color("#b07a22"); d.right_color = Color("#7e561a")
	_defs[Type.EXTRACTOR] = d

	# Generator — raises the energy cap.
	d = Def.new()
	d.type = Type.GENERATOR; d.key = "generator"; d.name = "Power Generator"
	d.cost = 50; d.power_use = 0; d.power_produce = 8; d.max_hp = 110; d.height = 34.0
	d.top_color = Color("#37c2b0"); d.left_color = Color("#24998a"); d.right_color = Color("#176f63")
	_defs[Type.GENERATOR] = d

	# Turret — point defense, auto-attacks enemies in range.
	d = Def.new()
	d.type = Type.TURRET; d.key = "turret"; d.name = "Autocannon Turret"
	d.cost = 80; d.power_use = 3; d.max_hp = 160; d.height = 40.0
	d.attack_damage = 14; d.attack_range = 4; d.attack_cooldown = 0.8
	d.top_color = Color("#c7513a"); d.left_color = Color("#9a3d2c"); d.right_color = Color("#6e2b1f")
	_defs[Type.TURRET] = d

	# Barracks — periodically trains soldiers that auto-attack the enemy.
	d = Def.new()
	d.type = Type.BARRACKS; d.key = "barracks"; d.name = "Barracks"
	d.cost = 100; d.power_use = 4; d.max_hp = 200; d.height = 44.0
	d.train_time = 6.0; d.train_unit = "soldier"
	d.top_color = Color("#9aa24e"); d.left_color = Color("#777d39"); d.right_color = Color("#555a29")
	_defs[Type.BARRACKS] = d

static func get_def(type: int) -> Def:
	_init_defs()
	return _defs[type]

static func get_def_by_key(key: String) -> Def:
	_init_defs()
	for t in _defs.keys():
		var d: Def = _defs[t]
		if d.key == key:
			return d
	return null

static func all_keys() -> Array:
	_init_defs()
	var out: Array = []
	for t in _defs.keys():
		out.append(_defs[t].key)
	return out

# Power balance: sum of (produce - use) across all building defs in a list.
static func power_balance(types: Array) -> int:
	var net := 0
	for t in types:
		var d := get_def(t)
		net += d.power_produce - d.power_use
	return net
