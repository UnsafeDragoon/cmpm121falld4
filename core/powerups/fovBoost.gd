class_name CameraBoost
extends RefCounted

const DURATION := 8.0
const ORIGINAL_FOV := 75.0
const ALT_FOV := 90.0

var remaining_time := 0.0


func buff(context: PowerupContext) -> void:
	remaining_time = DURATION
	print("what")
	context.curr_camera.fov = ALT_FOV


func debuff(context: PowerupContext) -> void:
	context.curr_camera.fov = ORIGINAL_FOV


func refresh() -> void:
	remaining_time = DURATION


func update(context: PowerupContext, delta: float) -> void:
	if remaining_time <= 0:
		return

	remaining_time -= delta

	if remaining_time <= 0:
		debuff(context)
