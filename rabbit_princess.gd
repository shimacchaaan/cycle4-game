extends Node2D
class_name RabbitPrincess

var anim_state: String = "idle" # idle, eat, sad
var glow_timer: float = 0.0

var target_scale: Vector2 = Vector2.ONE
var target_rot: float = 0.0

# Served ice array displayed on princess table
var served_ice_types: Array = []

const ICE_COLORS = [
	Color(1.0, 0.3, 0.6, 1.0), # Strawberry
	Color(0.0, 1.0, 0.65, 1.0), # Choco Mint
	Color(1.0, 0.5, 0.2, 1.0), # Choco
	Color(1.0, 0.97, 0.9, 1.0) # Cookie & Cream
]

# Floating reward effect particles (hearts & musical notes)
var effect_particles: Array = []
var effect_spawn_timer: float = 0.0

func _ready() -> void:
	position = Vector2(475, 560)

func set_animation_state(state: String) -> void:
	anim_state = state
	if state == "eat":
		glow_timer = 1.8
	queue_redraw()

func serve_parfait(types: Array) -> void:
	served_ice_types = types.duplicate()
	anim_state = "eat"
	glow_timer = 2.0
	queue_redraw()

func on_beat_one() -> void:
	target_scale = Vector2(1.04, 0.96)
	target_rot = 0.0

func on_beat_two() -> void:
	target_scale = Vector2.ONE
	target_rot = 0.03

func on_beat_three() -> void:
	target_scale = Vector2.ONE
	target_rot = -0.03

func _process(delta: float) -> void:
	if glow_timer > 0:
		glow_timer -= delta
		if glow_timer <= 0:
			anim_state = "idle"
			queue_redraw()

	scale = scale.lerp(target_scale, delta * 12.0)
	rotation = move_toward(rotation, target_rot, delta * 10.0)
	if target_scale != Vector2.ONE:
		target_scale = target_scale.lerp(Vector2.ONE, delta * 6.0)

	if anim_state == "eat":
		effect_spawn_timer += delta
		if effect_spawn_timer >= 0.2:
			effect_spawn_timer = 0.0
			effect_particles.append({
				"pos": Vector2(randf_range(-15, 45), randf_range(-10, 10)),
				"type": "heart" if randf() > 0.4 else "note",
				"alpha": 1.0,
				"vy": -50.0 - randf() * 25.0
			})

	for i in range(effect_particles.size() - 1, -1, -1):
		var p = effect_particles[i]
		p.pos.y += p.vy * delta
		p.pos.x += sin(Time.get_ticks_msec() * 0.01 + i) * 18.0 * delta
		p.alpha -= delta * 0.75
		if p.alpha <= 0:
			effect_particles.remove_at(i)

	queue_redraw()

