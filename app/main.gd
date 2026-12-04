## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(48, 48)  # your call: bigger grids make the dragon feel finer
const CAMERA_OFFSET := Vector3(0, 11, 7.5)

const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var passenger_mesh := MeshInstance3D.new()
var powerup_mesh := MeshInstance3D.new()
var score_label := Label.new()
var powerup_label := RichTextLabel.new()
var stage: Stage
var level_names: Array[String] = []
var level_select := OptionButton.new()
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	add_child(camera)

	passenger_mesh.mesh = meshes["passenger"]
	add_child(passenger_mesh)

	# Score display.
	powerup_mesh.mesh = meshes["speedBoost"]
	add_child(powerup_mesh)

	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(score_label)
	score_label.position = Vector2(20, 20)
	score_label.add_theme_font_size_override("font_size", 28)
	score_label.add_theme_color_override("font_color", Color("#fbff00"))

	# Level selection dropdown.
	hud.add_child(level_select)
	level_select.position = Vector2(20, 60)
	level_select.custom_minimum_size = Vector2(220, 32)

	# Find every level automatically.
	level_names = Level.catalog()

	for name in level_names:
		var level := Level.load_file("res://levels/%s.txt" % name)
		level_select.add_item(level.title)

	level_select.item_selected.connect(_on_level_selected)

	if not level_names.is_empty():
		level_select.select(0)
		_load_level(level_names[0])
	else:
		score_label.text = "No levels found!"

	hud.add_child(powerup_label)
	powerup_label.position = Vector2(20, 80)
	powerup_label.custom_minimum_size = Vector2(300, 120)
	powerup_label.bbcode_enabled = true
	powerup_label.text = """
	[b]Powerup Abilities:[/b]
		[color=#ffd900]- Yellow: Speed up for 2 seconds[/color]
		[color=#00a6ff]- Blue: Slow down for 5 seconds[/color]
		[color=#f760b6]- Pink: Increase FOV for 8 seconds[/color]
	"""


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	#allows player to restart after pressing r
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R and session.game_over:
			_load_level(level_names[level_select.selected])
			return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_P:
			session.activate_powerup(SlowTime.new())

	if session.game_over:
		return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.dragon.turn(DIRECTIONS[action])
			session.started = true


func _process(delta: float) -> void:
	session.update_powerups(delta)
	_clock += delta
	while _clock >= session.tick_interval:
		_clock -= session.tick_interval
		session.tick()
		_draw_dragon()
		_draw_passenger()
		_draw_powerup()
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	if stage != null:
		remove_child(stage)
		stage.queue_free()

	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _draw_passenger() -> void:
	passenger_mesh.visible = session.passenger != Vector2i(-1, -1)

	if passenger_mesh.visible:
		passenger_mesh.position = _center(session.passenger)

	if session.game_over:
		score_label.text = "Game Over! Score: %d | Press R to restart" % session.score
	elif not session.started:
		score_label.text = "Press an arrow key to start"
	else:
		score_label.text = "Score: %d" % session.score


func _draw_powerup() -> void:
	if session.powerup_pos == Vector2i(-1, -1):
		powerup_mesh.visible = false
		return

	powerup_mesh.visible = true
	powerup_mesh.position = _center(session.powerup_pos)

	match session.powerup_type:
		Session.PowerupType.SPEED:
			powerup_mesh.mesh = meshes["speedBoost"]
		Session.PowerupType.SLOW:
			powerup_mesh.mesh = meshes["slowTime"]
		Session.PowerupType.CAMERA:
			powerup_mesh.mesh = meshes["fovBoost"]


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


## called when the player chooses a level
func _on_level_selected(index: int) -> void:
	_load_level(level_names[index])


func _exit_tree() -> void:
	if session != null and session.powerup_context != null:
		session.powerup_context.cleanup()
		session.powerup_context = null


## start a fresh game using a text file level
func _load_level(level_name: String) -> void:
	if session.powerup_context != null:
		session.powerup_context.cleanup()
		session.powerup_context = null

	var level := Level.load_file("res://levels/%s.txt" % level_name)

	# dont start a broken level
	if not level.errors.is_empty():
		score_label.text = "\n".join(level.errors)
		push_error("\n".join(level.errors))
		return

	session = Session.new(level.board.size, level)

	## rebuild the visible map
	_build_stage()

	session.powerup_context = PowerupContext.new(session, camera)

	# put the camera over the new starting position
	camera.position = (_center(session.dragon.body[0]) + CAMERA_OFFSET)

	_clock = 0.0
	_draw_dragon()
	_draw_passenger()
	_draw_powerup()
