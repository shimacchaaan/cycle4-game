extends Node2D
class_name GameDrawLayer

var main_node: Node2D = null

func _ready() -> void:
	main_node = get_parent() as Node2D
	z_index = 10 # Ensure high visibility in front of background

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if not main_node or not ("current_state" in main_node) or main_node.current_state != main_node.GameState.GAME:
		return

	var beat = main_node.current_beat if "current_beat" in main_node else 0

	# 1. Draw 5 background dancers in the Right Zone compactly above Rabbit Princess (Y: 220..430)
	draw_right_zone_dancers(beat)

	# 2. Draw dividing line between action area (width 420) and right dining zone
	draw_line(Vector2(420, 0), Vector2(420, 900), Color(0.4, 0.4, 0.8, 1.0), 3.0)

	# 3. Draw 5 lanes & floor glowing dots
	const LANE_X = [70, 145, 220, 295, 370]
	for i in range(5):
		var x = LANE_X[i]
		var y = 180.0
		while y < 750.0:
			draw_line(Vector2(x, y), Vector2(x, y + 12), Color(0.25, 0.25, 0.5, 0.4), 1.5)
			y += 24
		
		var dot_radius = 8.0 if beat != 0 else 11.0
		draw_circle(Vector2(x, 820), dot_radius, Color(0.0, 0.96, 1.0, 1.0))
		draw_arc(Vector2(x, 820), dot_radius, 0, TAU, 12, Color(1, 1, 1, 1.0), 2.0)

	# 4. Draw falling ices
	if "falling_ices" in main_node:
		for ice in main_node.falling_ices:
			var x = LANE_X[ice.lane]
			var ice_colors = [
				Color(1.0, 0.3, 0.6, 1.0), # Strawberry
				Color(0.0, 1.0, 0.65, 1.0), # Choco Mint
				Color(1.0, 0.5, 0.2, 1.0), # Choco
				Color(1.0, 0.97, 0.9, 1.0) # Cookie & Cream
			]
			var col = ice_colors[ice.type % ice_colors.size()]
			draw_circle(Vector2(x, ice.y), 14, col)
			draw_arc(Vector2(x, ice.y), 14, 0, TAU, 12, Color(1,1,1,1), 2.0)

	# 5. Draw stacked ices in glass with their exact flavor colors
	if "subordinate_rabbits" in main_node and main_node.subordinate_rabbits and "stacked_ice_types" in main_node:
		var base_x = LANE_X[main_node.subordinate_rabbits.current_lane]
		var ice_colors = [
			Color(1.0, 0.3, 0.6, 1.0), # Strawberry
			Color(0.0, 1.0, 0.65, 1.0), # Choco Mint
			Color(1.0, 0.5, 0.2, 1.0), # Choco
			Color(1.0, 0.97, 0.9, 1.0) # Cookie & Cream
		]
		for i in range(main_node.stacked_ice_types.size()):
			var ice_type = main_node.stacked_ice_types[i]
			var col = ice_colors[ice_type % ice_colors.size()]
			draw_circle(Vector2(base_x, 740 - (i * 12)), 9, col)
			draw_arc(Vector2(base_x, 740 - (i * 12)), 9, 0, TAU, 10, Color(1, 1, 1, 0.9), 1.0)

func draw_right_zone_dancers(beat: int) -> void:
	# Right Zone Staggered Layout (Y: 220 ~ 420, well above Rabbit Princess at Y=560)
	draw_milk_bottle(Vector2(460, 220), beat)
	draw_upgraded_chocolate_bar(Vector2(530, 270), beat)
	draw_cookie(Vector2(465, 320), beat)
	draw_strawberry(Vector2(535, 370), beat)
	draw_spoon(Vector2(500, 420), beat)

func get_beat_transform(beat: int) -> Transform2D:
	var rot = 0.0
	var scl = Vector2(0.8, 0.8) # Compact 0.8x scale
	if beat == 0:
		scl = Vector2(0.8 * 1.08, 0.8 * 0.92) # 1拍目：縦縮み
	elif beat == 1:
		rot = 0.08 # 2拍目：右傾き
	elif beat == 2:
		rot = -0.08 # 3拍目：左傾き
	return Transform2D(rot, scl)

func draw_milk_bottle(pos: Vector2, beat: int) -> void:
	var col = Color(0.0, 0.96, 1.0, 0.95)
	var xform = get_beat_transform(beat)
	draw_set_transform_matrix(Transform2D(0, pos) * xform)
	draw_rect(Rect2(-8, -20, 16, 40), col, false, 2.0)
	draw_rect(Rect2(-5, -28, 10, 8), col, false, 2.0)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func draw_cookie(pos: Vector2, beat: int) -> void:
	var col = Color(0.3, 0.8, 1.0, 0.95)
	var xform = get_beat_transform(beat)
	draw_set_transform_matrix(Transform2D(0, pos) * xform)
	draw_circle(Vector2.ZERO, 15, col)
	draw_arc(Vector2.ZERO, 15, 0, TAU, 12, Color(1, 1, 1, 0.9), 2.0)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func draw_strawberry(pos: Vector2, beat: int) -> void:
	var col = Color(1.0, 0.3, 0.5, 0.95)
	var xform = get_beat_transform(beat)
	draw_set_transform_matrix(Transform2D(0, pos) * xform)
	draw_circle(Vector2.ZERO, 14, col)
	draw_line(Vector2(0, -14), Vector2(0, -22), Color(0.0, 1.0, 0.4, 0.95), 2.5)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func draw_spoon(pos: Vector2, beat: int) -> void:
	var col = Color(1.0, 0.9, 0.2, 0.95)
	var xform = get_beat_transform(beat)
	draw_set_transform_matrix(Transform2D(0, pos) * xform)
	draw_line(Vector2(0, -20), Vector2(0, 20), col, 2.0)
	draw_circle(Vector2(0, -20), 7, col)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func draw_upgraded_chocolate_bar(pos: Vector2, beat: int) -> void:
	var col = Color(0.8, 0.4, 1.0, 0.95)
	var brown_col = Color(0.9, 0.5, 0.2, 0.95)
	
	var xform = get_beat_transform(beat)
	draw_set_transform_matrix(Transform2D(0, pos) * xform)
	
	var rect = Rect2(-18, -24, 36, 48)
	draw_rect(rect, col, false, 2.0)
	
	var block_w = 12.0
	var block_h = 16.0
	for r in range(3):
		for c in range(3):
			var bx = -18.0 + c * block_w + 1.5
			var by = -24.0 + r * block_h + 1.5
			var b_rect = Rect2(bx, by, block_w - 3.0, block_h - 3.0)
			draw_rect(b_rect, brown_col, false, 1.5)
			draw_line(b_rect.position + Vector2(2, 2), b_rect.position + Vector2(b_rect.size.x - 2, 2), Color(1, 1, 1, 0.6), 1.0)
			draw_line(b_rect.position + Vector2(2, 2), b_rect.position + Vector2(2, b_rect.size.y - 2), Color(1, 1, 1, 0.6), 1.0)

	draw_line(Vector2(10, -24), Vector2(18, -16), col, 2.5)
	draw_circle(Vector2(14, -19), 3.5, Color(1.0, 0.9, 1.0, 1.0))

	draw_set_transform_matrix(Transform2D.IDENTITY)
