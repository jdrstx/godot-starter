extends Node3D
## The sample 3D scene: a lit cube turning over a floor, under a procedural sky.
## Tab switches to the 2D scene.

const SPIN := TAU / 6.0
const OTHER_SCENE := "res://scenes/sample_2d.tscn"

@onready var cube: Node3D = $Cube


func _process(delta: float) -> void:
	cube.rotate_y(SPIN * delta)
	cube.rotate_x(SPIN * 0.5 * delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_next"):
		get_tree().change_scene_to_file(OTHER_SCENE)
