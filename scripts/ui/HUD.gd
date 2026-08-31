# HUD.gd
# Top resource bar + build toolbar + log line. Listens to EventBus and GameStats
# to stay in sync. Build buttons toggle the Battlefield's selected building type.
extends CanvasLayer

const BUILD_TYPES: Array = [
	BuildingDefs.Type.EXTRACTOR,
	BuildingDefs.Type.GENERATOR,
	BuildingDefs.Type.TURRET,
	BuildingDefs.Type.BARRACKS,
]

var battlefield: Node
var credits_label: Label
var energy_label: Label
var wave_label: Label
var timer_label: Label
var enemies_label: Label
var log_label: Label
var hint_label: Label
var start_wave_btn: Button
var build_buttons: Dictionary = {} # int type -> Button
var selected_type: int = -1


func _ready() -> void:
	_build_ui()
	_connect_signals()
	battlefield = get_tree().get_first_node_in_group("battlefield")
	_refresh_economy()
	_refresh_wave()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- Top bar ---
	var top := Panel.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 56
	top.add_theme_stylebox_override("panel", _bar_style(Color(0.09, 0.11, 0.16, 0.92)))
	root.add_child(top)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 14
	hbox.offset_right = -14
	hbox.offset_top = 6
	hbox.offset_bottom = -6
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	hbox.add_theme_constant_override("separation", 22)
	top.add_child(hbox)

	credits_label = _make_label("$ %d")
	energy_label = _make_label("PWR %d/%d")
	wave_label = _make_label("Wave 0/%d")
	timer_label = _make_label("PREP 0s")
	enemies_label = _make_label("Enemies 0")
	for l in [credits_label, energy_label, wave_label, timer_label, enemies_label]:
		l.custom_minimum_size = Vector2(120, 0)
		hbox.add_child(l)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	start_wave_btn = Button.new()
	start_wave_btn.text = "Start Wave ▶"
	start_wave_btn.custom_minimum_size = Vector2(140, 0)
	start_wave_btn.add_theme_font_size_override("font_size", 14)
	start_wave_btn.pressed.connect(_on_start_wave)
	hbox.add_child(start_wave_btn)

	# --- Build toolbar (bottom centre) ---
	var build_panel := Panel.new()
	build_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	build_panel.anchor_left = 0.5
	build_panel.anchor_right = 0.5
	build_panel.offset_left = -300
	build_panel.offset_right = 300
	build_panel.offset_top = -76
	build_panel.offset_bottom = -12
	build_panel.add_theme_stylebox_override("panel", _bar_style(Color(0.09, 0.11, 0.16, 0.92)))
	root.add_child(build_panel)

	var bhbox := HBoxContainer.new()
	bhbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	bhbox.offset_left = 10
	bhbox.offset_right = -10
	bhbox.offset_top = 8
	bhbox.offset_bottom = -8
	bhbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bhbox.add_theme_constant_override("separation", 10)
	build_panel.add_child(bhbox)

	for t in BUILD_TYPES:
		var d := BuildingDefs.get_def(t)
		var btn := Button.new()
		btn.text = "%s\n$%d  ⚡%d" % [d.name, d.cost, d.power_use]
		btn.custom_minimum_size = Vector2(138, 54)
		btn.add_theme_font_size_override("font_size", 12)
		btn.add_theme_constant_override("line_spacing", 2)
		btn.toggle_mode = true
		btn.pressed.connect(_on_build_pressed.bind(t))
		bhbox.add_child(btn)
		build_buttons[t] = btn

	# --- Log line ---
	log_label = Label.new()
	log_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	log_label.offset_top = -34
	log_label.offset_left = 14
	log_label.offset_right = -14
	log_label.offset_bottom = -8
	log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	log_label.add_theme_font_size_override("font_size", 14)
	log_label.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	root.add_child(log_label)

	# --- Hint ---
	hint_label = Label.new()
	hint_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hint_label.offset_left = 14
	hint_label.offset_top = 60
	hint_label.text = "Left-click: build   |   Right-click: cancel"
	hint_label.add_theme_font_size_override("font_size", 12)
	hint_label.add_theme_color_override("font_color", Color(0.6, 0.7, 0.85, 0.8))
	root.add_child(hint_label)


