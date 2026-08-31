# Combatant.gd
# A mobile unit (player soldier or enemy). Moves toward an objective, acquires
# nearby hostiles, and attacks them in range. Draws itself as a coloured disc
# with a health bar. Y-sorted by the entity layer for the 2.5D depth effect.
class_name Combatant
extends Node2D

var def: UnitDefs.Def
var faction: int = UnitDefs.Faction.PLAYER
var hp: int = 0

var target: Node2D = null
var _attack_cd: float = 0.0

# How far (world units) a unit notices hostiles and will divert to fight them.
const ACQUIRE_RANGE := 220.0

signal killed(c)


func initialize(p_def: UnitDefs.Def, p_faction: int) -> void:
	def = p_def
	faction = p_faction
	hp = def.max_hp


func _process(delta: float) -> void:
	if def == null:
		return
	_attack_cd = max(0.0, _attack_cd - delta)
	_acquire_target()
	if is_instance_valid(target):
		var d: float = global_position.distance_to(target.global_position)
		if d <= def.attack_range:
			_attack(target)
		else:
			_move_toward(target.global_position, delta)
	else:
		_move_toward(_objective(), delta)
	queue_redraw()


func _acquire_target() -> void:
	var bf = get_battlefield()
	if bf == null:
		return
	# Drop stale targets.
	if not is_instance_valid(target):
		target = null
	elif global_position.distance_to(target.global_position) > ACQUIRE_RANGE * 1.25:
		target = null
	else:
		return
	# Prefer the nearest hostile unit; fall back to a hostile building.
	var c = bf.find_nearest_hostile_combatant(global_position, faction, ACQUIRE_RANGE)
	if c != null:
		target = c
		return
	var b = bf.find_nearest_hostile_building(global_position, faction, ACQUIRE_RANGE)
	if b != null:
		target = b


func _objective() -> Vector2:
	var bf = get_battlefield()
	if bf == null:
		return global_position
	if faction == UnitDefs.Faction.PLAYER:
		return bf.enemy_spawn_world
	return bf.player_hq_world


func _move_toward(dest: Vector2, delta: float) -> void:
	var to: Vector2 = dest - global_position
	var d: float = to.length()
	if d < 0.5:
		return
	var step: float = def.move_speed * delta
	if step > d:
		step = d
	global_position += to.normalized() * step


func _attack(t: Node2D) -> void:
	if _attack_cd > 0.0:
		return
	if t.has_method("take_damage"):
		t.take_damage(def.attack_damage, self)
		_attack_cd = def.attack_cooldown


func take_damage(amount: int, _from: Node) -> void:
	hp -= amount
	if hp <= 0:
		hp = 0
		_die()


func _die() -> void:
	killed.emit(self)
	var bf = get_battlefield()
	if bf != null:
		bf.on_combatant_died(self)
	queue_free()


func get_battlefield() -> Node:
	var tree = get_tree()
	if tree == null:
		return null
	return tree.get_first_node_in_group("battlefield")


func _draw() -> void:
	if def == null:
		return
	# Soft shadow under the unit for grounding.
	draw_circle(Vector2(2.0, 3.0), def.radius, Color(0.0, 0.0, 0.0, 0.25))
	# Body.
	draw_circle(Vector2.ZERO, def.radius, def.color)
	draw_arc(Vector2.ZERO, def.radius, 0.0, TAU, 24, Color(0.0, 0.0, 0.0, 0.55), 1.4)
	# Faction ring so player vs enemy is instantly readable.
	var ring := Color(0.85, 0.95, 1.0) if faction == UnitDefs.Faction.PLAYER else Color(1.0, 0.5, 0.45)
	draw_arc(Vector2.ZERO, def.radius + 1.5, 0.0, TAU, 24, ring, 1.0)
	if hp < def.max_hp:
		IsoDraw.draw_health_bar(self, Vector2.ZERO, def.radius + 4.0,
				float(hp) / float(def.max_hp), 30.0, 4.0)
