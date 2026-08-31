extends "res://tests/TestBase.gd"

func test_wave_count() -> void:
	eq(WaveDefs.count(), 10, "10 waves")

func test_each_wave_has_enemies() -> void:
	for i in range(WaveDefs.count()):
		gt(WaveDefs.wave_enemy_count(i), 0, "wave %d has enemies" % i)

func test_difficulty_escalates() -> void:
	# Total enemies should generally grow; first wave small, last wave big.
	var first := WaveDefs.wave_enemy_count(0)
	var last := WaveDefs.wave_enemy_count(WaveDefs.count() - 1)
	gt(last, first, "last wave > first wave")
	gte(first, 1, "first wave >= 1")

func test_spawn_duration_positive() -> void:
	for i in range(WaveDefs.count()):
		gte(WaveDefs.wave_spawn_duration(i), 0.0, "wave %d duration >= 0" % i)

func test_reward_grows() -> void:
	var r0 := WaveDefs.get_wave(0).reward
	var r_last := WaveDefs.get_wave(WaveDefs.count() - 1).reward
	gt(r_last, r0, "last reward > first reward")

func test_get_wave_out_of_range() -> void:
	eq(WaveDefs.get_wave(-1), null, "negative index -> null")
	eq(WaveDefs.get_wave(999), null, "huge index -> null")

func test_wave_zero_is_grunt_only() -> void:
	# Wave 0 is the gentle intro: only grunts.
	var w := WaveDefs.get_wave(0)
	for g in w.groups:
		var grp: WaveDefs.Group = g
		eq(grp.key, "grunt", "wave 0 group key")
