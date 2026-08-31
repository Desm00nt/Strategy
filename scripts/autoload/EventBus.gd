# EventBus.gd (Autoload)
# A global signal hub. UI and game systems talk through it to stay decoupled.
extends Node

# Economy
signal credits_changed(amount: int)
signal energy_changed(used: int, cap: int)

# Waves / game flow
signal prep_started(seconds_left: float, wave_index: int)
signal wave_started(wave_index: int)
signal wave_cleared(wave_index: int, reward: int)
signal game_won()
signal game_lost(reason: String)

# Spawning / world events (logic -> view). Battlefield listens & creates nodes.
signal enemy_spawn_requested(key: String)
signal soldier_spawn_requested(building_id: int)

# Building / unit events
signal building_built(key: String, cell: Vector2i)
signal building_removed(cell: Vector2i)
signal enemy_killed(key: String, reward: int)
signal unit_killed(key: String)

# HUD messages
signal log_message(text: String, color: Color)
