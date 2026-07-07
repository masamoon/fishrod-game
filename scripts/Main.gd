extends Node2D

enum RodState { STOWED, FLYING, HOOKED, RETURNING }

const TILE_SIZE := 32
const WORLD_WIDTH := 3200.0
const WORLD_HEIGHT := 900.0
const PLAYER_SIZE := Vector2(22.0, 30.0)
const GRAVITY := 1650.0
const MOVE_ACCEL := 2200.0
const AIR_ACCEL := 1150.0
const GROUND_FRICTION := 2100.0
const AIR_FRICTION := 240.0
const MAX_RUN_SPEED := 205.0
const MAX_FALL_SPEED := 850.0
const JUMP_SPEED := -500.0
const SWING_JUMP_SPEED := -360.0
const SWING_JUMP_TANGENT_BOOST := 95.0
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.12
const CAST_SPEED := 610.0
const CAST_EXTEND_SPEED := 285.0
const HOOK_GRAVITY := 760.0
const HOOK_AIR_DRAG := 0.985
const HOOK_TETHER_STIFFNESS := 22.0
const HOOK_TETHER_DAMPING := 4.0
const HOOK_LIFETIME := 1.65
const RETURN_SPEED := 1050.0
const MIN_ROPE_LENGTH := 12.0
const MAX_ROPE_LENGTH := 335.0
const REEL_SPEED := 178.0
const ROPE_STIFFNESS := 54.0
const ROPE_DAMPING := 8.5
const ROPE_MAX_STRETCH := 34.0
const ENEMY_CAPTURE_DISTANCE := 24.0
const ENEMY_REEL_PULL_SPEED := 280.0
const ROPE_VISUAL_BEVEL := 5.0
const ROPE_COLLISION_PAD := 2.0
const WRAP_CORNER_MARGIN := 3.0
const LADDER_SPEED := 145.0
const LADDER_EXIT_JUMP := -360.0
const LEDGE_GRAB_Y_TOLERANCE := 18.0
const LEDGE_HANG_OFFSET := Vector2(9.0, 24.0)
const ROPE_LEDGE_CORNER_REACH := 42.0
const ROPE_LEDGE_GRAB_DISTANCE := 72.0
const ROPE_LEDGE_REELED_EPSILON := 4.0
const CONVEYOR_SPEED := 72.0
const INVULN_TIME := 1.1
const TRACE_STEP := 4.0

var textures := {}
var solid_rects: Array[Rect2] = []
var ladder_rects: Array[Rect2] = []
var conveyor_rects: Array[Dictionary] = []
var hook_rects: Array[Rect2] = []
var hook_points: Array[Dictionary] = []
var enemies: Array[Dictionary] = []

var world: Node2D
var background_layer: Node2D
var tile_layer: Node2D
var item_layer: Node2D
var actor_layer: Node2D
var rod_layer: Node2D
var player_sprite: Sprite2D
var hook_sprite: Sprite2D
var rope_shadow: Line2D
var rope_line: Line2D
var camera: Camera2D

var hud_layer: CanvasLayer
var heart_icons: Array[TextureRect] = []
var key_icon: TextureRect
var caught_label: Label
var win_label: Label

var player_pos := Vector2(96.0, 666.0)
var player_vel := Vector2.ZERO
var spawn_pos := Vector2(96.0, 666.0)
var facing := 1
var on_ground := false
var on_ladder := false
var ledge_hanging := false
var ledge_side := 0
var ledge_rect := Rect2()
var coyote_timer := 0.0
var jump_buffer := 0.0
var damage_cooldown := 0.0
var health := 3

var rod_state := RodState.STOWED
var rod_tip := Vector2.ZERO
var rod_velocity := Vector2.ZERO
var rod_anchor := Vector2.ZERO
var rod_length := 160.0
var rope_points: Array[Vector2] = []
var rope_visual_points: Array[Vector2] = []
var hook_air_time := 0.0
var hooked_enemy_index := -1

var has_key := false
var caught_count := 0
var won := false
var key_pos := Vector2.ZERO
var key_sprite: Sprite2D
var door_rect := Rect2()
var door_sprite: Sprite2D

var prev_jump := false
var prev_rod := false
var prev_reset := false
var jump_pressed_this_frame := false
var elapsed := 0.0


func _ready() -> void:
	load_textures()
	build_scene_tree()
	build_background()
	build_level()
	create_player()
	create_hud()
	camera.make_current()
	update_hud()
	update_sprites()


func load_textures() -> void:
	textures = {
		"background": load("res://assets/backgrounds/harbor.png"),
		"player": load("res://assets/sprites/player.png"),
		"crab": load("res://assets/sprites/crab_enemy.png"),
		"key": load("res://assets/sprites/key.png"),
		"key_icon": load("res://assets/ui/key_icon.png"),
		"door": load("res://assets/sprites/door.png"),
		"hook": load("res://assets/sprites/hook.png"),
		"ring": load("res://assets/sprites/hook_ring.png"),
		"stone": load("res://assets/tiles/stone.png"),
		"stone_foam": load("res://assets/tiles/stone_foam.png"),
		"plank": load("res://assets/tiles/plank.png"),
		"heart": load("res://assets/ui/heart.png"),
	}


func build_scene_tree() -> void:
	world = Node2D.new()
	add_child(world)
	background_layer = Node2D.new()
	tile_layer = Node2D.new()
	item_layer = Node2D.new()
	actor_layer = Node2D.new()
	rod_layer = Node2D.new()
	world.add_child(background_layer)
	world.add_child(tile_layer)
	world.add_child(item_layer)
	world.add_child(actor_layer)
	world.add_child(rod_layer)

	camera = Camera2D.new()
	camera.position = Vector2(480.0, 520.0)
	add_child(camera)


func build_background() -> void:
	for i in range(4):
		var sprite := Sprite2D.new()
		sprite.texture = textures["background"]
		sprite.centered = false
		sprite.position = Vector2(float(i) * 960.0, 0.0)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		background_layer.add_child(sprite)


