extends GdUnitTestSuite
## The 3D scene's behaviour, run headless. What it draws is the frame check's, not these tests'.

const SCENE := "res://scenes/sample_3d.tscn"


func test_the_cube_turns_without_input() -> void:
	var runner := scene_runner(SCENE)
	var cube: Node3D = runner.find_child("Cube")
	var start := cube.transform.basis

	await runner.simulate_frames(10, 16)

	assert_bool(cube.transform.basis.is_equal_approx(start)).is_false()
	assert_vector(cube.position).is_equal(Vector3(0, 1, 0))


func test_the_camera_looks_at_the_cube() -> void:
	var runner := scene_runner(SCENE)
	var camera: Camera3D = runner.find_child("Camera3D")
	var cube: Node3D = runner.find_child("Cube")

	await runner.simulate_frames(1)

	assert_bool(camera.is_current()).is_true()
	assert_float(-camera.global_basis.z.y).is_less(0.0)
	assert_bool(camera.is_position_in_frustum(cube.global_position)).is_true()
