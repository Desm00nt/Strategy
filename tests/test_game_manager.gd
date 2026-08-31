extends "res://tests/TestBase.gd"

func _before() -> void:
	GameManager.reset_run()


func test_initial_state() -> void:
	_before()
	eq(GameManager.phase, GameManager.Phase.PREP, "starts in PREP")
	eq(GameManager.wave_index, 0, "wave 0")
	eq(GameManager.total_waves, 10, "10 total waves")
	ok(GameManager.hq_alive, "hq alive at start")
	gte(GameManager.prep_timer, 0.0, "prep timer set")


func test_prep_counts_down() -> void:
	_before()
	var t0: float = GameManager.prep_timer
	GameManager.tick(1.0)
	eq(GameManager.prep_timer, t0 - 1.0, "prep timer decreased by 1s")
	eq(GameManager.phase, GameManager.Phase.PREP, "still prep")


func test_prep_auto_starts_wave() -> void:
	_before()
	GameManager.tick(GameManager.FIRST_PREP_TIME + 1.0)
	eq(GameManager.phase, GameManager.Phase.WAVE, "wave started after prep")
	eq(GameManager.wave_index, 0, "still wave 0")
	gte(GameManager.enemies_total_this_wave, 1, "wave has enemies queued")


func test_begin_wave_now() -> void:
	_before()
	GameManager.begin_wave_now()
	eq(GameManager.phase, GameManager.Phase.WAVE, "force start wave")
	gte(GameManager.enemies_total_this_wave, 1, "enemies queued")


func test_wave_clear_advances_to_next() -> void:
	_before()
	GameManager.begin_wave_now()
	var dur: float = WaveDefs.wave_spawn_duration(0) + 1.0
	GameManager.tick(dur)
	var total: int = GameManager.enemies_total_this_wave
	for i in range(total):
		EventBus.enemy_killed.emit("grunt", 0)
	# Wave-clear check runs inside tick(), so nudge once more.
	GameManager.tick(0.001)
	eq(GameManager.phase, GameManager.Phase.PREP, "back to prep after clear")
	eq(GameManager.wave_index, 1, "advanced to wave 1")


func test_last_wave_grants_victory() -> void:
	_before()
	GameManager.wave_index = GameManager.total_waves - 1
	GameManager.begin_wave_now()
	var last: int = GameManager.total_waves - 1
	GameManager.tick(WaveDefs.wave_spawn_duration(last) + 1.0)
	for i in range(GameManager.enemies_total_this_wave):
		EventBus.enemy_killed.emit("grunt", 0)
	GameManager.tick(0.001)
	eq(GameManager.phase, GameManager.Phase.WON, "win after last wave cleared")


func test_hq_destroy_ends_in_loss() -> void:
	_before()
	GameManager.report_hq_destroyed()
	eq(GameManager.phase, GameManager.Phase.LOST, "hq destroyed -> lost")
	ok(not GameManager.hq_alive, "hq flag false")


func test_kill_grants_reward() -> void:
	_before()
	GameManager.begin_wave_now()
	var start: int = GameStats.credits
	# Each kill grants the per-unit reward (6 for grunt).
	EventBus.enemy_killed.emit("grunt", 6)
	eq(GameStats.credits, start + 6, "reward credited on kill")
	# And enemies_alive must not go negative.
	gte(GameManager.enemies_alive, 0, "enemies_alive >= 0")