func _draw() -> void:
	var col = Color(0.8, 0.5, 1.0, 1.0)
	if anim_state == "eat":
		col = Color(1.0, 0.3, 1.0, 1.0)
	elif anim_state == "sad":
		col = Color(0.5, 0.5, 0.7, 1.0)

	# 1. DRAW LUXURIOUS CHAIR (THRONE) IN THE BACK
	draw_throne()

	# 2. DRAW PRINCESS
	var beat_s = scale
	var beat_r = rotation

	draw_set_transform(Vector2.ZERO, beat_r, beat_s)

	# Rugby-ball shaped ears
	draw_rugby_ear(Vector2(14, -20), -16, col)
	draw_rugby_ear(Vector2(56, -20), 16, col)

	# Head (radius 20)
	draw_circle(Vector2(35, 4), 20, Color(0,0,0,1))
	draw_arc(Vector2(35, 4), 20, 0, TAU, 16, col, 2.5)

	# 3-Peak Tiara
	draw_3_peak_tiara()

	# Face expressions with clear nose & omega mouth
	if anim_state == "eat":
		draw_arc(Vector2(26, 2), 4, PI, TAU, 8, col, 2.0)
		draw_arc(Vector2(44, 2), 4, PI, TAU, 8, col, 2.0)
		draw_circle(Vector2(35, 7), 1.5, col) # Nose
		draw_arc(Vector2(33, 11), 2.0, 0, PI, 8, col, 1.5) # Omega mouth left
		draw_arc(Vector2(37, 11), 2.0, 0, PI, 8, col, 1.5) # Omega mouth right
	elif anim_state == "sad":
		draw_circle(Vector2(26, 3), 3.0, col)
		draw_circle(Vector2(44, 3), 3.0, col)
		draw_circle(Vector2(35, 8), 1.5, col)
		draw_arc(Vector2(35, 13), 3.0, PI, TAU, 8, col, 1.5)
	else:
		# Sparkling round eyes with white highlight & eyelashes
		draw_circle(Vector2(26, 4), 3.2, col)
		draw_circle(Vector2(25, 3), 1.0, Color.WHITE)
		draw_line(Vector2(23, 1), Vector2(21, -1), col, 1.5)
		draw_line(Vector2(24, 0), Vector2(23, -3), col, 1.2)
		
		draw_circle(Vector2(44, 4), 3.2, col)
		draw_circle(Vector2(45, 3), 1.0, Color.WHITE)
		draw_line(Vector2(47, 1), Vector2(49, -1), col, 1.5)
		draw_line(Vector2(46, 0), Vector2(47, -3), col, 1.2)

		# Clear nose & omega mouth
		draw_circle(Vector2(35, 8), 1.5, col)
		draw_arc(Vector2(33, 11), 2.0, 0, PI, 8, col, 1.5)
		draw_arc(Vector2(37, 11), 2.0, 0, PI, 8, col, 1.5)

	# Princess Dress
	draw_line(Vector2(20, 26), Vector2(50, 26), Color(1, 0.8, 1, 1), 2.0)
	draw_line(Vector2(22, 26), Vector2(28, 52), col, 2.0)
	draw_line(Vector2(48, 26), Vector2(42, 52), col, 2.0)
	draw_arc(Vector2(35, 52), 26, 0, PI, 16, col, 2.5)
	draw_line(Vector2(6, 52), Vector2(64, 52), col, 1.5)
	draw_line(Vector2(10, 60), Vector2(60, 60), Color(col.r, col.g, col.b, 0.6), 1.2)

	draw_set_transform_matrix(Transform2D.IDENTITY)

	# 3. DRAW TABLE & SERVED PARFAIT STATIALLY (STATIONARY)
	draw_rect(Rect2(-35, 75, 100, 14), col, false, 2.2)
	draw_line(Vector2(-35, 75), Vector2(65, 83), Color(col.r, col.g, col.b, 0.6), 1.5)
	draw_line(Vector2(-15, 89), Vector2(-15, 135), col, 2.2)
	draw_line(Vector2(65, 89), Vector2(65, 135), col, 2.2)

	if not served_ice_types.is_empty():
		var glass_pos = Vector2(-5, 65)
		draw_line(glass_pos + Vector2(-10, -25), glass_pos + Vector2(-5, 0), Color(0, 0.96, 1.0, 1.0), 1.8)
		draw_line(glass_pos + Vector2(10, -25), glass_pos + Vector2(5, 0), Color(0, 0.96, 1.0, 1.0), 1.8)
		draw_line(glass_pos + Vector2(-5, 0), glass_pos + Vector2(5, 0), Color(0, 0.96, 1.0, 1.0), 1.8)
		
		for i in range(served_ice_types.size()):
			var t = served_ice_types[i]
			var ice_col = ICE_COLORS[t % ICE_COLORS.size()]
			draw_circle(glass_pos + Vector2(0, -4 - (i * 9)), 6.5, ice_col)
			draw_arc(glass_pos + Vector2(0, -4 - (i * 9)), 6.5, 0, TAU, 8, Color(1,1,1,0.9), 0.8)

		if anim_state == "eat":
			draw_line(Vector2(15, 65), Vector2(0, 60), Color(1,1,0.9,1), 2.2)

	# 4. Floating Reward Particles (Hearts & Notes)
	for p in effect_particles:
		var p_pos = Vector2(35, -20) + p.pos
		var p_col = Color(1.0, 0.3, 0.8, p.alpha) if p.type == "heart" else Color(0.0, 0.96, 1.0, p.alpha)
		if p.type == "heart":
			draw_circle(p_pos + Vector2(-3, 0), 3.5, p_col)
			draw_circle(p_pos + Vector2(3, 0), 3.5, p_col)
			draw_polygon([p_pos + Vector2(-7, 0), p_pos + Vector2(7, 0), p_pos + Vector2(0, 9)], [p_col])
		else:
			draw_circle(p_pos, 3.5, p_col)
			draw_line(p_pos + Vector2(3, 0), p_pos + Vector2(3, -12), p_col, 1.8)
			draw_line(p_pos + Vector2(3, -12), p_pos + Vector2(8, -9), p_col, 1.8)

func draw_throne() -> void:
	var throne_col = Color(0.7, 0.3, 0.9, 0.9)
	draw_arc(Vector2(35, -5), 42, PI, TAU, 24, throne_col, 3.0)
	draw_line(Vector2(-5, 10), Vector2(-5, 75), throne_col, 2.5)
	draw_line(Vector2(75, 10), Vector2(75, 75), throne_col, 2.5)
	draw_circle(Vector2(-5, 75), 5, throne_col)
	draw_circle(Vector2(75, 75), 5, throne_col)

func draw_3_peak_tiara() -> void:
	var crown_col = Color(1.0, 0.85, 0.2, 1.0)
	draw_line(Vector2(22, -16), Vector2(48, -16), crown_col, 2.0)
	
	draw_line(Vector2(24, -16), Vector2(27, -26), crown_col, 2.2)
	draw_line(Vector2(27, -26), Vector2(30, -16), crown_col, 2.2)
	
	draw_line(Vector2(31, -16), Vector2(35, -32), crown_col, 2.5)
	draw_line(Vector2(35, -32), Vector2(39, -16), crown_col, 2.5)
	
	draw_line(Vector2(40, -16), Vector2(43, -26), crown_col, 2.2)
	draw_line(Vector2(43, -26), Vector2(46, -16), crown_col, 2.2)
	
	draw_circle(Vector2(27, -26), 2.2, Color(0, 1, 1, 1))
	draw_circle(Vector2(35, -32), 3.0, Color(1, 0, 1, 1))
	draw_circle(Vector2(43, -26), 2.2, Color(0, 1, 1, 1))

func draw_rugby_ear(ear_pos: Vector2, angle_deg: float, col: Color) -> void:
	draw_set_transform(ear_pos, deg_to_rad(angle_deg), Vector2.ONE)
	draw_rect(Rect2(-5, -18, 10, 36), Color(0,0,0,1))
	draw_rect(Rect2(-5, -18, 10, 36), col, false, 2.2)
	draw_rect(Rect2(-2.5, -13, 5, 24), Color(1, 0.8, 1, 1), false, 1.3)
	draw_set_transform_matrix(Transform2D.IDENTITY)