func build_level() -> void:
	add_platform(0, 704, 544, 96, "stone")
	add_platform(620, 660, 352, 140, "plank")
	add_platform(1056, 592, 320, 208, "stone")
	add_platform(1464, 652, 352, 148, "plank")
	add_platform(1904, 588, 352, 212, "stone")
	add_platform(2328, 660, 352, 140, "plank")
	add_platform(2740, 704, 460, 96, "stone")

	add_platform(430, 512, 192, 32, "stone")
	add_platform(790, 430, 224, 32, "stone")
	add_platform(1170, 392, 224, 32, "plank")
	add_platform(1568, 464, 224, 32, "stone")
	add_platform(1990, 424, 224, 32, "plank")
	add_platform(2410, 496, 224, 32, "stone")

	add_ladder(520, 544, 160)
	add_ladder(1350, 424, 168)
	add_ladder(2210, 456, 132)
	add_conveyor(620, 660, 352, 1)
	add_conveyor(1464, 652, 352, -1)
	add_conveyor(2328, 660, 352, 1)

	add_platform(-64, 0, 64, 900, "stone")
	add_platform(3198, 0, 64, 900, "stone")

	add_hook_ring(Vector2(550, 542))
	add_hook_ring(Vector2(880, 372))
	add_hook_ring(Vector2(1248, 332))
	add_hook_ring(Vector2(1650, 402))
	add_hook_ring(Vector2(2070, 366))
	add_hook_ring(Vector2(2488, 438))
	add_hook_ring(Vector2(2820, 570))

	add_key(Vector2(2070, 386))
	add_door(Vector2(2948, 672))
	add_enemy("crab", Vector2(760, 638), 650, 930, 58.0)
	add_enemy("crab", Vector2(1260, 570), 1110, 1340, -60.0)
	add_enemy("crab", Vector2(1720, 630), 1505, 1785, 64.0)
	add_enemy("crab", Vector2(2490, 638), 2360, 2650, 62.0)


func create_player() -> void:
	player_sprite = Sprite2D.new()
	player_sprite.texture = textures["player"]
	player_sprite.hframes = 6
	player_sprite.centered = true
	player_sprite.position = player_pos
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor_layer.add_child(player_sprite)

	hook_sprite = Sprite2D.new()
	hook_sprite.texture = textures["hook"]
	hook_sprite.centered = true
	hook_sprite.visible = false
	hook_sprite.z_index = 3
	hook_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rod_layer.add_child(hook_sprite)

	rope_shadow = Line2D.new()
	rope_shadow.width = 4.0
	rope_shadow.default_color = Color(0.02, 0.04, 0.08, 0.75)
	rope_shadow.visible = false
	rope_shadow.z_index = 1
	rod_layer.add_child(rope_shadow)

	rope_line = Line2D.new()
	rope_line.width = 2.0
	rope_line.default_color = Color(0.92, 0.84, 0.58)
	rope_line.visible = false
	rope_line.z_index = 2
	rod_layer.add_child(rope_line)


func create_hud() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)

	for i in range(3):
		var heart := TextureRect.new()
		heart.texture = textures["heart"]
		heart.position = Vector2(18 + i * 24, 16)
		heart.custom_minimum_size = Vector2(20, 20)
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hud_layer.add_child(heart)
		heart_icons.append(heart)

	key_icon = TextureRect.new()
	key_icon.texture = textures["key_icon"]
	key_icon.position = Vector2(18, 44)
	key_icon.custom_minimum_size = Vector2(22, 22)
	key_icon.modulate = Color(1, 1, 1, 0.35)
	key_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hud_layer.add_child(key_icon)

	caught_label = Label.new()
	caught_label.position = Vector2(50, 44)
	caught_label.add_theme_color_override("font_color", Color(0.95, 0.98, 0.86))
	caught_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.04, 0.08))
	caught_label.add_theme_constant_override("shadow_offset_x", 2)
	caught_label.add_theme_constant_override("shadow_offset_y", 2)
	caught_label.add_theme_font_size_override("font_size", 18)
	hud_layer.add_child(caught_label)

	win_label = Label.new()
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.position = Vector2(260, 92)
	win_label.size = Vector2(440, 60)
	win_label.text = "DOOR CLEARED"
	win_label.visible = false
	win_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
	win_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.04, 0.08))
	win_label.add_theme_constant_override("shadow_offset_x", 3)
	win_label.add_theme_constant_override("shadow_offset_y", 3)
	win_label.add_theme_font_size_override("font_size", 32)
	hud_layer.add_child(win_label)


func add_platform(x: int, y: int, width: int, height: int, tile_key: String) -> void:
	var rect := Rect2(Vector2(x, y), Vector2(width, height))
	solid_rects.append(rect)
	hook_rects.append(rect)

	for ty in range(y, y + height, TILE_SIZE):
		for tx in range(x, x + width, TILE_SIZE):
			var tile := Sprite2D.new()
			var current_key := tile_key
			if tile_key == "stone" and ty == y:
				current_key = "stone_foam"
			tile.texture = textures[current_key]
			tile.centered = false
			tile.position = Vector2(tx, ty)
			tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tile_layer.add_child(tile)


func add_ladder(x: int, y: int, height: int) -> void:
	var rect := Rect2(Vector2(x, y), Vector2(32, height))
	ladder_rects.append(rect)

	var left_rail := Line2D.new()
	left_rail.width = 3.0
	left_rail.default_color = Color(0.86, 0.63, 0.28)
	left_rail.points = PackedVector2Array([Vector2(x + 8, y), Vector2(x + 8, y + height)])
	item_layer.add_child(left_rail)

	var right_rail := Line2D.new()
	right_rail.width = 3.0
	right_rail.default_color = Color(0.86, 0.63, 0.28)
	right_rail.points = PackedVector2Array([Vector2(x + 24, y), Vector2(x + 24, y + height)])
	item_layer.add_child(right_rail)

	for rung_y in range(y + 10, y + height, 18):
		var rung := Line2D.new()
		rung.width = 3.0
		rung.default_color = Color(0.98, 0.82, 0.39)
		rung.points = PackedVector2Array([Vector2(x + 6, rung_y), Vector2(x + 26, rung_y)])
		item_layer.add_child(rung)


func add_conveyor(x: int, y: int, width: int, direction: int) -> void:
	var rect := Rect2(Vector2(x, y - 8), Vector2(width, 14))
	conveyor_rects.append({"rect": rect, "speed": float(direction) * CONVEYOR_SPEED})

	var belt := Line2D.new()
	belt.width = 6.0
	belt.default_color = Color(0.11, 0.12, 0.14)
	belt.points = PackedVector2Array([Vector2(x + 8, y + 3), Vector2(x + width - 8, y + 3)])
	item_layer.add_child(belt)

	for arrow_x in range(x + 28, x + width - 16, 44):
		var arrow := Line2D.new()
		arrow.width = 3.0
		arrow.default_color = Color(0.97, 0.82, 0.33)
		if direction > 0:
			arrow.points = PackedVector2Array([Vector2(arrow_x - 8, y + 3), Vector2(arrow_x + 8, y + 3), Vector2(arrow_x + 2, y - 3), Vector2(arrow_x + 8, y + 3), Vector2(arrow_x + 2, y + 9)])
		else:
			arrow.points = PackedVector2Array([Vector2(arrow_x + 8, y + 3), Vector2(arrow_x - 8, y + 3), Vector2(arrow_x - 2, y - 3), Vector2(arrow_x - 8, y + 3), Vector2(arrow_x - 2, y + 9)])
		item_layer.add_child(arrow)


