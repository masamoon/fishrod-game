extends SceneTree

var failures: Array[String] = []


func _init() -> void:
	call_deferred("run")


func run() -> void:
	var scene = load("res://Main.tscn").instantiate()
	root.add_child(scene)
	await process_frame

	var main_platforms: Array[Dictionary] = [
		{"name": "start quay", "rect": Rect2(0, 704, 544, 96)},
		{"name": "first crates", "rect": Rect2(620, 660, 352, 140)},
		{"name": "lower pier", "rect": Rect2(1056, 592, 320, 208)},
		{"name": "middle crates", "rect": Rect2(1464, 652, 352, 148)},
		{"name": "key pier", "rect": Rect2(1904, 588, 352, 212)},
		{"name": "last crates", "rect": Rect2(2328, 660, 352, 140)},
		{"name": "exit quay", "rect": Rect2(2740, 704, 460, 96)},
	]
	var route_rings: Array[Vector2] = [
		Vector2(550, 542),
		Vector2(880, 372),
		Vector2(1248, 332),
		Vector2(1650, 402),
		Vector2(2070, 366),
		Vector2(2488, 438),
		Vector2(2820, 570),
	]

	for i in range(main_platforms.size() - 1):
		var current: Rect2 = main_platforms[i]["rect"]
		var next: Rect2 = main_platforms[i + 1]["rect"]
		var gap := next.position.x - (current.position.x + current.size.x)
		check(gap <= 96.0, "%s to %s has an opening wider than the tuned jump/swing approach" % [main_platforms[i]["name"], main_platforms[i + 1]["name"]])

	for i in range(route_rings.size()):
		var platform: Rect2 = main_platforms[min(i, main_platforms.size() - 2)]["rect"]
		var launch := Vector2(platform.position.x + platform.size.x - 42.0, platform.position.y - 20.0)
		var distance := launch.distance_to(route_rings[i])
		check(distance <= scene.MAX_ROPE_LENGTH - 20.0, "ring %d is outside comfortable cast range" % (i + 1))

	for i in range(route_rings.size() - 1):
		var gap := route_rings[i].distance_to(route_rings[i + 1])
		check(gap <= scene.MAX_ROPE_LENGTH + 90.0, "ring %d to ring %d asks for too much line and swing carry" % [i + 1, i + 2])

	scene.player_pos = Vector2(500, 690)
	scene.rod_state = scene.RodState.FLYING
	scene.rod_tip = Vector2(590, 820)
	scene.rope_points.clear()
	scene.rope_points.append(scene.rod_tip)
	scene.update_rope_wraps()
	check(scene.rope_points.size() > 1, "pit-shot rope did not create a bend point")
	check(rope_path_is_clear(scene), "pit-shot rope still has a segment passing through terrain")

	if failures.is_empty():
		print("ROUTE OK: level spacing, cast ranges, swing chain, and pit-line collision validated")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func rope_path_is_clear(scene) -> bool:
	var path: Array[Vector2] = scene.get_rope_path_from_hand()
	for i in range(path.size() - 1):
		var hit: Dictionary = scene.find_rope_surface_hit(path[i], path[i + 1])
		if not hit.is_empty():
			return false
	return true


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
