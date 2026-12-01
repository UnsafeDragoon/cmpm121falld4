## reads a level from a text file
class_name Level
extends RefCounted

const LEGEND := {
	".": "floor",
	"#": "wall",
}

const STARTS := {
	">": Vector2i.RIGHT,
	"<": Vector2i.LEFT,
	"^": Vector2i.UP,
	"v": Vector2i.DOWN,
}

const START_LENGTH := 4

var name := ""
var title := ""
var blurb := ""
var board := Board.new()
var start := Vector2i(-1, -1)
var facing := Vector2i.RIGHT
var errors: Array[String] = []


## return the names of all levels
static func catalog(folder := "res://levels") -> Array[String]:
	var names: Array[String] = []
	var dir := DirAccess.open(folder)

	if dir == null:
		return names

	for file in dir.get_files():
		if file.ends_with(".txt"):
			names.append(file.get_basename())

	names.sort()
	return names


## load one level from a file
static func load_file(path: String) -> Level:
	if not FileAccess.file_exists(path):
		var missing := Level.new()
		missing.errors.append("%s: file not found" % path)
		return missing

	return parse(FileAccess.get_file_as_string(path), path.get_file())


## turn text into a Level
static func parse(text: String, source := "level.txt") -> Level:
	var level := Level.new()
	level.name = source.get_basename()
	level.title = level.name.capitalize()

	var rows: Array[String] = []
	var row_lines: Array[int] = []
	var lines := text.split("\n")
	var map_started := false

	for i in lines.size():
		var line := lines[i].trim_suffix("\r")
		if line.is_empty():
			if map_started and _more_after(lines, i):
				level.errors.append(
					"%s:%d: blank row inside map" % [source, i + 1]
				)
			continue
		if line.begins_with("title:") or line.begins_with("blurb:"):
			if map_started:
				level.errors.append(
					"%s:%d: headers must come before map" % [source, i + 1]
				)
			elif line.begins_with("title:"):
				level.title = line.trim_prefix("title:").strip_edges()
			else:
				level.blurb = line.trim_prefix("blurb:").strip_edges()
			continue
		if not map_started and ":" in line:
			level.errors.append(
				"%s:%d: unknown header" % [source, i + 1]
			)
			continue

		map_started = true
		rows.append(line)
		row_lines.append(i + 1)

	if rows.is_empty():
		level.errors.append("%s: no map found" % source)
		return level

	var width := rows[0].length()
	level.board.size = Vector2i(width, rows.size())
	var starts := 0
	for y in rows.size():
		var row := rows[y]
	## checks for correct text in txt file
		if row.length() != width:
			level.errors.append(
				"%s:%d: row must be %d cells wide" %
				[source, row_lines[y], width]
			)

		for x in mini(row.length(), width):
			var symbol := row[x]
			var cell := Vector2i(x, y)

			if LEGEND.has(symbol):
				level.board.tiles[cell] = LEGEND[symbol]
			elif STARTS.has(symbol):
				level.board.tiles[cell] = "floor"
				level.start = cell
				level.facing = STARTS[symbol]
				starts += 1
			else:
				level.errors.append(
					"%s:%d: unknown character '%s' at column %d" %
					[source, row_lines[y], symbol, x + 1]
				)

	if starts != 1:
		level.errors.append(
			"%s: level needs exactly one start arrow" % source
		)
		return level

	## check for room behind the bus
	for i in range(1, START_LENGTH):
		var cell := level.start - level.facing * i

		if level.board.kind_at(cell) != "floor":
			level.errors.append(
				"%s: not enough room behind the bus" % source
			)
			break

	## make sure the first move is not into a wall
	if level.board.is_solid(level.start + level.facing):
		level.errors.append(
			"%s: bus starts facing a wall" % source
		)

	return level


## check for nonblank text after a blank map row.
static func _more_after(lines: PackedStringArray, pos: int) -> bool:
	for i in range(pos + 1, lines.size()):
		if not lines[i].strip_edges().is_empty():
			return true
	return false
