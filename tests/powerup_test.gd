extends "res://tests/test_case.gd"


func test_speed_boost() -> void:
	var session := Session.new(Vector2i(10, 10))
	var context := PowerupContext.new(session, Camera3D.new())
	var powerup := SpeedBoost.new()

	powerup.buff(context)
	assert_eq(powerup.remaining_time, SpeedBoost.DURATION)
	assert_almost_eq(session.tick_interval, 0.05)

	powerup.update(context, 1.0)
	powerup.refresh()
	assert_eq(powerup.remaining_time, SpeedBoost.DURATION)

	powerup.update(context, SpeedBoost.DURATION)
	assert_almost_eq(session.tick_interval, Session.BASE_TICK_SECONDS)

	context.cleanup()


func test_slow_time() -> void:
	var session := Session.new(Vector2i(10, 10))
	var context := PowerupContext.new(session, Camera3D.new())
	var powerup := SlowTime.new()

	powerup.buff(context)
	assert_eq(powerup.remaining_time, SlowTime.DURATION)
	assert_almost_eq(session.tick_interval, 0.2)

	powerup.update(context, 1.0)
	powerup.refresh()
	assert_eq(powerup.remaining_time, SlowTime.DURATION)

	powerup.update(context, SlowTime.DURATION)
	assert_almost_eq(session.tick_interval, Session.BASE_TICK_SECONDS)

	context.cleanup()


func test_camera_boost() -> void:
	var session := Session.new(Vector2i(10, 10))
	var camera := Camera3D.new()
	var context := PowerupContext.new(session, camera)
	var powerup := CameraBoost.new()

	var original_fov := camera.fov

	powerup.buff(context)
	assert_eq(powerup.remaining_time, CameraBoost.DURATION)
	assert_almost_eq(camera.fov, CameraBoost.ALT_FOV)

	powerup.update(context, 2.0)
	powerup.refresh()
	assert_eq(powerup.remaining_time, CameraBoost.DURATION)

	powerup.update(context, CameraBoost.DURATION)
	assert_almost_eq(camera.fov, original_fov)

	context.cleanup()
	camera.free()
