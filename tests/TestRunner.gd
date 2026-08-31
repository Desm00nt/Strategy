# TestRunner.gd
# Runs all test_* scripts and exits with code 0 (all pass) or 1 (any fail).
# Invoked as a scene: `godot --headless --path . res://tests/TestRunner.tscn`
extends Node

var _passed: int = 0
var _failed: int = 0
var _failures: Array = []

const TEST_FILES: Array = [
	"res://tests/test_iso_coords.gd",
	"res://tests/test_building_defs.gd",
	"res://tests/test_waves.gd",
	"res://tests/test_game_stats.gd",
	"res://tests/test_game_manager.gd",
]


func _ready() -> void:
	print("=== Iron Frontier test suite ===")
	for f in TEST_FILES:
		var script: GDScript = load(f)
		if script == null:
			print("ERROR: cannot load ", f)
			_failed += 1
			continue
		var inst: TestBase = script.new()
		inst.runner = self
		inst.run_all()
	_print_summary()
	# Slight delay so output flushes before quit on some CI runners.
	await get_tree().create_timer(0.05).timeout
	get_tree().quit(1 if _failed > 0 else 0)


func begin_test(label: String) -> void:
	print("[run] %s" % label)


func end_test(_label: String) -> void:
	pass


func passed() -> void:
	_passed += 1


func failed(where: String, msg: String) -> void:
	_failed += 1
	_failures.append([where, msg])
	print("  FAIL %s: %s" % [where, msg])


func _print_summary() -> void:
	print("\n=== Results ===")
	print("Passed: %d" % _passed)
	print("Failed: %d" % _failed)
	for f in _failures:
		print("  FAIL %s: %s" % [f[0], f[1]])
	print("=== exit code: %d ===" % (1 if _failed > 0 else 0))
