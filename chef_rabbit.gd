extends Node2D
class_name ChefRabbit

var anim_state: String = "idle"
const LANE_X = [70, 145, 220, 295, 370]
var active_lane: int = 2

var target_scale: Vector2 = Vector2.ONE
var target_rot: float = 0.0

func _ready() -> void:
	position = Vector2(LANE_X[active_lane], 150)

func set_animation_state(state: String) -> void:
	anim_state = state
	queue_redraw()

func set_lane(lane: int) -> void:
	active_lane = clampi(lane, 0, 4)
	position.x = LANE_X[active_lane]
	queue_redraw()

func on_beat_one() -> void:
	target_scale = Vector2(1.10, 0.90)
	target_rot = 0.0

func on_beat_two() -> void:
	target_scale = Vector2.ONE
	target_rot = 0.08

func on_beat_three() -> void:
	target_scale = Vector2.ONE
	target_rot = -0.08

func _process(delta: float) -> void:
	scale = scale.lerp(target_scale, delta * 12.0)
	rotation = move_toward(rotation, target_rot, delta * 10.0)
	if target_scale != Vector2.ONE:
		target_scale = target_scale.lerp(Vector2.ONE, delta * 6.0)

func _draw() -> void:
	var col = Color(1.0, 1.0, 0.7, 1.0)
	if anim_state == "drop":
		col = Color(1.0, 1.0, 1.0, 1.0)

	# Draw relative to local X = 0 (node position tracks lane X)
	draw_rugby_ear(Vector2(-14, -28), -20, col)
	draw_rugby_ear(Vector2(14, -28), 20, col)

	draw_rect(Rect2(-12, -38, 24, 8), col, false, 2.0)
	draw_circle(Vector2(-6, -44), 8, Color(0,0,0,1))
	draw_arc(Vector2(-6, -44), 8, 0, TAU, 12, col, 2.0)
	draw_circle(Vector2(6, -44), 8, Color(0,0,0,1))
	draw_arc(Vector2(6, -44), 8, 0, TAU, 12, col, 2.0)
	draw_circle(Vector2(0, -48), 9, Color(0,0,0,1))
	draw_arc(Vector2(0, -48), 9, 0, TAU, 12, col, 2.0)

	draw_circle(Vector2(0, -12), 16, Color(0,0,0,1))
	draw_arc(Vector2(0, -12), 16, 0, TAU, 16, col, 2.5)

	draw_circle(Vector2(-5, -14), 2.2, col)
	draw_circle(Vector2(5, -14), 2.2, col)
	
	draw_arc(Vector2(-2, -9), 2.5, 0, PI, 8, col, 1.5)
	draw_arc(Vector2(2, -9), 2.5, 0, PI, 8, col, 1.5)

	draw_arc(Vector2(0, 14), 14, 0, TAU, 16, col, 2.2)

	draw_line(Vector2(-10, 16), Vector2(-16, 26), col, 2.0)
	draw_line(Vector2(10, 16), Vector2(16, 26), col, 2.0)

func draw_rugby_ear(ear_pos: Vector2, angle_deg: float, col: Color) -> void:
	draw_set_transform(ear_pos, deg_to_rad(angle_deg), Vector2.ONE)
	draw_rect(Rect2(-4, -14, 8, 28), Color(0,0,0,1))
	draw_rect(Rect2(-4, -14, 8, 28), col, false, 2.0)
	draw_rect(Rect2(-2, -10, 4, 18), Color(1, 1, 0.9, 1), false, 1.2)
	draw_set_transform_matrix(Transform2D.IDENTITY)
