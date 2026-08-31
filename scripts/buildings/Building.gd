# Building.gd
# A player structure placed on a grid cell. Draws itself as a 2.5D box and runs
# type-specific behaviour (turret shoots, extractor yields credits, barracks
# trains soldiers). All types share this one class; behaviour branches on def.type.
class_name Building
extends Node2D

var def: BuildingDefs.Def
var cell: Vector2i
var hp: int = 0
var faction: int = UnitDefs.Faction.PLAYER

var _income_acc: float = 0.0
var _train_acc: float = 0.0
var _attack_cd: float = 0.0

signal destroyed(b)


func initialize(p_def: BuildingDefs.Def, p_cell: Vector2i) -> void:
	def = p_def
	cell = p_cell


func _ready() -> void:
	position = IsoCoords.grid_to_worldv(cell)
	hp = def.max_hp
	# Slight per-instance jitter so same-type buildings don't look identical.
	z_as_relative = true


func _process(delta: float) -> void:
	if def == null:
		return
	_attack_cd = max(0.0, _attack_cd - delta)
	match def.type:
		BuildingDefs.Type.TURRET:
			_tick_turret(delta)
		BuildingDefs.Type.EXTRACTOR:
			_tick_extractor(delta)
		BuildingDefs.Type.BARRACKS:
			_tick_barracks(delta)
	# Only redraw when HP changed would be optimal; cheap enough to redraw always.
	queue_redraw()


func _tick_turret(_delta: float) -> void:
	if _attack_cd > 0.0:
		return
	var bf = get_battlefield()
	if bf == null:
		return
	# Turret range is in grid units; convert to a world-space radius.
	var world_range: float = def.attack_range * 40.0
	var target = bf.find_nearest_hostile_combatant(global_position, faction, world_range)
	if target != null and is_instance_valid(target):
		target.take_damage(def.attack_damage, self)
		_attack_cd = def.attack_cooldown


func _tick_extractor(delta: float) -> void:
	_income_acc += delta
	while _income_acc >= 1.0:
		_income_acc -= 1.0
		GameStats.grant(def.income_per_sec)


func _tick_barracks(delta: float) -> void:
	_train_acc += delta
	if _train_acc >= def.train_time:
		_train_acc = 0.0
		var bf = get_battlefield()
		if bf != null:
			bf.spawn_soldier_near(cell)


func take_damage(amount: int, _from: Node) -> void:
	hp -= amount
	if hp <= 0:
		hp = 0
		_die()


func _die() -> void:
	destroyed.emit(self)
	GameStats.remove_building(def.power_produce, def.power_use)
	EventBus.building_removed.emit(cell)
	if def.type == BuildingDefs.Type.HQ:
		GameManager.report_hq_destroyed()
	queue_free()


func get_battlefield() -> Node:
	var tree = get_tree()
	if tree == null:
		return null
	return tree.get_first_node_in_group("battlefield")


func _draw() -> void:
	if def == null:
		return
	IsoDraw.draw_box(self, def.height, def.top_color, def.left_color, def.right_color)
	# Roof label dot so building type is readable at a glance.
	var marker := Color(1, 1, 1, 0.85)
	match def.type:
		BuildingDefs.Type.TURRET:
			marker = Color(1.0, 0.85, 0.2)
		BuildingDefs.Type.EXTRACTOR:
			marker = Color(0.4, 1.0, 0.5)
		BuildingDefs.Type.GENERATOR:
			marker = Color(0.3, 0.9, 1.0)
		BuildingDefs.Type.BARRACKS:
			marker = Color(1.0, 0.6, 0.3)
		BuildingDefs.Type.HQ:
			marker = Color(1.0, 1.0, 1.0)
	draw_circle(Vector2(0.0, -def.height - 2.0), 2.5, marker)
	if hp < def.max_hp:
		IsoDraw.draw_health_bar(self, Vector2.ZERO, def.height,
				float(hp) / float(def.max_hp))