func add_hook_ring(pos: Vector2) -> void:
	hook_points.append({
		"rect": Rect2(pos - Vector2(16, 16), Vector2(32, 32)),
		"anchor": pos,
	})
	var ring := Sprite2D.new()
	ring.texture = textures["ring"]
	ring.position = pos
	ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	item_layer.add_child(ring)


func add_key(pos: Vector2) -> void:
	key_pos = pos
	key_sprite = Sprite2D.new()
	key_sprite.texture = textures["key"]
	key_sprite.position = key_pos
	key_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	item_layer.add_child(key_sprite)


func add_door(pos: Vector2) -> void:
	door_sprite = Sprite2D.new()
	door_sprite.texture = textures["door"]
	door_sprite.hframes = 2
	door_sprite.frame = 0
	door_sprite.position = pos
	door_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	item_layer.add_child(door_sprite)
	door_rect = Rect2(pos - Vector2(20, 32), Vector2(40, 64))


func add_enemy(kind: String, pos: Vector2, min_x: float, max_x: float, speed: float) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = textures[kind]
	sprite.hframes = 2
	sprite.position = pos
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actor_layer.add_child(sprite)
	enemies.append({
		"kind": kind,
		"start": pos,
		"pos": pos,
		"base_y": pos.y,
		"vel": Vector2(speed, 0),
		"bounds": Vector2(min_x, max_x),
		"size": Vector2(30, 22),
		"sprite": sprite,
		"alive": true,
	})


func _physics_process(delta: float) -> void:
	elapsed += delta
	damage_cooldown = maxf(0.0, damage_cooldown - delta)
	handle_input(delta)
	update_rod_motion(delta)
	update_player(delta)
	update_enemies(delta)
	update_collectibles()
	update_door()
	update_camera(delta)
	update_sprites()
	update_hud()
	queue_redraw()


func handle_input(delta: float) -> void:
	var jump_now := is_jump_pressed()
	jump_pressed_this_frame = jump_now and not prev_jump
	if jump_pressed_this_frame:
		if rod_state == RodState.HOOKED:
			jump_from_hook()
		else:
			jump_buffer = JUMP_BUFFER_TIME
	prev_jump = jump_now
	jump_buffer = maxf(0.0, jump_buffer - delta)

	var rod_now := is_rod_pressed()
	if rod_now and not prev_rod:
		if rod_state == RodState.STOWED:
			try_cast()
	if not rod_now and prev_rod and rod_state != RodState.STOWED:
		release_rod()
	prev_rod = rod_now

	if rod_state == RodState.HOOKED:
		update_reel_input(is_up_pressed(), is_down_pressed(), delta)

	var reset_now := Input.is_key_pressed(KEY_ENTER)
	if reset_now and not prev_reset:
		reset_level()
	prev_reset = reset_now


func update_player(delta: float) -> void:
	if update_ledge_hang(delta):
		return
	if update_ladder_motion(delta):
		return

	var axis := get_move_axis()
	var accel := MOVE_ACCEL if on_ground else AIR_ACCEL
	if axis != 0.0:
		player_vel.x = move_toward(player_vel.x, axis * MAX_RUN_SPEED, accel * delta)
		facing = int(signf(axis))
	else:
		var friction := GROUND_FRICTION if on_ground else AIR_FRICTION
		player_vel.x = move_toward(player_vel.x, 0.0, friction * delta)

	if on_ground:
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

	if jump_buffer > 0.0 and coyote_timer > 0.0:
		player_vel.y = JUMP_SPEED
		jump_buffer = 0.0
		coyote_timer = 0.0
		on_ground = false

	player_vel.y = minf(MAX_FALL_SPEED, player_vel.y + GRAVITY * delta)
	apply_rope_forces(delta)
	move_and_collide(delta)
	try_rope_ledge_pull()

	if player_pos.y > WORLD_HEIGHT + 120.0:
		respawn_player()


func update_ledge_hang(delta: float) -> bool:
	if not ledge_hanging:
		return false
	player_vel = Vector2.ZERO
	on_ground = false
	on_ladder = false
	if is_down_pressed():
		ledge_hanging = false
		player_vel.y = 80.0
		return false
	if jump_pressed_this_frame or is_up_pressed():
		player_pos = Vector2(clampf(player_pos.x, ledge_rect.position.x + PLAYER_SIZE.x * 0.5, ledge_rect.position.x + ledge_rect.size.x - PLAYER_SIZE.x * 0.5), ledge_rect.position.y - PLAYER_SIZE.y * 0.5)
		ledge_hanging = false
		on_ground = true
		coyote_timer = COYOTE_TIME
		release_rod()
		return false
	player_pos = get_ledge_hang_position(ledge_rect, ledge_side)
	return true


func update_ladder_motion(delta: float) -> bool:
	var ladder := get_overlapping_ladder()
	if ladder.is_empty():
		on_ladder = false
		return false
	if not on_ladder and not (is_up_pressed() or is_down_pressed()):
		return false
	if jump_pressed_this_frame:
		on_ladder = false
		player_vel = Vector2(float(facing) * 90.0, LADDER_EXIT_JUMP)
		return false

	on_ladder = true
	on_ground = false
	coyote_timer = 0.0
	release_rod()
	var rect: Rect2 = ladder["rect"]
	player_pos.x = move_toward(player_pos.x, rect.get_center().x, 130.0 * delta)
	player_vel = Vector2.ZERO
	if is_up_pressed():
		player_pos.y -= LADDER_SPEED * delta
	if is_down_pressed():
		player_pos.y += LADDER_SPEED * delta
	if get_move_axis() != 0.0:
		player_pos.x += get_move_axis() * 55.0 * delta
	return true


func get_move_axis() -> float:
	var axis := 0.0
	if is_left_pressed():
		axis -= 1.0
	if is_right_pressed():
		axis += 1.0
	return axis


func move_and_collide(delta: float) -> void:
	player_pos.x += player_vel.x * delta
	var rect := player_rect()
	for solid in solid_rects:
		if rect.intersects(solid):
			if try_grab_ledge(solid):
				return
			if player_vel.x > 0.0:
				player_pos.x = solid.position.x - PLAYER_SIZE.x * 0.5
			elif player_vel.x < 0.0:
				player_pos.x = solid.position.x + solid.size.x + PLAYER_SIZE.x * 0.5
			player_vel.x = 0.0
			rect = player_rect()

	player_pos.y += player_vel.y * delta
	rect = player_rect()
	on_ground = false
	for solid in solid_rects:
		if rect.intersects(solid):
			if player_vel.y > 0.0:
				player_pos.y = solid.position.y - PLAYER_SIZE.y * 0.5
				on_ground = true
				coyote_timer = COYOTE_TIME
			elif player_vel.y < 0.0:
				player_pos.y = solid.position.y + solid.size.y + PLAYER_SIZE.y * 0.5
			player_vel.y = 0.0
			rect = player_rect()

	if on_ground:
		apply_conveyor_motion(delta)


