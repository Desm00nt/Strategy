# GameManager.gd (Autoload)
# High-level game flow: prep <-> wave loop, win/lose detection, spawn scheduling.
# Pure state machine that emits requests via EventBus. The Main scene + Battlefield
# own the actual nodes and call back into GameManager on world events. This keeps
# the logic unit-testable without a live scene tree.
extends Node

enum Phase { PREP, WAVE, WON, LOST }

const FIRST_PREP_TIME := 20.0
const INTERWAVE_PREP_TIME := 15.0

# A single scheduled enemy spawn. Using a typed class (not a Dictionary) keeps
# the spawn queue fully statically typed.
class Spawn:
        var time: float
        var key: String

var phase: int = Phase.PREP
var wave_index: int = 0
var total_waves: int = 0
var prep_timer: float = 0.0
var enemies_alive: int = 0
var enemies_total_this_wave: int = 0

# Spawn timeline sorted by time; consumed as we advance.
var _spawn_queue: Array[Spawn] = []
var _wave_clock: float = 0.0
var _spawns_done: bool = false

# Track whether the player HQ still stands (set by Main on HQ spawn/death).
var hq_alive: bool = true


func _ready() -> void:
        total_waves = WaveDefs.count()
        reset_run()
        EventBus.enemy_killed.connect(_on_enemy_killed)


func reset_run() -> void:
        phase = Phase.PREP
        wave_index = 0
        prep_timer = FIRST_PREP_TIME
        enemies_alive = 0
        enemies_total_this_wave = 0
        _spawn_queue.clear()
        _wave_clock = 0.0
        _spawns_done = true
        hq_alive = true
        GameStats.reset()
        EventBus.prep_started.emit(prep_timer, wave_index)


# Called every frame by Main.
func tick(delta: float) -> void:
        if phase == Phase.PREP:
                prep_timer -= delta
                if prep_timer <= 0.0:
                        prep_timer = 0.0
                        _begin_wave()
        elif phase == Phase.WAVE:
                _wave_clock += delta
                _drain_spawns()
                _check_wave_clear()


# Player can skip prep and start the wave early.
func begin_wave_now() -> void:
        if phase == Phase.PREP:
                _begin_wave()


func _begin_wave() -> void:
        phase = Phase.WAVE
        _wave_clock = 0.0
        _spawns_done = false
        _build_spawn_queue(wave_index)
        enemies_total_this_wave = _spawn_queue.size()
        enemies_alive = enemies_total_this_wave
        EventBus.wave_started.emit(wave_index)


# Build the per-wave spawn timeline from WaveDefs groups. Groups run in parallel;
# each group spaces its members by `spacing`, starting at t=0.
func _build_spawn_queue(idx: int) -> void:
        _spawn_queue.clear()
        var w: WaveDefs.Wave = WaveDefs.get_wave(idx)
        if w == null:
                _spawns_done = true
                return
        for g in w.groups:
                var grp: WaveDefs.Group = g
                for i in range(grp.count):
                        var s := Spawn.new()
                        s.time = i * grp.spacing
                        s.key = grp.key
                        _spawn_queue.append(s)
        # Sort by time so we can drain from the front.
        _spawn_queue.sort_custom(func(a: Spawn, b: Spawn) -> bool: return a.time < b.time)


func _drain_spawns() -> void:
        if _spawns_done:
                return
        while _spawn_queue.size() > 0 and _spawn_queue[0].time <= _wave_clock:
                var s: Spawn = _spawn_queue.pop_front()
                EventBus.enemy_spawn_requested.emit(s.key)
        if _spawn_queue.is_empty():
                _spawns_done = true


func _check_wave_clear() -> void:
        if _spawns_done and enemies_alive <= 0:
                _finish_wave()


func _finish_wave() -> void:
        var w: WaveDefs.Wave = WaveDefs.get_wave(wave_index)
        var reward: int = 0
        if w != null:
                reward = w.reward
        GameStats.grant(reward)
        EventBus.wave_cleared.emit(wave_index, reward)
        if wave_index >= total_waves - 1:
                phase = Phase.WON
                EventBus.game_won.emit()
        else:
                wave_index += 1
                phase = Phase.PREP
                prep_timer = INTERWAVE_PREP_TIME
                EventBus.prep_started.emit(prep_timer, wave_index)


func _on_enemy_killed(_key: String, reward: int) -> void:
        enemies_alive = max(0, enemies_alive - 1)
        GameStats.grant(reward)


# Called by Main when the player HQ is destroyed.
func report_hq_destroyed() -> void:
        hq_alive = false
        if phase != Phase.WON and phase != Phase.LOST:
                phase = Phase.LOST
                EventBus.game_lost.emit("Your Command Center was destroyed.")


# Helpers for the HUD.
func phase_name() -> String:
        match phase:
                Phase.PREP: return "PREP"
                Phase.WAVE: return "WAVE"
                Phase.WON: return "WON"
                Phase.LOST: return "LOST"
        return "?"
