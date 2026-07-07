extends SceneTree

var failures: Array[String] = []


func _init() -> void:
	call_deferred("run")


func run() -> void:
	var scene = load("res://Main.tscn").instantiate()
	root.add_child(scene)
	await process_frame

	check(scene.solid_rects.size() >= 10, "level collision was not created")
	check(scene.ladder_rects.size() >= 3, "ladders were not created")
	check(scene.conveyor_rects.size() >= 3, "conveyors were not created")
	check(scene.hook_points.size() >= 6, "hook rings were not created")
	check(scene.enemies.size() >= 4, "enemy roster was not created")
	for enemy in scene.enemies:
		check(enemy["kind"] == "crab", "flying enemy remained in the level")
	check(scene.key_sprite != null, "key sprite was not created")
	check(scene.door_sprite != null, "door sprite was not created")

	var ring_hit: Dictionary = scene.trace_hook(Vector2(550, 542), Vector2(550, 542))
	check(not ring_hit.is_empty() and ring_hit["type"] == "hook", "hook trace missed the first hook ring")
	check(scene.get_aim_from_inputs(0.0, false, true) == Vector2.DOWN, "downward hook aim is missing")
	check(scene.get_aim_from_inputs(1.0, true, false) == Vector2(1, -1), "diagonal hook aim is missing")

	scene.player_pos = Vector2(700, 500)
	scene.player_vel = Vector2(90, -120)
	scene.on_ground = false
	scene.facing = 1
	scene.try_cast()
	check(scene.rod_state == scene.RodState.FLYING, "airborne rod cast failed")
	check(scene.rod_velocity.y == 0.0, "default hook cast should shoot straight ahead")
	check(scene.HOOK_GRAVITY >= 700.0, "hook gravity was not restored from the floaty version")
	scene.rod_tip = scene.get_hand_pos() + Vector2(scene.MAX_ROPE_LENGTH + 48.0, -10.0)
	scene.rod_velocity = Vector2(180, -40)
	scene.hook_air_time = 0.2
	scene.update_rod_motion(1.0 / 60.0)
	check(scene.rod_state == scene.RodState.FLYING, "flying hook incorrectly returned at max line length")
	scene.release_rod()

	scene.player_pos = Vector2(180, 640)
	scene.player_vel = Vector2(-160, 0)
	scene.attach_rod(Vector2(250, 590))
	scene.rope_points.clear()
	scene.rope_points.append(scene.rod_anchor)
	scene.rod_length = 60.0
	scene.rod_length = maxf(scene.get_fixed_rope_length() + scene.MIN_ROPE_LENGTH, scene.rod_length - scene.REEL_SPEED)
	check(scene.rod_length <= scene.MIN_ROPE_LENGTH + 0.01, "line cannot reel fully in")
	scene.rod_length = 60.0
	scene.update_reel_input(false, true, 0.25)
	check(scene.rod_length > 60.0, "down does not rappel/let line out")
	scene.update_reel_input(true, false, 0.25)
	check(scene.rod_length <= 60.0 + 0.01, "up does not reel line in")
	scene.rod_length = 60.0
	var before_speed_toward_anchor: float = scene.player_vel.dot((scene.rod_anchor - scene.player_pos).normalized())
	scene.apply_rope_forces(1.0 / 60.0)
	var after_speed_toward_anchor: float = scene.player_vel.dot((scene.rod_anchor - scene.player_pos).normalized())
	check(after_speed_toward_anchor > before_speed_toward_anchor, "rope tension did not pull the player toward the anchor")

	scene.player_pos = Vector2(500, 690)
	scene.attach_rod(Vector2(590, 820))
	scene.update_rope_wraps()
	check(scene.rope_points.size() > 1, "rope did not bend around a blocking platform")

	scene.release_rod()
	scene.player_pos = Vector2(500, 690)
	scene.rod_state = scene.RodState.FLYING
	scene.rod_tip = Vector2(590, 820)
	scene.rope_points.clear()
	scene.rope_points.append(scene.rod_tip)
	scene.update_rope_wraps()
	check(scene.rope_points.size() > 1, "flying line still passes through pit-side terrain")
	check(rope_path_is_clear(scene), "flying rope path still has a segment through terrain")
	var visual_path: Array[Vector2] = scene.get_smoothed_rope_path()
	check(visual_path.size() <= scene.get_draw_rope_path().size() * 3, "rope visual creates too many points for long wrapped lines")
	check(rope_visual_path_is_clear(scene, visual_path), "smoothed rope visual still bugs into terrain")
	check(rope_visual_segments_are_clear(scene, visual_path), "smoothed rope visual still cuts through terrain between points")
	check(scene.ROPE_MAX_STRETCH <= 40.0, "rope stretch is too loose to fully reel in")

	scene.player_pos = Vector2(1200, 560)
	scene.player_vel = Vector2(150, 0)
	scene.attach_rod(Vector2(1200, 440))
	scene.jump_from_hook()
	check(scene.rod_state == scene.RodState.STOWED, "jumping from a hook did not release the rod")
	check(scene.player_vel.y <= scene.SWING_JUMP_SPEED, "jumping from a hook did not add upward launch")
	check(scene.player_vel.x > 150, "jumping from a hook did not preserve and boost swing momentum")

	scene.player_pos = Vector2(520, 610)
	var ladder: Dictionary = scene.get_overlapping_ladder()
	check(not ladder.is_empty(), "player cannot overlap the first ladder")

	scene.player_pos = Vector2(760, 644)
	check(scene.get_conveyor_speed_underfoot() > 0.0, "right-moving conveyor is not active underfoot")
	scene.player_pos = Vector2(1720, 636)
	check(scene.get_conveyor_speed_underfoot() < 0.0, "left-moving conveyor is not active underfoot")

	scene.player_pos = Vector2(602, 672)
	scene.player_vel = Vector2(120, 120)
	scene.on_ground = false
	var grabbed: bool = scene.try_grab_ledge(Rect2(Vector2(620, 660), Vector2(352, 140)))
	check(grabbed and scene.ledge_hanging, "ledge grab did not trigger near a platform lip")
	scene.ledge_hanging = false

	scene.player_pos = scene.get_ledge_hang_position(Rect2(Vector2(620, 660), Vector2(352, 140)), -1)
	scene.player_vel = Vector2.ZERO
	scene.on_ground = false
	scene.attach_rod(Vector2(620, 660))
	scene.rod_length = scene.MIN_ROPE_LENGTH
	var rope_ledge_grabbed: bool = scene.try_rope_ledge_pull()
	check(rope_ledge_grabbed and scene.ledge_hanging, "fully reeled hook did not pull the player into ledge hang")
	check(scene.rod_state == scene.RodState.HOOKED, "rope broke while pulling into ledge hang")
	scene.ledge_hanging = false

	scene.player_pos = Vector2(590, 758)
	scene.attach_rod(Vector2(622, 662))
	check(not Rect2(Vector2(620, 660), Vector2(352, 140)).grow(-0.5).has_point(scene.rod_anchor), "terrain hook anchor remained inside platform")
	check(rope_visual_segments_are_clear(scene, scene.get_smoothed_rope_path()), "top-edge hook visual clips through terrain")

	scene.player_pos = Vector2(1418, 790)
	scene.attach_rod(Vector2(1504, 652))
	check(rope_path_is_clear(scene), "side-wall hook path clips through terrain")
	check(rope_visual_segments_are_clear(scene, scene.get_smoothed_rope_path()), "side-wall hook visual clips through terrain")

	scene.player_pos = scene.enemies[0]["pos"] + Vector2(0, -8)
	scene.player_vel = Vector2(0, 220)
	scene.damage_cooldown = 0.0
	scene.health = 3
	scene.caught_count = 0
	scene.update_enemies(1.0 / 60.0)
	check(scene.enemies[0]["alive"], "enemy was killed by jumping on top")
	check(scene.health == 2, "landing on an enemy should hurt the player")
	check(scene.caught_count == 0, "jumping on an enemy should not count as a catch")

	var enemy_start: Vector2 = scene.enemies[0]["pos"]
	scene.attach_enemy(0, enemy_start)
	check(scene.hooked_enemy_index == 0, "enemy hook did not latch")
	check(scene.enemies[0]["alive"], "enemy was captured immediately instead of staying hooked")
	check(scene.caught_count == 0, "hooking an enemy should not count as a catch")
	scene.rod_length = scene.MIN_ROPE_LENGTH
	for i in range(20):
		scene.update_hooked_enemy(1.0 / 60.0)
	check(not scene.enemies[0]["alive"], "reeling hooked enemy in did not capture it")
	check(scene.caught_count == 1, "catch_enemy did not update the catch count")

	scene.player_pos = scene.key_pos
	scene.update_collectibles()
	check(scene.has_key, "key pickup failed")
	scene.player_pos = scene.door_rect.get_center()
	scene.update_door()
	check(scene.won, "door completion failed after collecting the key")

	if failures.is_empty():
		print("SMOKE OK: scene, assets, rod, enemies, key, and door validated")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func rope_path_is_clear(scene) -> bool:
	var path: Array[Vector2] = scene.get_rope_path_from_hand()
	for i in range(path.size() - 1):
		var hit: Dictionary = scene.find_rope_surface_hit(path[i], path[i + 1])
		if not hit.is_empty():
			return false
	return true


func rope_visual_path_is_clear(scene, path: Array[Vector2]) -> bool:
	for point in path:
		for rect in scene.solid_rects:
			if rect.grow(-0.5).has_point(point):
				return false
	return true


func rope_visual_segments_are_clear(scene, path: Array[Vector2]) -> bool:
	for i in range(path.size() - 1):
		for rect in scene.solid_rects:
			if not scene.get_segment_rect_hit(path[i], path[i + 1], rect.grow(-0.5)).is_empty():
				return false
	return true
