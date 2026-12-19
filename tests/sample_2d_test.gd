extends GdUnitTestSuite
## The 2D scene's behaviour, run headless: what moves, and what keeps it on screen.

const SCENE := "res://scenes/sample_2d.tscn"


func test_the_arrow_keys_move_the_player() -> void:
	var runner := scene_runner(SCENE)
	var player: Node2D = runner.find_child("Player")
	var start := player.position

	runner.simulate_action_press("ui_right")
	await runner.simulate_frames(10, 16)
	runner.simulate_action_release("ui_right")

	assert_float(player.position.x).is_greater(start.x)
	assert_float(player.position.y).is_equal_approx(start.y, 0.001)


func test_the_player_stays_inside_the_view() -> void:
	var runner := scene_runner(SCENE)
	var player: Node2D = runner.find_child("Player")

	runner.simulate_action_press("ui_left")
	await runner.simulate_frames(120, 16)
	runner.simulate_action_release("ui_left")

	assert_float(player.position.x).is_equal(0.0)


func test_the_star_turns_without_input() -> void:
	var runner := scene_runner(SCENE)
	var spinner: Node2D = runner.find_child("Spinner")
	var start := spinner.rotation

	await runner.simulate_frames(10, 16)

	assert_float(spinner.rotation).is_greater(start)