func try_grab_ledge(solid: Rect2) -> bool:
	if on_ground or on_ladder or ledge_hanging or player_vel.y < -20.0:
		return false
	var side := 0
	if player_vel.x > 0.0 and player_pos.x < solid.position.x + 12.0:
		side = -1
	elif player_vel.x < 0.0 and player_pos.x > solid.position.x + solid.size.x - 12.0:
		side = 1
	else:
		return false
	var hand_y := player_pos.y - PLAYER_SIZE.y * 0.42
	if absf(hand_y - solid.position.y) > LEDGE_GRAB_Y_TOLERANCE:
		return false
	ledge_hanging = true
	ledge_rect = solid
	ledge_side = side
	player_vel = Vector2.ZERO
	player_pos = get_ledge_hang_position(solid, side)
	return true


func try_rope_ledge_pull() -> bool:
	if rod_state != RodState.HOOKED or hooked_enemy_index >= 0 or ledge_hanging or on_ground:
		return false
	if get_active_rope_rest_length() > MIN_ROPE_LENGTH + ROPE_LEDGE_REELED_EPSILON:
		return false
	var candidate := get_rope_ledge_candidate()
	if candidate.is_empty():
		return false
	var hang_pos: Vector2 = get_ledge_hang_position(candidate["rect"], candidate["side"])
	if player_pos.distance_to(hang_pos) > ROPE_LEDGE_GRAB_DISTANCE and get_hand_pos().distance_to(candidate["lip"]) > ROPE_LEDGE_GRAB_DISTANCE:
		return false
	begin_ledge_hang(candidate["rect"], candidate["side"])
	return true


func get_rope_ledge_candidate() -> Dictionary:
	var anchor := get_effective_rope_anchor()
	var player_is_below_anchor := player_pos.y > anchor.y + 4.0
	if not player_is_below_anchor:
		return {}
	var best := {}
	var best_score := INF
	for solid in solid_rects:
		var top_y := solid.position.y
		if anchor.y > top_y + LEDGE_GRAB_Y_TOLERANCE or anchor.y < top_y - ROPE_LEDGE_CORNER_REACH:
			continue
		var left_lip := solid.position
		var right_lip := solid.position + Vector2(solid.size.x, 0.0)
		var candidates := [
			{"side": -1, "lip": left_lip, "outside_ok": player_pos.x <= solid.position.x + PLAYER_SIZE.x},
			{"side": 1, "lip": right_lip, "outside_ok": player_pos.x >= solid.position.x + solid.size.x - PLAYER_SIZE.x},
		]
		for candidate in candidates:
			if not candidate["outside_ok"]:
				continue
			var lip: Vector2 = candidate["lip"]
			var anchor_to_lip := anchor.distance_to(lip)
			if anchor_to_lip > ROPE_LEDGE_CORNER_REACH:
				continue
			var hang_pos := get_ledge_hang_position(solid, candidate["side"])
			var score := anchor_to_lip * 1.8 + player_pos.distance_to(hang_pos)
			if score < best_score:
				best_score = score
				best = {"rect": solid, "side": candidate["side"], "lip": lip}
	return best


func begin_ledge_hang(solid: Rect2, side: int) -> void:
	ledge_hanging = true
	ledge_rect = solid
	ledge_side = side
	player_vel = Vector2.ZERO
	player_pos = get_ledge_hang_position(solid, side)


func get_ledge_hang_position(solid: Rect2, side: int) -> Vector2:
	var x := solid.position.x - LEDGE_HANG_OFFSET.x if side < 0 else solid.position.x + solid.size.x + LEDGE_HANG_OFFSET.x
	return Vector2(x, solid.position.y + LEDGE_HANG_OFFSET.y)


func apply_conveyor_motion(delta: float) -> void:
	var speed := get_conveyor_speed_underfoot()
	if speed == 0.0:
		return
	player_pos.x += speed * delta
	var rect := player_rect()
	for solid in solid_rects:
		if rect.intersects(solid):
			if speed > 0.0:
				player_pos.x = solid.position.x - PLAYER_SIZE.x * 0.5
			elif speed < 0.0:
				player_pos.x = solid.position.x + solid.size.x + PLAYER_SIZE.x * 0.5
			break


func get_conveyor_speed_underfoot() -> float:
	var foot := Vector2(player_pos.x, player_pos.y + PLAYER_SIZE.y * 0.5 + 2.0)
	for conveyor in conveyor_rects:
		var rect: Rect2 = conveyor["rect"]
		if rect.has_point(foot):
			return conveyor["speed"]
	return 0.0


func get_overlapping_ladder() -> Dictionary:
	var rect := player_rect()
	for ladder in ladder_rects:
		if rect.intersects(ladder):
			return {"rect": ladder}
	return {}


func apply_rope_forces(delta: float) -> void:
	if rod_state != RodState.HOOKED:
		return
	var effective_anchor := get_effective_rope_anchor()
	var active_rest_length := get_active_rope_rest_length()
	var to_anchor := effective_anchor - player_pos
	var distance := to_anchor.length()
	if distance < 0.01:
		return
	var direction := to_anchor / distance
	var stretch := distance - active_rest_length
	if stretch > 0.0:
		var outward_speed := maxf(0.0, -player_vel.dot(direction))
		var pull := stretch * ROPE_STIFFNESS + outward_speed * ROPE_DAMPING
		player_vel += direction * pull * delta

	var max_distance := active_rest_length + ROPE_MAX_STRETCH
	if distance > max_distance:
		player_pos = effective_anchor - direction * max_distance
		var clamped_outward := maxf(0.0, -player_vel.dot(direction))
		player_vel += direction * clamped_outward


func try_cast() -> void:
	if rod_state == RodState.HOOKED:
		return
	if rod_state == RodState.FLYING or rod_state == RodState.RETURNING:
		release_rod()
		return

	var direction := get_aim_direction()
	rod_tip = get_hand_pos()
	rod_velocity = direction * CAST_SPEED
	rod_length = 54.0
	hook_air_time = 0.0
	rope_points = [rod_tip]
	rod_state = RodState.FLYING
	hook_sprite.visible = true


func get_aim_direction() -> Vector2:
	return get_keyboard_aim().normalized()


func get_keyboard_aim() -> Vector2:
	var aim := get_aim_from_inputs(get_move_axis(), is_up_pressed(), is_down_pressed())
	if aim.length() < 0.1:
		aim = Vector2(float(facing), 0.0)
	return aim


func get_aim_from_inputs(horizontal_axis: float, up_pressed: bool, down_pressed: bool) -> Vector2:
	var aim := Vector2(horizontal_axis, 0.0)
	if up_pressed:
		aim.y -= 1.0
	if down_pressed:
		aim.y += 1.0
	return aim


