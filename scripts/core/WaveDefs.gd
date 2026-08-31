# WaveDefs.gd
# Defines the enemy waves. Pure data -> unit-testable.
# Each wave is a list of {key, count, spacing} spawn groups.
class_name WaveDefs
extends RefCounted

class Group:
        var key: String
        var count: int
        var spacing: float  # seconds between spawns within a group

class Wave:
        var index: int
        var groups: Array[Group] = []  # typed -> iteration is statically typed
        var reward: int = 0            # credits granted on clearing the wave

static var _waves: Array[Wave] = []
static var _initialized: bool = false

static func _init_waves() -> void:
        if _initialized:
                return
        _initialized = true
        # A gently escalating 10-wave campaign.
        _add(0, [["grunt", 3, 1.2]], 20)
        _add(1, [["grunt", 5, 1.0]], 25)
        _add(2, [["grunt", 4, 0.9], ["runner", 3, 0.7]], 30)
        _add(3, [["grunt", 6, 0.9], ["bruiser", 1, 1.5]], 35)
        _add(4, [["runner", 8, 0.5]], 40)
        _add(5, [["grunt", 8, 0.8], ["bruiser", 2, 1.2]], 45)
        _add(6, [["runner", 6, 0.6], ["bruiser", 3, 1.0]], 50)
        _add(7, [["grunt", 10, 0.7], ["runner", 6, 0.5]], 55)
        _add(8, [["bruiser", 5, 1.0], ["grunt", 8, 0.7]], 60)
        _add(9, [["grunt", 12, 0.6], ["runner", 8, 0.45], ["bruiser", 6, 0.9]], 100)

static func _add(idx: int, groups: Array, reward: int) -> void:
        var w := Wave.new()
        w.index = idx
        w.reward = reward
        for g in groups:
                var grp := Group.new()
                grp.key = g[0]; grp.count = g[1]; grp.spacing = g[2]
                w.groups.append(grp)
        w.index = idx
        _waves.append(w)

static func get_wave(index: int) -> Wave:
        _init_waves()
        if index < 0 or index >= _waves.size():
                return null
        return _waves[index]

static func count() -> int:
        _init_waves()
        return _waves.size()

# Total number of enemies in a wave (sum of group counts).
static func wave_enemy_count(index: int) -> int:
        var w := get_wave(index)
        if w == null:
                return 0
        var total := 0
        for g in w.groups:
                total += g.count
        return total

# Duration (seconds) of a wave's spawn stream (used for pacing / tests).
static func wave_spawn_duration(index: int) -> float:
        var w := get_wave(index)
        if w == null:
                return 0.0
        var longest := 0.0
        for g in w.groups:
                var dur := (g.count - 1) * g.spacing
                if dur > longest:
                        longest = dur
        return longest
