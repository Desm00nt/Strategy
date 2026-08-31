# UnitDefs.gd
# Static registry of unit (mobile combatant) definitions. Pure data.
class_name UnitDefs
extends RefCounted

enum Faction { PLAYER, ENEMY }

class Def:
	var key: String
	var name: String
	var faction: int = Faction.PLAYER
	var max_hp: int = 100
	var move_speed: float = 60.0     # world units / sec
	var attack_damage: int = 8
	var attack_range: float = 40.0   # world units (Euclidean)
	var attack_cooldown: float = 1.0
	var radius: float = 9.0          # body radius (screen)
	var color: Color = Color.WHITE
	var reward: int = 0              # credits granted when killed (enemies)

static var _defs: Dictionary = {}
static var _initialized: bool = false

static func _init_defs() -> void:
	if _initialized:
		return
	_initialized = true
	var d: Def

	# Player soldier — trained by barracks, marches on the enemy HQ.
	d = Def.new()
	d.key = "soldier"; d.name = "Soldier"; d.faction = Faction.PLAYER
	d.max_hp = 70; d.move_speed = 55.0
	d.attack_damage = 10; d.attack_range = 34.0; d.attack_cooldown = 0.9
	d.radius = 9.0; d.color = Color("#7fd1ff"); d.reward = 0
	_defs[d.key] = d

	# Basic enemy grunt.
	d = Def.new()
	d.key = "grunt"; d.name = "Grunt"; d.faction = Faction.ENEMY
	d.max_hp = 50; d.move_speed = 42.0
	d.attack_damage = 8; d.attack_range = 30.0; d.attack_cooldown = 1.0
	d.radius = 9.0; d.color = Color("#e0625a"); d.reward = 6
	_defs[d.key] = d

	# Tougher enemy bruiser.
	d = Def.new()
	d.key = "bruiser"; d.name = "Bruiser"; d.faction = Faction.ENEMY
	d.max_hp = 160; d.move_speed = 32.0
	d.attack_damage = 18; d.attack_range = 32.0; d.attack_cooldown = 1.3
	d.radius = 12.0; d.color = Color("#b23a8e"); d.reward = 14
	_defs[d.key] = d

	# Fast enemy runner.
	d = Def.new()
	d.key = "runner"; d.name = "Runner"; d.faction = Faction.ENEMY
	d.max_hp = 32; d.move_speed = 78.0
	d.attack_damage = 5; d.attack_range = 26.0; d.attack_cooldown = 0.7
	d.radius = 7.0; d.color = Color("#f2c14e"); d.reward = 5
	_defs[d.key] = d

static func get_def(key: String) -> Def:
	_init_defs()
	return _defs.get(key, null)

static func all_enemy_keys() -> Array:
	_init_defs()
	var out: Array = []
	for k in _defs.keys():
		var d: Def = _defs[k]
		if d.faction == Faction.ENEMY:
			out.append(k)
	return out
