extends Node2D
class_name SubordinateRabbits

const LANE_X = [70, 145, 220, 295, 370]
var current_lane: int = 2
var anim_state: String = "idle"
var bounce_timer: float = 0.0

var target_scale: Vector2 = Vector2.ONE
var target_rot: float = 0.0

func _ready() -> void:
	position = Vector2(LANE_X[current_lane], 750)

func set_lane(lane: int) -> void:
	current_lane = clampi(lane, 0, 4)
	position.x = LANE_X[current_lane]
	queue_redraw()

func set_animation_state(state: String) -> void:
	anim_state = state
	bounce_timer = 0.3
	queue_redraw()

func on_beat_one() -> void:
	target_scale = Vector2(1.04, 0.96)
	target_rot = 0.0

func on_beat_two() -> void:
	target_scale = Vector2.ONE
	target_rot = 0.04

func on_beat_three() -> void:
	target_scale = Vector2.ONE
	target_rot = -0.04

func _process(delta: float) -> void:
	if bounce_timer > 0:
		bounce_timer -= delta
		if bounce_timer <= 0:
			anim_state = "idle"
			queue_redraw()

	scale = scale.lerp(target_scale, delta * 12.0)
	rotation = move_toward(rotation, target_rot, delta * 10.0)
	if target_scale != Vector2.ONE:
		target_scale = target_scale.lerp(Vector2.ONE, delta * 6.0)

func _draw() -> void:
	var col = Color(1.0, 0.47, 0.8, 1.0) # #FF77CC
	var glass_col = Color(0.0, 0.96, 1.0, 1.0)
	
	var scale_y = 1.0
	if anim_state == "catch":
		scale_y = 1.2
		col = Color(1.0, 0.8, 1.0, 1.0)
	elif anim_state == "miss":
		scale_y = 0.9
		col = Color(0.8, 0.3, 0.5, 1.0)

	# --- Parfait Glass at local X = 0 (STATIONARY) ---
	draw_line(Vector2(-14, 5), Vector2(-8, 45), glass_col, 2.0)
	draw_line(Vector2(14, 5), Vector2(8, 45), glass_col, 2.0)
	draw_line(Vector2(-8, 45), Vector2(8, 45), glass_col, 2.0)
	draw_line(Vector2(0, 45), Vector2(0, 55), glass_col, 2.0)
	draw_line(Vector2(-12, 55), Vector2(12, 55), glass_col, 2.0)

	# --- Left Rabbit (X = -30) & Right Rabbit (X = +30) symmetrically ---
	var beat_s = scale
	var beat_r = rotation * 0.5

	# Left Rabbit transform
	draw_set_transform(Vector2(-30, 20), beat_r, beat_s)
	draw_cute_rabbit(Vector2.ZERO, true, col, scale_y)
	draw_set_transform_matrix(Transform2D.IDENTITY)

	# Right Rabbit transform
	draw_set_transform(Vector2(30, 20), -beat_r, beat_s)
	draw_cute_rabbit(Vector2.ZERO, false, col, scale_y)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func draw_cute_rabbit(pos: Vector2, is_left: bool, col: Color, s_y: float) -> void:
	var ear_dir = 1 if is_left else -1
	
	# Rugby-ball shaped ears
	draw_rugby_ear(pos + Vector2(-8, -22), col)
	draw_rugby_ear(pos + Vector2(8, -22), col)

	# Fluffy round head with cute eyes & omega mouth
	draw_circle(pos, 16, Color(0,0,0,1))
	draw_arc(pos, 16, 0, TAU, 16, col, 2.5)

	draw_circle(pos + Vector2(-5, -2), 2.2, col)
	draw_circle(pos + Vector2(5, -2), 2.2, col)
	
	# Omega mouth
	draw_arc(pos + Vector2(-2, 3), 2.5, 0, PI, 8, col, 1.5)
	draw_arc(pos + Vector2(2, 3), 2.5, 0, PI, 8, col, 1.5)

	# Pear-shaped rounded body
	draw_arc(pos + Vector2(0, 26), 14, 0, TAU, 16, col, 2.2)

	# Fluffy round tail on outer side
	var tail_pos = pos + Vector2(ear_dir * 18, 28)
	draw_circle(tail_pos, 5.5, Color(1,1,1,1))
	draw_arc(tail_pos, 5.5, 0, TAU, 12, col, 1.5)

	# Front paws & Back paws supporting glass
	var paw_dx = 8 if is_left else -8
	draw_line(pos + Vector2(paw_dx, 22), pos + Vector2(paw_dx + (5 if is_left else -5), 22), col, 2.0)
	draw_arc(pos + Vector2(ear_dir * -6, 38), 5, 0, PI, 10, col, 2.0)

func draw_rugby_ear(ear_pos: Vector2, col: Color) -> void:
	draw_rect(Rect2(ear_pos + Vector2(-4, -14), Vector2(8, 28)), Color(0,0,0,1))
	draw_rect(Rect2(ear_pos + Vector2(-4, -14), Vector2(8, 28)), col, false, 2.0)
	draw_rect(Rect2(ear_pos + Vector2(-2, -10), Vector2(4, 18)), Color(1, 0.7, 0.9, 1), false, 1.2)
