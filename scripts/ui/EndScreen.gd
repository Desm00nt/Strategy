# EndScreen.gd
# Full-screen victory/defeat overlay with a Restart button. Hidden until shown.
extends CanvasLayer

var _title: Label
var _subtitle: Label
var _restart: Button
var _panel: Panel


func _ready() -> void:
        add_to_group("end_screen")
        _build_ui()
        hide_end()


func _build_ui() -> void:
        var root := Control.new()
        root.set_anchors_preset(Control.PRESET_FULL_RECT)
        root.mouse_filter = Control.MOUSE_FILTER_STOP
        add_child(root)

        # Dim the world behind.
        var dim := ColorRect.new()
        dim.set_anchors_preset(Control.PRESET_FULL_RECT)
        dim.color = Color(0.04, 0.05, 0.08, 0.78)
        root.add_child(dim)

        _panel = Panel.new()
        _panel.set_anchors_preset(Control.PRESET_CENTER)
        _panel.offset_left = -240
        _panel.offset_right = 240
        _panel.offset_top = -150
        _panel.offset_bottom = 150
        var s := StyleBoxFlat.new()
        s.bg_color = Color(0.10, 0.13, 0.19, 0.97)
        s.border_width_left = 2
        s.border_width_right = 2
        s.border_width_top = 2
        s.border_width_bottom = 2
        s.border_color = Color(0.3, 0.38, 0.5)
        s.corner_radius_top_left = 10
        s.corner_radius_top_right = 10
        s.corner_radius_bottom_left = 10
        s.corner_radius_bottom_right = 10
        _panel.add_theme_stylebox_override("panel", s)
        root.add_child(_panel)

        var vbox := VBoxContainer.new()
        vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
        vbox.offset_left = 24
        vbox.offset_right = -24
        vbox.offset_top = 24
        vbox.offset_bottom = -24
        vbox.alignment = BoxContainer.ALIGNMENT_CENTER
        vbox.add_theme_constant_override("separation", 18)
        _panel.add_child(vbox)

        _title = Label.new()
        _title.text = ""
        _title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _title.add_theme_font_size_override("font_size", 44)
        vbox.add_child(_title)

        _subtitle = Label.new()
        _subtitle.text = ""
        _subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        _subtitle.add_theme_font_size_override("font_size", 16)
        _subtitle.add_theme_color_override("font_color", Color(0.75, 0.82, 0.92))
        vbox.add_child(_subtitle)

        _restart = Button.new()
        _restart.text = "Restart"
        _restart.custom_minimum_size = Vector2(160, 44)
        _restart.add_theme_font_size_override("font_size", 18)
        _restart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
        _restart.pressed.connect(_on_restart)
        vbox.add_child(_restart)


func show_end(title: String, subtitle: String, color: Color) -> void:
        _title.text = title
        _title.add_theme_color_override("font_color", color)
        _subtitle.text = subtitle
        visible = true


func hide_end() -> void:
        visible = false


func _on_restart() -> void:
        # Reload the current scene to start a fresh run.
        get_tree().reload_current_scene()
