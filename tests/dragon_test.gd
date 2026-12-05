extends "res://tests/test_case.gd"


func test_moves_one_cell_per_tick() -> void:
	var bus := Bus.new(Vector2i(10, 10), 3)
	bus.tick()
	assert_eq(bus.body, [Vector2i(6, 5), Vector2i(5, 5), Vector2i(4, 5)])


func test_reversing_into_the_neck_is_ignored() -> void:
	var bus := Bus.new(Vector2i(10, 10))
	bus.turn(Vector2i.LEFT)
	bus.tick()
	assert_eq(bus.heading, Vector2i.RIGHT)


func test_two_quick_turns_apply_on_successive_ticks() -> void:
	var bus := Bus.new(Vector2i(10, 10))
	bus.turn(Vector2i.UP)
	bus.turn(Vector2i.LEFT)
	bus.tick()
	assert_eq(bus.heading, Vector2i.UP)
	bus.tick()
	assert_eq(bus.heading, Vector2i.LEFT)