func update_reel_input(up_pressed: bool, down_pressed: bool, delta: float) -> void:
	if up_pressed:
		rod_length = maxf(get_fixed_rope_length() + MIN_ROPE_LENGTH, rod_length - REEL_SPEED * delta)
	if down_pressed:
		rod_length = minf(MAX_ROPE_LENGTH, rod_length + REEL_SPEED * delta)


func jump_from_hook() -> void:
	if rod_state != RodState.HOOKED:
		return
	var from_anchor := player_pos - get_effective_rope_anchor()
	var tangent := Vector2(float(facing), 0.0)
	if from_anchor.length() > 0.01:
		var radial := from_anchor.normalized()
		tangent = Vector2(-radial.y, radial.x)
		if player_vel.dot(tangent) < 0.0:
			tangent = -tangent
	player_vel += tangent * SWING_JUMP_TANGENT_BOOST
	player_vel.y = minf(player_vel.y, SWING_JUMP_SPEED)
	jump_buffer = 0.0
	coyote_timer = 0.0
	on_ground = false
	release_rod()


func is_left_pressed() -> bool:
	return Input.is_key_pressed(KEY_LEFT)


func is_right_pressed() -> bool:
	return Input.is_key_pressed(KEY_RIGHT)


func is_up_pressed() -> bool:
	return Input.is_key_pressed(KEY_UP)


func is_down_pressed() -> bool:
	return Input.is_key_pressed(KEY_DOWN)


func is_jump_pressed() -> bool:
	return Input.is_key_pressed(KEY_Z)


func is_rod_pressed() -> bool:
	return Input.is_key_pressed(KEY_X)


func update_rod_motion(delta: float) -> void:
	if rod_state == RodState.FLYING:
		hook_air_time += delta
		rod_length = minf(MAX_ROPE_LENGTH, rod_length + CAST_EXTEND_SPEED * delta)
		rod_velocity.y += HOOK_GRAVITY * delta
		rod_velocity *= pow(HOOK_AIR_DRAG, delta * 60.0)
		sync_rope_end_to_tip()
		update_rope_wraps()
		apply_hook_tether(delta)
		var old_tip := rod_tip
		var next_tip := rod_tip + rod_velocity * delta

		var hit := trace_hook(old_tip, next_tip)
		if hit.is_empty():
			rod_tip = next_tip
			sync_rope_end_to_tip()
			update_rope_wraps()
			if hook_air_time > HOOK_LIFETIME:
				rod_state = RodState.RETURNING
		elif hit["type"] == "enemy":
			attach_enemy(hit["index"], hit["point"])
		else:
			attach_rod(hit["point"])
	elif rod_state == RodState.RETURNING:
		rod_tip = rod_tip.move_toward(get_hand_pos(), RETURN_SPEED * delta)
		if rod_tip.distance_to(get_hand_pos()) < 8.0:
			release_rod()
	elif rod_state == RodState.HOOKED:
		update_hooked_enemy(delta)
		update_rope_wraps()
		clamp_hooked_anchor_if_blocked()


func apply_hook_tether(delta: float) -> void:
	sync_rope_end_to_tip()
	var total_length := get_total_rope_path_length()
	if total_length <= rod_length:
		return
	var pull_anchor := get_hook_pull_anchor()
	var to_anchor := pull_anchor - rod_tip
	var distance := to_anchor.length()
	if distance < 0.01:
		return
	var direction := to_anchor / distance
	var stretch := total_length - rod_length
	var outbound_speed := maxf(0.0, -rod_velocity.dot(direction))
	rod_velocity += direction * (stretch * HOOK_TETHER_STIFFNESS + outbound_speed * HOOK_TETHER_DAMPING) * delta
	if rope_points.size() <= 1 and total_length > rod_length + ROPE_MAX_STRETCH:
		rod_tip = pull_anchor - direction * (rod_length + ROPE_MAX_STRETCH)
		sync_rope_end_to_tip()


func update_rope_wraps() -> void:
	if rope_points.is_empty():
		rope_points = [get_rope_end()]

	unwrap_rope_points()
	for i in range(3):
		var effective_anchor := get_effective_rope_anchor()
		var hit := find_rope_surface_hit(get_hand_pos(), effective_anchor)
		if hit.is_empty():
			break
		var pivots := choose_wrap_points(hit["rect"], get_hand_pos(), effective_anchor)
		if pivots.is_empty():
			break
		var appended := false
		for pivot in pivots:
			if pivot.distance_to(effective_anchor) < 6.0:
				continue
			if rope_points.is_empty() or not rope_has_near_point(pivot):
				rope_points.append(pivot)
				appended = true
		if not appended:
			break
	unwrap_rope_points()
	repair_blocked_rope_segments()


func repair_blocked_rope_segments() -> void:
	for pass_index in range(6):
		var inserted := false
		var path := get_rope_path_from_hand()
		for segment_index in range(path.size() - 1):
			var hit := find_rope_surface_hit(path[segment_index], path[segment_index + 1])
			if hit.is_empty():
				continue
			var pivots := choose_wrap_points(hit["rect"], path[segment_index], path[segment_index + 1])
			var insert_index := rope_points.size() - 1 - segment_index + 1
			insert_index = clampi(insert_index, 0, rope_points.size())
			for pivot in pivots:
				if rope_points.is_empty() or not rope_has_near_point(pivot):
					rope_points.insert(insert_index, pivot)
					insert_index += 1
					inserted = true
			break
		if not inserted:
			break


func rope_has_near_point(point: Vector2) -> bool:
	for rope_point in rope_points:
		if rope_point.distance_to(point) < 5.0:
			return true
	return false


func clamp_hooked_anchor_if_blocked() -> void:
	if rod_state != RodState.HOOKED:
		return
	for rect in solid_rects:
		if rect.has_point(rod_anchor):
			rod_anchor = get_nearest_rect_edge_point(rect, rod_anchor)
			if not rope_points.is_empty():
				rope_points[0] = rod_anchor
			break


func get_nearest_rect_edge_point(rect: Rect2, point: Vector2) -> Vector2:
	var left := absf(point.x - rect.position.x)
	var right := absf(point.x - (rect.position.x + rect.size.x))
	var top := absf(point.y - rect.position.y)
	var bottom := absf(point.y - (rect.position.y + rect.size.y))
	var smallest := minf(minf(left, right), minf(top, bottom))
	if smallest == left:
		return Vector2(rect.position.x - WRAP_CORNER_MARGIN, clampf(point.y, rect.position.y, rect.position.y + rect.size.y))
	if smallest == right:
		return Vector2(rect.position.x + rect.size.x + WRAP_CORNER_MARGIN, clampf(point.y, rect.position.y, rect.position.y + rect.size.y))
	if smallest == top:
		return Vector2(clampf(point.x, rect.position.x, rect.position.x + rect.size.x), rect.position.y - WRAP_CORNER_MARGIN)
	return Vector2(clampf(point.x, rect.position.x, rect.position.x + rect.size.x), rect.position.y + rect.size.y + WRAP_CORNER_MARGIN)


