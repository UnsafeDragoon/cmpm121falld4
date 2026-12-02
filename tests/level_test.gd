extends "res://tests/test_case.gd"


## Every text file should load without errors.
func test_every_level_loads() -> void:
	var names := Level.catalog()

	assert_true(names.size() >= 3)

	for name in names:
		var level := Level.load_file("res://levels/%s.txt" % name)
		assert_eq(level.errors, [])


## Every level must have a safe starting position. Counts for testing if level is playable.
func test_every_level_has_clear_start() -> void:
	for name in Level.catalog():
		var level := Level.load_file("res://levels/%s.txt" % name)

		if not level.errors.is_empty():
			continue

		assert_true(not level.board.is_solid(level.start))
		assert_true(not level.board.is_solid(level.start + level.facing))

		for i in range(1, Level.START_LENGTH):
			var behind := level.start - level.facing * i
			assert_eq(level.board.kind_at(behind), "floor")


## Invalid maps should be rejected.
func test_parser_rejects_wrong_row_width() -> void:
	var text := "title: Broken\n\n#####\n#>..#\n####\n"
	var level := Level.parse(text, "broken.txt")

	assert_true(not level.errors.is_empty())