func _make_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


func _bar_style(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_width_bottom = 2
	s.border_color = Color(0.2, 0.26, 0.36, 0.9)
	s.corner_radius_top_left = 0
	s.corner_radius_top_right = 0
	s.corner_radius_bottom_left = 6
	s.corner_radius_bottom_right = 6
	return s


func _connect_signals() -> void:
	EventBus.credits_changed.connect(func(_a): _refresh_economy())
	EventBus.energy_changed.connect(func(_u, _c): _refresh_economy())
	EventBus.prep_started.connect(_on_prep_started)
	EventBus.wave_started.connect(_on_wave_started)
	EventBus.wave_cleared.connect(_on_wave_cleared)
	EventBus.game_won.connect(_on_game_won)
	EventBus.game_lost.connect(_on_game_lost)
	EventBus.log_message.connect(_on_log_message)


func _process(_delta: float) -> void:
	# Tick-driven fields that change continuously.
	if GameManager.phase == GameManager.Phase.PREP:
		timer_label.text = "PREP %ds" % int(ceil(GameManager.prep_timer))
	elif GameManager.phase == GameManager.Phase.WAVE:
		timer_label.text = "WAVE"
	else:
		timer_label.text = GameManager.phase_name()
	enemies_label.text = "Enemies %d" % GameManager.enemies_alive
	start_wave_btn.disabled = not (GameManager.phase == GameManager.Phase.PREP)


func _refresh_economy() -> void:
	credits_label.text = "$ %d" % GameStats.credits
	energy_label.text = "PWR %d/%d" % [GameStats.energy_used, GameStats.energy_cap]
	# Update build button disabled/affordability state.
	for t in build_buttons.keys():
		var btn: Button = build_buttons[t]
		var d := BuildingDefs.get_def(t)
		var afford: bool = GameStats.can_afford(d.cost)
		var power_ok: bool = d.power_use <= 0 or GameStats.energy_available() >= d.power_use
		btn.disabled = not (afford and power_ok)
		btn.modulate = Color(1, 1, 1, 1) if (afford and power_ok) else Color(1, 1, 1, 0.45)


func _refresh_wave() -> void:
	wave_label.text = "Wave %d/%d" % [GameManager.wave_index + 1, GameManager.total_waves]


func _on_build_pressed(type: int) -> void:
	if selected_type == type:
		# Toggle off.
		selected_type = -1
	else:
		selected_type = type
	for t in build_buttons.keys():
		var btn: Button = build_buttons[t]
		btn.set_pressed_no_signal(int(t) == selected_type)
	if battlefield:
		battlefield.set_selected_building(selected_type)


func _on_start_wave() -> void:
	GameManager.begin_wave_now()


func _on_prep_started(_secs: float, _idx: int) -> void:
	_refresh_wave()
	_refresh_economy()


func _on_wave_started(_idx: int) -> void:
	_refresh_wave()


func _on_wave_cleared(_idx: int, _reward: int) -> void:
	_refresh_wave()
	_refresh_economy()


func _on_game_won() -> void:
	_show_end("VICTORY", "You repelled all 10 waves.", Color(0.45, 0.9, 0.5))


func _on_game_lost(reason: String) -> void:
	_show_end("DEFEAT", reason, Color(0.95, 0.4, 0.4))


func _on_log_message(text: String, color: Color) -> void:
	log_label.text = text
	log_label.add_theme_color_override("font_color", color)


func _show_end(title: String, subtitle: String, color: Color) -> void:
	var end := get_tree().get_first_node_in_group("end_screen")
	if end and end.has_method("show_end"):
		end.show_end(title, subtitle, color)
