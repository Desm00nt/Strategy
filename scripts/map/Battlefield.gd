# Battlefield.gd
# Owns the game world: the isometric grid, all buildings & units, spawning,
# combat queries, and ground/hover rendering. Drives GameManager.tick() each
# frame and bridges EventBus spawn requests to actual entity creation.
class_name Battlefield
extends Node2D

const MAP_SIZE := 14
const HQ_CELL := Vector2i(7, 12)
const SPAWN_CELL := Vector2i(7, 0)

# Two shades for the checkerboard ground.
const GROUND_A := Color(0.149, 0.176, 0.216)
const GROUND_B := Color(0.133, 0.157, 0.196)
const TINT_ENEMY := Color(0.34, 0.16, 0.16, 0.5)   # spawn zone (top)
const TINT_PLAYER := Color(0.16, 0.30, 0.22, 0.5)  # HQ zone (bottom)
const HOVER_OK := Color(0.35, 0.85, 0.4, 0.45)
const HOVER_BAD := Color(0.9, 0.28, 0.28, 0.45)

var buildings: Dictionary = {}  # cell (Vector2i) -> Building
var units: Array = []           # Combatant[]
var player_hq: Building
var enemy_spawn_world: Vector2
var player_hq_world: Vector2

var selected_building_type: int = -1
var hovered_cell: Vector2i = Vector2i(-1, -1)
var hover_valid: bool = false

@onready var entity_layer: Node2D = $EntityLayer
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	add_to_group("battlefield")
	enemy_spawn_world = IsoCoords.grid_to_worldv(SPAWN_CELL)
	# Place the HQ first (free, no energy cost).
	place_initial_hq()
	player_hq_world = player_hq.global_position
	# Centre the camera between spawn and HQ.
	camera.position = (enemy_spawn_world + player_hq_world) * 0.5
	# Wire up wave spawns.
	EventBus.enemy_spawn_requested.connect(_on_enemy_spawn_requested)
	GameManager.reset_run()
	EventBus.log_message.emit("Defend your Command Center. Build, then survive 10 waves.", Color(0.8, 0.9, 1.0))


func place_initial_hq() -> void:
	var def := BuildingDefs.get_def(BuildingDefs.Type.HQ)
	var b := Building.new()
	b.initialize(def, HQ_CELL)
	b.destroyed.connect(_on_building_destroyed)
	entity_layer.add_child(b)
	buildings[HQ_CELL] = b
	player_hq = b
	GameStats.add_building(def.power_produce, def.power_use)


func _process(_delta: float) -> void:
	# Update hover cell from the mouse (in world space).
	var mp: Vector2 = get_global_mouse_position()
	hovered_cell = IsoCoords.world_to_grid(mp)
	hover_valid = _can_place(hovered_cell)
	queue_redraw()


func _draw() -> void:
	_draw_ground()
	_draw_hover()


func _draw_ground() -> void:
	# Draw north-to-south (increasing gx+gy) so southern tiles overlap correctly.
	for s in range(0, MAP_SIZE * 2 - 1):
		var gx_start: int = max(0, s - (MAP_SIZE - 1))
		var gx_end: int = min(MAP_SIZE - 1, s)
		for gx in range(gx_start, gx_end + 1):
			var gy: int = s - gx
			var cell := Vector2i(gx, gy)
			var origin := IsoCoords.grid_to_worldv(cell)
			var base := GROUND_A if (gx + gy) % 2 == 0 else GROUND_B
			IsoDraw.draw_ground_tile(self, base, origin)
			if gy <= 2:
				IsoDraw.draw_ground_tile(self, TINT_ENEMY, origin)
			elif gy >= MAP_SIZE - 3:
				IsoDraw.draw_ground_tile(self, TINT_PLAYER, origin)


func _draw_hover() -> void:
	if not _in_bounds(hovered_cell):
		return
	var origin := IsoCoords.grid_to_worldv(hovered_cell)
	if selected_building_type == -1:
		# Just a faint pointer when nothing is selected.
		IsoDraw.draw_ground_tile(self, Color(1, 1, 1, 0.12), origin)
		return
	var col := HOVER_OK if hover_valid else HOVER_BAD
	IsoDraw.draw_ground_tile(self, col, origin)
	# Ghost preview of the building's footprint height.
	if hover_valid:
		var d := BuildingDefs.get_def(selected_building_type)
		IsoDraw.draw_box(self, d.height, Color(d.top_color.r, d.top_color.g, d.top_color.b, 0.55),
				Color(d.left_color.r, d.left_color.g, d.left_color.b, 0.45),
				Color(d.right_color.r, d.right_color.g, d.right_color.b, 0.45), origin)


