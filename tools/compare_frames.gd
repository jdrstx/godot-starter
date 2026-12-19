extends SceneTree
## Compares recorded frames with golden frames, for tools/frames.sh. Arguments, after `--`: the channel tolerance (out
## of 255), the pixel tolerance (a fraction of the frame), then pairs of a golden frame and a recorded one.
## A pixel has changed when any of its channels differs by more than the channel tolerance, and a frame fails when
## more than the pixel tolerance of its pixels have changed. For a frame that fails, an image of the changed pixels is
## written beside the recorded one, as <frame>.diff.png.


func _init() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() < 4 or arguments.size() % 2 != 0:
		printerr("compare_frames: arguments are <channel tolerance> <pixel tolerance> (<golden> <recorded>)...")
		quit(2)
		return
	var channel_tolerance := float(arguments[0]) / 255.0
	var pixel_tolerance := float(arguments[1])
	var failed := false
	for i in range(2, arguments.size(), 2):
		if not _compare(arguments[i], arguments[i + 1], channel_tolerance, pixel_tolerance):
			failed = true
	quit(1 if failed else 0)


func _compare(golden_path: String, recorded_path: String, channel_tolerance: float, pixel_tolerance: float) -> bool:
	var name := recorded_path.get_base_dir().get_file() + "/" + recorded_path.get_file()
	var golden := Image.load_from_file(golden_path)
	var recorded := Image.load_from_file(recorded_path)
	if golden == null:
		printerr("frames: %s has no golden frame at %s" % [name, golden_path])
		return false
	if recorded == null:
		printerr("frames: %s was not recorded" % name)
		return false
	if golden.get_size() != recorded.get_size():
		printerr("frames: %s is %s and its golden frame %s" % [name, recorded.get_size(), golden.get_size()])
		return false
	golden.convert(Image.FORMAT_RGB8)
	recorded.convert(Image.FORMAT_RGB8)

	var size := golden.get_size()
	var diff := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	var changed := 0
	var largest := 0.0
	for y in size.y:
		for x in size.x:
			var a := golden.get_pixel(x, y)
			var b := recorded.get_pixel(x, y)
			var delta := maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))
			largest = maxf(largest, delta)
			if delta > channel_tolerance:
				changed += 1
				diff.set_pixel(x, y, Color(1, 0, 1))
			else:
				diff.set_pixel(x, y, b.darkened(0.7))

	var fraction := float(changed) / float(size.x * size.y)
	var passed := fraction <= pixel_tolerance
	print("frames: %s %s: %.3f%% of pixels changed (allowed %.3f%%), largest channel difference %d" % [
		name, "passed" if passed else "FAILED", fraction * 100.0, pixel_tolerance * 100.0, roundi(largest * 255.0)])
	if not passed:
		var diff_path := recorded_path.get_basename() + ".diff.png"
		diff.save_png(diff_path)
		print("frames: where %s differs: %s" % [name, diff_path])
	return passed