func unwrap_rope_points() -> void:
	while rope_points.size() > 1:
		var next_anchor := rope_points[rope_points.size() - 2]
		if find_rope_surface_hit(get_hand_pos(), next_anchor).is_empty():
			rope_points.pop_back()
		else:
			break


func sync_rope_end_to_tip() -> void:
	if rod_state != RodState.FLYING:
		return
	if rope_points.is_empty():
		rope_points = [rod_tip]
	else:
		rope_points[0] = rod_tip


func get_rope_end() -> Vector2:
	if rod_state == RodState.FLYING:
		return rod_tip
	return rod_anchor


func get_hook_pull_anchor() -> Vector2:
	if rope_points.size() > 1:
		return rope_points[1]
	return get_hand_pos()


func get_effective_rope_anchor() -> Vector2:
	if rope_points.is_empty():
		return get_rope_end()
	return rope_points[rope_points.size() - 1]


func get_fixed_rope_length() -> float:
	if rope_points.size() <= 1:
		return 0.0
	var length := 0.0
	for i in range(rope_points.size() - 1):
		length += rope_points[i].distance_to(rope_points[i + 1])
	return length


func get_total_rope_path_length() -> float:
	if rope_points.is_empty():
		return get_hand_pos().distance_to(get_rope_end())
	return get_hand_pos().distance_to(get_effective_rope_anchor()) + get_fixed_rope_length()


func get_active_rope_rest_length() -> float:
	return maxf(MIN_ROPE_LENGTH, rod_length - get_fixed_rope_length())


func get_rope_path_from_hand() -> Array[Vector2]:
	var path: Array[Vector2] = [get_hand_pos()]
	for i in range(rope_points.size() - 1, -1, -1):
		path.append(rope_points[i])
	if rope_points.is_empty() and rod_state == RodState.HOOKED:
		path.append(rod_anchor)
	return path


func find_rope_surface_hit(from: Vector2, to: Vector2) -> Dictionary:
	return find_rope_surface_hit_with_margin(from, to, 5.0)


func find_rope_surface_hit_with_margin(from: Vector2, to: Vector2, endpoint_margin: float) -> Dictionary:
	var distance := from.distance_to(to)
	if distance < 0.5:
		return {}
	var best_hit := {}
	var best_t := INF
	for rect in solid_rects:
		var hit := get_segment_rect_hit(from, to, rect.grow(-0.5))
		if hit.is_empty():
			continue
		var point: Vector2 = hit["point"]
		if point.distance_to(from) < endpoint_margin or point.distance_to(to) < endpoint_margin:
			continue
		var t: float = hit["t"]
		if t < best_t:
			best_t = t
			best_hit = {"rect": rect, "point": point}
	return best_hit


func get_segment_rect_hit(from: Vector2, to: Vector2, rect: Rect2) -> Dictionary:
	if rect.has_point(from) and rect.has_point(to):
		return {"point": from.lerp(to, 0.5), "t": 0.5}

	var corners: Array[Vector2] = [
		rect.position,
		rect.position + Vector2(rect.size.x, 0.0),
		rect.position + rect.size,
		rect.position + Vector2(0.0, rect.size.y),
	]
	var edges := [
		[corners[0], corners[1]],
		[corners[1], corners[2]],
		[corners[2], corners[3]],
		[corners[3], corners[0]],
	]
	var best := {}
	var best_t := INF
	for edge in edges:
		var hit := get_segment_intersection(from, to, edge[0], edge[1])
		if hit.is_empty():
			continue
		var t: float = hit["t"]
		if t > 0.001 and t < 0.999 and t < best_t:
			best_t = t
			best = hit
	if not best.is_empty():
		return best

	if rect.has_point(from) or rect.has_point(to):
		var inside_point := from if rect.has_point(from) else to
		var t := 0.0 if rect.has_point(from) else 1.0
		return {"point": get_nearest_rect_edge_point(rect, inside_point), "t": t}
	return {}


