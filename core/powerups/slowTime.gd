class_name SlowTime
extends RefCounted

const DURATION = 5
const SPEED = .5
var remaining_time = 0.0


func buff(context: PowerupContext) -> void:
	remaining_time = DURATION
	context.curr_session.tick_interval /= SPEED


func debuff(context: PowerupContext) -> void:
	context.curr_session.tick_interval = context.curr_session.BASE_TICK_SECONDS


func refresh() -> void:
	remaining_time = DURATION


func update(context: PowerupContext, delta: float) -> void:
	if remaining_time <= 0:
		return

	remaining_time -= delta

	if remaining_time <= 0:
		debuff(context)