# --- placement ------------------------------------------------------------

func set_selected_building(t: int) -> void:
	selected_building_type = t


func _in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < MAP_SIZE and cell.y >= 0 and cell.y < MAP_SIZE


func _can_place(cell: Vector2i) -> bool:
	if selected_building_type == -1:
		return false
	if not _in_bounds(cell):
		return false
	if buildings.has(cell):
		return false
	var d := BuildingDefs.get_def(selected_building_type)
	if not GameStats.can_afford(d.cost):
		return false
	if d.power_use > 0 and GameStats.energy_available() < d.power_use:
		return false
	# Keep the spawn column clear so enemies always have a path to march down.
	if cell == SPAWN_CELL:
		return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_building_type != -1 and _can_place(hovered_cell):
			_place_building(selected_building_type, hovered_cell)
		elif selected_building_type != -1:
			EventBus.log_message.emit("Can't build there.", Color(0.95, 0.6, 0.4))
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		# Right-click cancels the current build selection.
		selected_building_type = -1


func _place_building(type: int, cell: Vector2i) -> void:
	var d := BuildingDefs.get_def(type)
	if not GameStats.spend(d.cost):
		return
	GameStats.add_building(d.power_produce, d.power_use)
	var b := Building.new()
	b.initialize(d, cell)
	b.destroyed.connect(_on_building_destroyed)
	entity_layer.add_child(b)
	buildings[cell] = b
	EventBus.building_built.emit(d.key, cell)
	EventBus.log_message.emit("Built %s." % d.name, Color(0.6, 0.9, 0.7))


func _on_building_destroyed(b: Building) -> void:
	buildings.erase(b.cell)
	if b == player_hq:
		player_hq = null


# --- spawning -------------------------------------------------------------

func _on_enemy_spawn_requested(key: String) -> void:
	spawn_enemy(key)


func spawn_enemy(key: String) -> void:
	var d := UnitDefs.get_def(key)
	if d == null:
		return
	var c := Combatant.new()
	c.initialize(d, UnitDefs.Faction.ENEMY)
	# Spread spawns across a few columns near the spawn cell so waves fan out.
	var jitter := Vector2(randf_range(-1.0, 1.0), 0.0) * IsoCoords.TILE_W * 0.5
	c.global_position = enemy_spawn_world + jitter
	entity_layer.add_child(c)
	units.append(c)


func spawn_soldier_near(cell: Vector2i) -> void:
	var d := UnitDefs.get_def("soldier")
	if d == null:
		return
	var c := Combatant.new()
	c.initialize(d, UnitDefs.Faction.PLAYER)
	# Emerge just in front (toward the enemy / up) of the barracks.
	var base := IsoCoords.grid_to_worldv(cell)
	c.global_position = base + Vector2(randf_range(-12.0, 12.0), -IsoCoords.TILE_H * 0.75)
	entity_layer.add_child(c)
	units.append(c)


func on_combatant_died(c: Combatant) -> void:
	units.erase(c)
	if c.faction == UnitDefs.Faction.ENEMY:
		EventBus.enemy_killed.emit(c.def.key, c.def.reward)


# --- combat queries (used by turrets & units) -----------------------------

func find_nearest_hostile_combatant(world_pos: Vector2, faction: int, max_range: float) -> Combatant:
	var best: Combatant = null
	var best_d := max_range
	for c in units:
		if c == null or not is_instance_valid(c):
			continue
		if c.faction == faction:
			continue
		var d: float = world_pos.distance_to(c.global_position)
		if d <= best_d:
			best_d = d
			best = c
	return best


func find_nearest_hostile_building(world_pos: Vector2, faction: int, max_range: float) -> Building:
	var best: Building = null
	var best_d := max_range
	for key in buildings.keys():
		var b: Building = buildings[key]
		if b == null or not is_instance_valid(b):
			continue
		if b.faction == faction:
			continue
		var d: float = world_pos.distance_to(b.global_position)
		if d <= best_d:
			best_d = d
			best = b
	return best