func get_segment_intersection(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> Dictionary:
	var r := b - a
	var s := d - c
	var denominator := r.cross(s)
	if absf(denominator) < 0.001:
		return {}
	var c_to_a := c - a
	var t := c_to_a.cross(s) / denominator
	var u := c_to_a.cross(r) / denominator
	if t < 0.0 or t > 1.0 or u < 0.0 or u > 1.0:
		return {}
	return {"point": a + r * t, "t": t}


func choose_wrap_points(rect: Rect2, from: Vector2, to: Vector2) -> Array[Vector2]:
	var corners := get_outside_rect_corners(rect)
	var candidate_paths: Array[Array] = []
	for corner in corners:
		candidate_paths.append([corner])
	for i in range(corners.size()):
		candidate_paths.append([corners[i], corners[(i + 1) % corners.size()]])
		candidate_paths.append([corners[i], corners[(i + corners.size() - 1) % corners.size()]])

	var best_path: Array[Vector2] = []
	var best_score := INF
	for candidate in candidate_paths:
		var typed_candidate: Array[Vector2] = []
		for point in candidate:
			typed_candidate.append(point)
		if not wrap_candidate_is_clear(rect, from, to, typed_candidate):
			continue
		var score := get_wrap_candidate_length(from, to, typed_candidate)
		if score < best_score:
			best_score = score
			best_path = typed_candidate
	if not best_path.is_empty():
		return best_path

	return [choose_wrap_corner(rect, from, to)]


func get_outside_rect_corners(rect: Rect2) -> Array[Vector2]:
	return [
		rect.position + Vector2(-WRAP_CORNER_MARGIN, -WRAP_CORNER_MARGIN),
		rect.position + Vector2(rect.size.x + WRAP_CORNER_MARGIN, -WRAP_CORNER_MARGIN),
		rect.position + rect.size + Vector2(WRAP_CORNER_MARGIN, WRAP_CORNER_MARGIN),
		rect.position + Vector2(-WRAP_CORNER_MARGIN, rect.size.y + WRAP_CORNER_MARGIN),
	]


func wrap_candidate_is_clear(rect: Rect2, from: Vector2, to: Vector2, candidate: Array[Vector2]) -> bool:
	var path: Array[Vector2] = [from]
	path.append_array(candidate)
	path.append(to)
	for i in range(path.size() - 1):
		var hit := get_segment_rect_hit(path[i], path[i + 1], rect.grow(-0.5))
		if not hit.is_empty():
			var point: Vector2 = hit["point"]
			if point.distance_to(path[i]) > 0.75 and point.distance_to(path[i + 1]) > 0.75:
				return false
	return true


func get_wrap_candidate_length(from: Vector2, to: Vector2, candidate: Array[Vector2]) -> float:
	var length := 0.0
	var previous := from
	for point in candidate:
		length += previous.distance_to(point)
		previous = point
	length += previous.distance_to(to)
	return length + float(candidate.size()) * 3.0


func choose_wrap_corner(rect: Rect2, from: Vector2, to: Vector2) -> Vector2:
	var corners: Array[Vector2] = [
		rect.position,
		rect.position + Vector2(rect.size.x, 0),
		rect.position + rect.size,
		rect.position + Vector2(0, rect.size.y),
	]
	var center := rect.get_center()
	var best := corners[0]
	var best_score := INF
	for corner in corners:
		var outside := Vector2(signf(corner.x - center.x), signf(corner.y - center.y)) * WRAP_CORNER_MARGIN
		var candidate := corner + outside
		var score := candidate.distance_to(from) + candidate.distance_to(to)
		if score < best_score:
			best_score = score
			best = candidate
	return best


func trace_hook(from: Vector2, to: Vector2) -> Dictionary:
	var distance := from.distance_to(to)
	var steps := maxi(1, int(ceil(distance / TRACE_STEP)))
	for step in range(1, steps + 1):
		var point := from.lerp(to, float(step) / float(steps))
		for i in range(enemies.size()):
			var enemy := enemies[i]
			if enemy["alive"] and enemy_rect(enemy).grow(4.0).has_point(point):
				return {"type": "enemy", "index": i, "point": point}
		for hook in hook_points:
			if hook["rect"].has_point(point):
				return {"type": "hook", "point": hook["anchor"]}
		for rect in hook_rects:
			if rect.grow(1.0).has_point(point):
				return {"type": "terrain", "point": get_nearest_rect_edge_point(rect, point), "rect": rect}
	return {}


func attach_rod(anchor: Vector2) -> void:
	hooked_enemy_index = -1
	rod_anchor = snap_terrain_anchor(anchor)
	rod_tip = rod_anchor
	rope_points = [rod_anchor]
	rod_length = clampf(get_hand_pos().distance_to(rod_anchor), MIN_ROPE_LENGTH, MAX_ROPE_LENGTH)
	rod_state = RodState.HOOKED
	update_rope_wraps()


func snap_terrain_anchor(anchor: Vector2) -> Vector2:
	for rect in solid_rects:
		if rect.grow(2.0).has_point(anchor):
			return get_nearest_rect_edge_point(rect, anchor)
	return anchor


func attach_enemy(index: int, hook_point: Vector2) -> void:
	if index < 0 or index >= enemies.size():
		release_rod()
		return
	var enemy := enemies[index]
	if not enemy["alive"]:
		release_rod()
		return
	hooked_enemy_index = index
	enemy["vel"] = Vector2.ZERO
	enemy["pos"] = hook_point
	enemies[index] = enemy
	rod_anchor = hook_point
	rod_tip = hook_point
	rope_points = [hook_point]
	rod_length = clampf(player_pos.distance_to(hook_point), MIN_ROPE_LENGTH, MAX_ROPE_LENGTH)
	rod_state = RodState.HOOKED
	update_rope_wraps()


func release_rod() -> void:
	rod_state = RodState.STOWED
	hook_sprite.visible = false
	rope_points.clear()
	rope_visual_points.clear()
	hooked_enemy_index = -1


func update_hooked_enemy(delta: float) -> void:
	if hooked_enemy_index < 0 or hooked_enemy_index >= enemies.size():
		return
	var enemy := enemies[hooked_enemy_index]
	if not enemy["alive"]:
		hooked_enemy_index = -1
		return

	rod_anchor = enemy["pos"]
	if rope_points.is_empty():
		rope_points = [rod_anchor]
	else:
		rope_points[0] = rod_anchor

	var total_length := get_total_rope_path_length()
	var pull_anchor := get_hook_pull_anchor()
	if total_length > rod_length:
		var to_anchor := pull_anchor - rod_anchor
		var distance := to_anchor.length()
		if distance > 0.01:
			var stretch := total_length - rod_length
			var move_distance := minf(distance, (ENEMY_REEL_PULL_SPEED + stretch * 5.5) * delta)
			rod_anchor += to_anchor.normalized() * move_distance
			enemy["pos"] = rod_anchor
			enemy["vel"] = Vector2.ZERO
			enemies[hooked_enemy_index] = enemy
			rope_points[0] = rod_anchor

	if get_total_rope_path_length() <= ENEMY_CAPTURE_DISTANCE or get_hand_pos().distance_to(rod_anchor) <= ENEMY_CAPTURE_DISTANCE:
		finish_catching_hooked_enemy()


func finish_catching_hooked_enemy() -> void:
	if hooked_enemy_index < 0 or hooked_enemy_index >= enemies.size():
		release_rod()
		return
	var enemy := enemies[hooked_enemy_index]
	if enemy["alive"]:
		enemy["alive"] = false
		enemy["sprite"].visible = false
		enemies[hooked_enemy_index] = enemy
		caught_count += 1
	rod_tip = get_hand_pos()
	rod_velocity = Vector2.ZERO
	hooked_enemy_index = -1
	rod_state = RodState.RETURNING
	rope_points.clear()


func catch_enemy(index: int) -> void:
	if index < 0 or index >= enemies.size():
		release_rod()
		return
	var enemy := enemies[index]
	if not enemy["alive"]:
		release_rod()
		return
	enemy["alive"] = false
	enemy["sprite"].visible = false
	enemies[index] = enemy
	caught_count += 1
	rod_state = RodState.RETURNING
	rod_velocity = Vector2.ZERO
	rod_tip = enemy["pos"]
	rope_points.clear()
	hooked_enemy_index = -1


func update_enemies(delta: float) -> void:
	for i in range(enemies.size()):
		var enemy := enemies[i]
		if not enemy["alive"]:
			continue
		if i == hooked_enemy_index:
			var sprite: Sprite2D = enemy["sprite"]
			sprite.position = enemy["pos"]
			sprite.frame = int(elapsed * 10.0) % 2
			continue
		var pos: Vector2 = enemy["pos"]
		var vel: Vector2 = enemy["vel"]
		var bounds: Vector2 = enemy["bounds"]
		pos.x += vel.x * delta
		if pos.x < bounds.x:
			pos.x = bounds.x
			vel.x = absf(vel.x)
		elif pos.x > bounds.y:
			pos.x = bounds.y
			vel.x = -absf(vel.x)
		enemy["pos"] = pos
		enemy["vel"] = vel
		enemies[i] = enemy

		var sprite: Sprite2D = enemy["sprite"]
		sprite.position = pos
		sprite.frame = int(elapsed * 8.0 + float(i)) % 2
		sprite.flip_h = vel.x > 0.0

		if player_rect().intersects(enemy_rect(enemy)) and damage_cooldown <= 0.0:
			hurt_player(pos)


func enemy_rect(enemy: Dictionary) -> Rect2:
	var size: Vector2 = enemy["size"]
	var pos: Vector2 = enemy["pos"]
	return Rect2(pos - size * 0.5, size)


func update_collectibles() -> void:
	if not has_key:
		key_sprite.position = key_pos + Vector2(0, sin(elapsed * 4.0) * 3.0)
		var key_rect := Rect2(key_pos - Vector2(11, 11), Vector2(22, 22))
		if player_rect().intersects(key_rect):
			has_key = true
			key_sprite.visible = false


func update_door() -> void:
	door_sprite.frame = 1 if has_key else 0
	if has_key and player_rect().intersects(door_rect):
		won = true


func hurt_player(source_pos: Vector2) -> void:
	health -= 1
	damage_cooldown = INVULN_TIME
	release_rod()
	var knock_dir := signf(player_pos.x - source_pos.x)
	if knock_dir == 0.0:
		knock_dir = -float(facing)
	player_vel = Vector2(knock_dir * 250.0, -360.0)
	if health <= 0:
		respawn_player()


func respawn_player() -> void:
	health = 3
	player_pos = spawn_pos
	player_vel = Vector2.ZERO
	damage_cooldown = INVULN_TIME
	release_rod()


func reset_level() -> void:
	health = 3
	player_pos = spawn_pos
	player_vel = Vector2.ZERO
	has_key = false
	won = false
	caught_count = 0
	damage_cooldown = 0.0
	hooked_enemy_index = -1
	key_sprite.visible = true
	for i in range(enemies.size()):
		var enemy := enemies[i]
		enemy["alive"] = true
		enemy["pos"] = enemy["start"]
		enemy["sprite"].visible = true
		enemies[i] = enemy
	release_rod()


func update_camera(delta: float) -> void:
	var target := player_pos + Vector2(float(facing) * 110.0, -100.0)
	target.x = clampf(target.x, 480.0, WORLD_WIDTH - 480.0)
	target.y = clampf(target.y, 270.0, 650.0)
	camera.position = camera.position.lerp(target, minf(1.0, delta * 6.5))


func update_sprites() -> void:
	player_sprite.position = player_pos + Vector2(0, -5)
	player_sprite.flip_h = facing < 0
	if damage_cooldown > 0.0 and int(elapsed * 16.0) % 2 == 0:
		player_sprite.modulate = Color(1, 1, 1, 0.45)
	else:
		player_sprite.modulate = Color.WHITE

	if damage_cooldown > 0.0:
		player_sprite.frame = 5
	elif not on_ground:
		player_sprite.frame = 3 if player_vel.y < 0.0 else 4
	elif absf(player_vel.x) > 20.0:
		player_sprite.frame = 1 + (int(elapsed * 10.0) % 2)
	else:
		player_sprite.frame = 0

	if rod_state == RodState.FLYING or rod_state == RodState.RETURNING:
		hook_sprite.visible = true
		hook_sprite.position = rod_tip
		hook_sprite.rotation = rod_velocity.angle() + PI * 0.5 if rod_velocity.length() > 0.01 else 0.0
	elif rod_state == RodState.HOOKED:
		hook_sprite.visible = true
		hook_sprite.position = rod_anchor
		hook_sprite.rotation = 0.0
	else:
		hook_sprite.visible = false

	update_rope_render()
	win_label.visible = won


func update_rope_render() -> void:
	if rod_state == RodState.STOWED:
		rope_shadow.visible = false
		rope_line.visible = false
		rope_visual_points.clear()
		return
	var path: Array[Vector2] = get_smoothed_rope_path()
	if path.size() < 2:
		rope_shadow.visible = false
		rope_line.visible = false
		return
	var shadow_path: Array[Vector2] = []
	for point in path:
		shadow_path.append(point + Vector2(1, 1))
	rope_shadow.points = PackedVector2Array(shadow_path)
	rope_line.points = PackedVector2Array(path)
	rope_shadow.visible = true
	rope_line.visible = true


func get_draw_rope_path() -> Array[Vector2]:
	if rod_state == RodState.HOOKED or (rod_state == RodState.FLYING and not rope_points.is_empty()):
		return get_rope_path_from_hand()
	return [get_hand_pos(), rod_tip]


func get_smoothed_rope_path() -> Array[Vector2]:
	var control_path := get_draw_rope_path()
	if control_path.size() < 2:
		return control_path
	rope_visual_points = build_taut_rope_visual_path(repair_visual_control_path(control_path))
	return rope_visual_points


func repair_visual_control_path(control_path: Array[Vector2]) -> Array[Vector2]:
	var path := control_path.duplicate()
	for pass_index in range(6):
		var inserted := false
		for i in range(path.size() - 1):
			var hit := find_rope_surface_hit_with_margin(path[i], path[i + 1], 0.5)
			if hit.is_empty():
				continue
			var insert_index := i + 1
			for pivot in choose_wrap_points(hit["rect"], path[i], path[i + 1]):
				if path_has_near_point(path, pivot):
					continue
				path.insert(insert_index, pivot)
				insert_index += 1
				inserted = true
			break
		if not inserted:
			break
	return path


func path_has_near_point(path: Array[Vector2], point: Vector2) -> bool:
	for path_point in path:
		if path_point.distance_to(point) < 4.0:
			return true
	return false


func build_taut_rope_visual_path(control_path: Array[Vector2]) -> Array[Vector2]:
	var path: Array[Vector2] = [control_path[0]]
	if control_path.size() == 2:
		path.append(control_path[1])
		return path

	for i in range(1, control_path.size() - 1):
		var previous := control_path[i - 1]
		var pivot := control_path[i]
		var next := control_path[i + 1]
		var incoming := previous - pivot
		var outgoing := next - pivot
		var in_distance := incoming.length()
		var out_distance := outgoing.length()
		if in_distance <= 0.01 or out_distance <= 0.01:
			path.append(pivot)
			continue
		var bevel := minf(ROPE_VISUAL_BEVEL, minf(in_distance, out_distance) * 0.35)
		path.append(pivot + incoming.normalized() * bevel)
		path.append(pivot)
		path.append(pivot + outgoing.normalized() * bevel)
	path.append(control_path[control_path.size() - 1])
	return path


func update_hud() -> void:
	for i in range(heart_icons.size()):
		heart_icons[i].visible = i < health
	key_icon.modulate = Color(1, 1, 1, 1.0 if has_key else 0.35)
	caught_label.text = "x%d" % caught_count


func player_rect() -> Rect2:
	return Rect2(player_pos - PLAYER_SIZE * 0.5, PLAYER_SIZE)


func get_hand_pos() -> Vector2:
	return player_pos + Vector2(float(facing) * 12.0, -8.0)


func _draw() -> void:
	pass
