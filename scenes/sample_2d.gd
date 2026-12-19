extends Node2D
## The sample 2D scene: a square the arrow keys move, and a star that turns on its own.
## Tab switches to the 3D scene.

const SPEED := 320.0
const SPIN := TAU / 4.0
const OTHER_SCENE := "res://scenes/sample_3d.tscn"

@onready var player: Node2D = $Player
@onready var spinner: Node2D = $Spinner


func _process(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	player.position = (player.position + direction * SPEED * delta).clamp(Vector2.ZERO, get_viewport_rect().size)
	spinner.rotation += SPIN * delta


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_next"):
		get_tree().change_scene_to_file(OTHER_SCENE)
