## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (passenger, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

enum PowerupType { SPEED, SLOW, CAMERA }

const BASE_TICK_SECONDS := 0.1

var board: Board
var dragon: Dragon

var passenger: Vector2i = Vector2i(-1, -1)
var score := 0
var rng := RandomNumberGenerator.new()

var powerup_context: PowerupContext

var powerup_type := -1

var powerup_pos: Vector2i = Vector2i(-1, -1)
var selected_powerup: RefCounted

var tick_interval := BASE_TICK_SECONDS
var active_powerups: Array[RefCounted] = []

var started := false
var game_over := false


func _init(grid_size: Vector2i, level: Level = null) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)

	if level != null:
		board = level.board

		# set the buses starting direction
		dragon.heading = level.facing

		# put the head on the arrow and the body behind it
		dragon.body.clear()
		for i in Level.START_LENGTH:
			dragon.body.append(level.start - level.facing * i)

	rng.seed = 121
	spawn_passenger()
	spawn_powerup()


func spawn_passenger() -> void:
	var free_cells: Array[Vector2i] = []

	for cell in board.tiles:
		if not board.is_solid(cell) and cell not in dragon.body and cell != powerup_pos:
			free_cells.append(cell)

	if free_cells.is_empty():  #No free space to put passenger
		passenger = Vector2i(-1, -1)
		return

	passenger = free_cells[rng.randi_range(0, free_cells.size() - 1)]


func spawn_powerup() -> void:
	var free_cells: Array[Vector2i] = []

	for cell in board.tiles:
		if not board.is_solid(cell) and cell not in dragon.body and cell != passenger:
			free_cells.append(cell)

	if free_cells.is_empty():
		powerup_pos = Vector2i(-1, -1)
		powerup_type = -1
		return

	powerup_pos = free_cells[rng.randi_range(0, free_cells.size() - 1)]

	powerup_type = rng.randi_range(0, 2)

	# Add new powerup types here and in enum
	match powerup_type:
		PowerupType.SPEED:
			selected_powerup = SpeedBoost.new()
		PowerupType.SLOW:
			selected_powerup = SlowTime.new()
		PowerupType.CAMERA:
			selected_powerup = CameraBoost.new()


func activate_powerup(powerup: RefCounted) -> void:
	for active in active_powerups:
		if active.get_script() == powerup.get_script():
			active.refresh()
			return
	active_powerups.append(powerup)
	powerup.buff(powerup_context)


func update_powerups(delta: float) -> void:
	for powerup in active_powerups.duplicate():
		powerup.update(powerup_context, delta)

		if powerup.remaining_time <= 0:
			active_powerups.erase(powerup)


func clear_powerups() -> void:
	for powerup in active_powerups:
		powerup.debuff(powerup_context)
	active_powerups.clear()

	powerup_pos = Vector2i(-1, -1)
	powerup_type = -1
	selected_powerup = null


## One step of the rules. TODO for D4: passenger, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if not started or game_over:
		return

	var old_body := dragon.body.duplicate()
	var old_tail: Vector2i = dragon.body.back()
	dragon.tick()

	var head: Vector2i = dragon.body[0]

	if board.is_solid(head) or head in dragon.body.slice(1):
		game_over = true
		dragon.body = old_body
		clear_powerups()
		return

	if head == passenger:
		dragon.body.append(old_tail)
		score += 1
		spawn_passenger()

	if head == powerup_pos and selected_powerup != null:
		dragon.body.append(old_tail)
		activate_powerup(selected_powerup)

		powerup_pos = Vector2i(-1, -1)
		powerup_type = -1
		selected_powerup = null

		spawn_powerup()
