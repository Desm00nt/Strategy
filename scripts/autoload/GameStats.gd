# GameStats.gd (Autoload)
# Economy state: credits + energy budget. Pure logic + signals -> unit-testable.
extends Node

signal changed

var credits: int = 200
var energy_used: int = 0
var energy_cap: int = 10  # baseline power budget

const STARTING_CREDITS := 200
const STARTING_ENERGY_CAP := 10


func reset() -> void:
	credits = STARTING_CREDITS
	energy_used = 0
	energy_cap = STARTING_ENERGY_CAP
	_emit_all()


func can_afford(amount: int) -> bool:
	return credits >= amount


func spend(amount: int) -> bool:
	if credits < amount:
		return false
	credits -= amount
	EventBus.credits_changed.emit(credits)
	changed.emit()
	return true


func grant(amount: int) -> void:
	credits += amount
	EventBus.credits_changed.emit(credits)
	changed.emit()


# Energy: each building either consumes (use>0) or produces (produce>0).
func add_building(produce: int, use: int) -> void:
	energy_cap += produce
	energy_used += use
	EventBus.energy_changed.emit(energy_used, energy_cap)
	changed.emit()


func remove_building(produce: int, use: int) -> void:
	energy_cap -= produce
	energy_used = max(0, energy_used - use)
	EventBus.energy_changed.emit(energy_used, energy_cap)
	changed.emit()


# Available energy = cap - used. Buildings can't be placed if this is negative.
func energy_available() -> int:
	return energy_cap - energy_used


func _emit_all() -> void:
	EventBus.credits_changed.emit(credits)
	EventBus.energy_changed.emit(energy_used, energy_cap)
	changed.emit()
