class_name PowerupContext
extends RefCounted

var curr_session: Session
var curr_camera: Camera3D


func _init(game_session: Session, game_camera: Camera3D) -> void:
	curr_session = game_session
	curr_camera = game_camera


func cleanup() -> void:
	curr_session = null
	curr_camera = null
