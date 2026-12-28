extends Node2D

enum GameState { TITLE, LOADING, GAME, GAMEOVER }
var current_state: GameState = GameState.TITLE

# Game variables
var score: int = 0
var high_score: int = 0
var carrots: int = 5
var stacked_ice_types: Array = [] # Array of flavor type ints (0..3)

# Falling ice array: { lane: int, y: float, type: int }
var falling_ices: Array = []
var ice_drop_timer: float = 0.0
var ice_drop_interval: float = 1.8

# Loading progress
var loading_progress: float = 0.0
var loading_step_text: String = "うさぎたちを よびだし中..."

# Audio-driven 3/4 Waltz Beat Sync (BPM 110)
const BPM: float = 110.0
const BEAT_OFFSET: float = -0.05 # Audio latency tuning (seconds)
var current_beat: int = 0 # 0 (Beat 1: Zun), 1 (Beat 2: Cha), 2 (Beat 3: Cha)
var last_beat_index: int = -1
var midi_player: Node = null

# Standard AudioStreamPlayers for SFX
var sfx_catch: AudioStreamPlayer
var sfx_drop: AudioStreamPlayer
var sfx_princess: AudioStreamPlayer
var sfx_gameover: AudioStreamPlayer
var sfx_move: AudioStreamPlayer

# References
@onready var subordinate_rabbits: Node2D = $SubordinateRabbits
@onready var chef_rabbit: Node2D = $ChefRabbit
@onready var rabbit_princess: Node2D = $RabbitPrincess
@onready var game_draw_layer: Node2D = $GameDrawLayer

# UI Nodes
var ui_layer: Control
var title_panel: Control
var loading_panel: Control
var game_ui: Control
var gameover_panel: Control
var howto_popup: Control

func _ready() -> void:
	setup_midi_player()
	setup_sfx()
	setup_ui()
	change_state(GameState.TITLE)

func setup_midi_player() -> void:
	var player_scene = load("res://addons/clef/demo/midi_stream_player.tscn")
	if player_scene:
		midi_player = player_scene.instantiate()
		midi_player.soundfont = "res://addons/clef/sound_front/GeneralUser-GS.sf2"
		
		var json_file = FileAccess.open("res://waltz_bgm.json", FileAccess.READ)
		if json_file:
			var json_text = json_file.get_as_text()
			var midi_res = MidiResource.new()
			if midi_res.from_json_string(json_text):
				midi_player.midi_resource = midi_res
				print("[Usa-Ice] Audio-driven Waltz BGM loaded successfully!")
		
		midi_player.loop = true
		midi_player.volume_db = -3.0
		add_child(midi_player)

func setup_sfx() -> void:
	sfx_catch = AudioStreamPlayer.new()
	sfx_catch.stream = load("res://audio/se_catch.ogg")
	add_child(sfx_catch)

	sfx_drop = AudioStreamPlayer.new()
	sfx_drop.stream = load("res://audio/se_drop.ogg")
	add_child(sfx_drop)

	sfx_princess = AudioStreamPlayer.new()
	sfx_princess.stream = load("res://audio/se_princess_happy.ogg")
	add_child(sfx_princess)

	sfx_gameover = AudioStreamPlayer.new()
	sfx_gameover.stream = load("res://audio/se_gameover.ogg")
	add_child(sfx_gameover)

	sfx_move = AudioStreamPlayer.new()
	sfx_move.stream = load("res://audio/se_move.ogg")
	sfx_move.volume_db = -8.0
	add_child(sfx_move)

func play_sfx(player: AudioStreamPlayer) -> void:
	if player and player.stream:
		if player.playing:
			player.stop()
		player.play()

func trigger_beat_attack() -> void:
	if current_beat == 0:
		if subordinate_rabbits and subordinate_rabbits.has_method("on_beat_one"):
			subordinate_rabbits.on_beat_one()
		if chef_rabbit and chef_rabbit.has_method("on_beat_one"):
			chef_rabbit.on_beat_one()
		if rabbit_princess and rabbit_princess.has_method("on_beat_one"):
			rabbit_princess.on_beat_one()
	elif current_beat == 1:
		if subordinate_rabbits and subordinate_rabbits.has_method("on_beat_two"):
			subordinate_rabbits.on_beat_two()
		if chef_rabbit and chef_rabbit.has_method("on_beat_two"):
			chef_rabbit.on_beat_two()
		if rabbit_princess and rabbit_princess.has_method("on_beat_two"):
			rabbit_princess.on_beat_two()
	else:
		if subordinate_rabbits and subordinate_rabbits.has_method("on_beat_three"):
			subordinate_rabbits.on_beat_three()
		if chef_rabbit and chef_rabbit.has_method("on_beat_three"):
			chef_rabbit.on_beat_three()
		if rabbit_princess and rabbit_princess.has_method("on_beat_three"):
			rabbit_princess.on_beat_three()

func setup_ui() -> void:
	ui_layer = Control.new()
	ui_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(ui_layer)

	# 1. Title Screen Panel
	title_panel = Control.new()
	title_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(title_panel)

	var title_bg = ColorRect.new()
	title_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_bg.color = Color(0.02, 0.02, 0.06, 1.0)
	title_panel.add_child(title_bg)

	var title_label = Label.new()
	title_label.text = "うさあいす\nUsa-Ice"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.position = Vector2(100, 180)
	title_label.size = Vector2(400, 120)
	title_label.add_theme_font_size_override("font_size", 48)
	title_label.add_theme_color_override("font_color", Color(1, 0.47, 0.8, 1))
	title_panel.add_child(title_label)

	var start_btn = Button.new()
	start_btn.name = "StartButton"
	start_btn.text = "PRESS START"
	start_btn.position = Vector2(180, 430)
	start_btn.size = Vector2(240, 60)
	start_btn.add_theme_font_size_override("font_size", 22)
	start_btn.pressed.connect(_on_press_start)
	title_panel.add_child(start_btn)

	var howto_btn = Button.new()
	howto_btn.text = "おしながき / How to Play"
	howto_btn.position = Vector2(180, 520)
	howto_btn.size = Vector2(240, 45)
	howto_btn.pressed.connect(_on_howto_pressed)
	title_panel.add_child(howto_btn)

	var hi_score_label = Label.new()
	hi_score_label.name = "HiScoreLabel"
	hi_score_label.text = "HI-SCORE 00000"
	hi_score_label.position = Vector2(180, 650)
	hi_score_label.size = Vector2(240, 30)
	hi_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hi_score_label.add_theme_color_override("font_color", Color(0, 1, 1, 1))
	title_panel.add_child(hi_score_label)

	# How-to Popup (Z-index 100, fully opaque background, PanelContainer with StyleBoxFlat card)
	howto_popup = Control.new()
	howto_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	howto_popup.visible = false
	howto_popup.z_index = 100
	ui_layer.add_child(howto_popup)

	# Solid full-screen block to prevent interaction & background bleed
	var popup_blocker = ColorRect.new()
	popup_blocker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup_blocker.color = Color(0.01, 0.01, 0.03, 1.0)
	howto_popup.add_child(popup_blocker)

	# Cute neon-bordered card (Zabuton)
	var panel_container = PanelContainer.new()
	panel_container.position = Vector2(50, 70)
	panel_container.size = Vector2(500, 760)

	var stylebox = StyleBoxFlat.new()
	stylebox.bg_color = Color(0.05, 0.03, 0.10, 0.98)
	stylebox.border_color = Color(1.0, 0.4, 0.8, 0.95)
	stylebox.set_border_width_all(3)
	stylebox.set_corner_radius_all(20)
	stylebox.content_margin_left = 24
	stylebox.content_margin_right = 24
	stylebox.content_margin_top = 24
	stylebox.content_margin_bottom = 24
	panel_container.add_theme_stylebox_override("panel", stylebox)
	howto_popup.add_child(panel_container)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_container.add_child(vbox)

	var popup_text = Label.new()
	popup_text.text = "【あそびかた / Controls】\n\n[PC]\n・← / → キー または A / D キー:\n  おてつだい さん を さゆう に うごかす\n・SPACE / ENTER:\n  ゲーム スタート / けってい\n\n[スマホ・タブレット]\n・がめん ひだり を タッチ: ひだり に うごく\n・がめん みぎ を タッチ: みぎ に うごく\n\n【ルール】\nコック うさぎ が おとす アイス を\nパフェ グラス で 5こ キャッチ！\nうさぎひめ の テーブル に じどう で はこぶよ。\nゆか に おとすと 「にんじん」 が へるよ。"
	popup_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	popup_text.add_theme_font_size_override("font_size", 15)
	popup_text.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	vbox.add_child(popup_text)

	var close_btn = Button.new()
	close_btn.text = "とじる / Close"
	close_btn.custom_minimum_size = Vector2(160, 45)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_on_howto_closed)
	vbox.add_child(close_btn)

	# 2. Loading Screen Panel
	loading_panel = Control.new()
	loading_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	loading_panel.visible = false
	ui_layer.add_child(loading_panel)

	var load_bg = ColorRect.new()
	load_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	load_bg.color = Color(0.02, 0.02, 0.06, 1.0)
	loading_panel.add_child(load_bg)

	var load_title = Label.new()
	load_title.text = "LOADING..."
	load_title.position = Vector2(180, 300)
	load_title.size = Vector2(240, 40)
	load_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	load_title.add_theme_color_override("font_color", Color(0, 1, 1, 1))
	loading_panel.add_child(load_title)

	var progress_label = Label.new()
	progress_label.name = "ProgressLabel"
	progress_label.text = "0%"
	progress_label.position = Vector2(180, 370)
	progress_label.size = Vector2(240, 40)
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_label.add_theme_color_override("font_color", Color(1, 0.47, 0.8, 1))
	loading_panel.add_child(progress_label)

	var commentary_label = Label.new()
	commentary_label.name = "CommentaryLabel"
	commentary_label.text = "音楽とステップを ピタッと同期中..."
	commentary_label.position = Vector2(50, 450)
	commentary_label.size = Vector2(500, 50)
	commentary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	commentary_label.add_theme_color_override("font_color", Color(1, 1, 0.6, 1))
	loading_panel.add_child(commentary_label)

	# 3. Game UI Panel
	game_ui = Control.new()
	game_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_ui.visible = false
	ui_layer.add_child(game_ui)

	var score_title = Label.new()
	score_title.text = "SCORE"
	score_title.position = Vector2(430, 30)
	score_title.size = Vector2(150, 20)
	score_title.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	game_ui.add_child(score_title)

	var score_val = Label.new()
	score_val.name = "ScoreLabel"
	score_val.text = "00000"
	score_val.position = Vector2(430, 55)
	score_val.size = Vector2(150, 35)
	score_val.add_theme_font_size_override("font_size", 24)
	score_val.add_theme_color_override("font_color", Color(0, 1, 1, 1))
	game_ui.add_child(score_val)

	var carrot_title = Label.new()
	carrot_title.text = "NINJIN"
	carrot_title.position = Vector2(430, 110)
	carrot_title.size = Vector2(150, 20)
	carrot_title.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	game_ui.add_child(carrot_title)

	var carrots_val = Label.new()
	carrots_val.name = "CarrotsLabel"
	carrots_val.text = "🥕🥕🥕🥕🥕"
	carrots_val.position = Vector2(430, 135)
	carrots_val.size = Vector2(150, 30)
	carrots_val.add_theme_font_size_override("font_size", 16)
	game_ui.add_child(carrots_val)

	# Compact "もどる" button during gameplay in right zone
	var title_return_btn = Button.new()
	title_return_btn.text = "もどる"
	title_return_btn.position = Vector2(460, 185)
	title_return_btn.size = Vector2(100, 32)
	title_return_btn.add_theme_font_size_override("font_size", 14)
	title_return_btn.pressed.connect(func(): change_state(GameState.TITLE))
	game_ui.add_child(title_return_btn)

	var btn_left = Button.new()
	btn_left.text = "◀ LEFT"
	btn_left.position = Vector2(20, 810)
	btn_left.size = Vector2(180, 70)
	btn_left.pressed.connect(func(): move_player(-1))
	game_ui.add_child(btn_left)

	var btn_right = Button.new()
	btn_right.text = "RIGHT ▶"
	btn_right.position = Vector2(220, 810)
	btn_right.size = Vector2(180, 70)
	btn_right.pressed.connect(func(): move_player(1))
	game_ui.add_child(btn_right)

	# 4. GameOver Screen Panel
	gameover_panel = Control.new()
	gameover_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gameover_panel.visible = false
	ui_layer.add_child(gameover_panel)

	var go_bg = ColorRect.new()
	go_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	go_bg.color = Color(0.05, 0.02, 0.02, 0.9)
	gameover_panel.add_child(go_bg)

	var go_label = Label.new()
	go_label.text = "GAME OVER"
	go_label.position = Vector2(150, 250)
	go_label.size = Vector2(300, 50)
	go_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	go_label.add_theme_font_size_override("font_size", 36)
	go_label.add_theme_color_override("font_color", Color(1, 0.2, 0.3, 1))
	gameover_panel.add_child(go_label)

	var final_score_label = Label.new()
	final_score_label.name = "FinalScoreLabel"
	final_score_label.text = "SCORE: 0"
	final_score_label.position = Vector2(150, 330)
	final_score_label.size = Vector2(300, 40)
	final_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_score_label.add_theme_font_size_override("font_size", 22)
	final_score_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	gameover_panel.add_child(final_score_label)

	var title_btn = Button.new()
	title_btn.text = "TITLE へ戻る"
	title_btn.position = Vector2(200, 480)
	title_btn.size = Vector2(200, 50)
	title_btn.pressed.connect(func(): change_state(GameState.TITLE))
	gameover_panel.add_child(title_btn)

func _on_press_start() -> void:
	if current_state != GameState.TITLE:
		return
	var start_btn = title_panel.get_node_or_null("StartButton") as Button
	if start_btn:
		start_btn.disabled = true
	print("[Usa-Ice] Press Start clicked. Moving to LOADING.")
	change_state(GameState.LOADING)

func _on_howto_pressed() -> void:
	howto_popup.visible = true
	title_panel.visible = false

func _on_howto_closed() -> void:
	howto_popup.visible = false
	title_panel.visible = true

func change_state(new_state: GameState) -> void:
	current_state = new_state
	title_panel.visible = (current_state == GameState.TITLE)
	loading_panel.visible = (current_state == GameState.LOADING)
	game_ui.visible = (current_state == GameState.GAME)
	gameover_panel.visible = (current_state == GameState.GAMEOVER)

	if current_state == GameState.TITLE:
		var start_btn = title_panel.get_node_or_null("StartButton") as Button
		if start_btn:
			start_btn.disabled = false
		var hi_label = title_panel.get_node("HiScoreLabel") as Label
		if hi_label:
			hi_label.text = "HI-SCORE %05d" % high_score
		if midi_player and midi_player.has_method("stop"):
			midi_player.stop()
	elif current_state == GameState.LOADING:
		loading_progress = 0.0
		loading_step_text = "優雅なカノンとワルツを じゅんび中..."
		if midi_player:
			if midi_player.has_method("stop"):
				midi_player.stop()
			if midi_player.has_method("start_playback"):
				midi_player.start_playback()
	elif current_state == GameState.GAME:
		score = 0
		carrots = 5
		stacked_ice_types.clear()
		falling_ices.clear()
		ice_drop_timer = 0.0
		last_beat_index = -1
		current_beat = 0
		spawn_ice()
		print("[Usa-Ice] State changed to GAME. Initial ice spawned.")
		update_game_ui()
		if subordinate_rabbits and subordinate_rabbits.has_method("set_lane"):
			subordinate_rabbits.set_lane(2)
		if rabbit_princess and rabbit_princess.has_method("set_animation_state"):
			rabbit_princess.set_animation_state("idle")
	elif current_state == GameState.GAMEOVER:
		print("[Usa-Ice] Game Over. Final Score: %d" % score)
		play_sfx(sfx_gameover)
		if score > high_score:
			high_score = score
		var fs_label = gameover_panel.get_node("FinalScoreLabel") as Label
		if fs_label:
			fs_label.text = "SCORE: %d" % score
		if rabbit_princess and rabbit_princess.has_method("set_animation_state"):
			rabbit_princess.set_animation_state("sad")
		if midi_player and midi_player.has_method("stop"):
			midi_player.stop()

func move_player(dir: int) -> void:
	if current_state != GameState.GAME:
		return
	if subordinate_rabbits and subordinate_rabbits.has_method("set_lane"):
		var new_lane = subordinate_rabbits.current_lane + dir
		subordinate_rabbits.set_lane(new_lane)
		play_sfx(sfx_move)

func _input(event: InputEvent) -> void:
	if current_state == GameState.TITLE and not howto_popup.visible:
		if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER)):
			_on_press_start()
	elif current_state == GameState.GAME:
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_LEFT or event.keycode == KEY_A:
				move_player(-1)
			elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
				move_player(1)
			elif event.keycode == KEY_ESCAPE or event.keycode == KEY_BACKSPACE:
				change_state(GameState.TITLE)
	elif current_state == GameState.GAMEOVER:
		if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER)):
			change_state(GameState.TITLE)

func _process(delta: float) -> void:
	# Audio-driven beat synchronization
	if (current_state == GameState.GAME or current_state == GameState.LOADING) and midi_player and midi_player.has_method("get_playback_position"):
		var time_pos = midi_player.get_playback_position() + BEAT_OFFSET
		if time_pos >= 0.0:
			var beats_float = time_pos * (BPM / 60.0)
			var beat_idx = int(floor(beats_float))
			var new_beat = beat_idx % 3
			
			if beat_idx != last_beat_index:
				last_beat_index = beat_idx
				current_beat = new_beat
				trigger_beat_attack()

	if current_state == GameState.LOADING:
		loading_progress += delta * 45.0
		if loading_progress >= 100.0:
			loading_progress = 100.0
			change_state(GameState.GAME)
		
		if loading_progress < 25:
			loading_step_text = "音楽とステップを 同期中..."
		elif loading_progress < 50:
			loading_step_text = "チェンバロの響きを 合わせてるよ..."
		elif loading_progress < 75:
			loading_step_text = "3拍子のワルツステップ中..."
		else:
			loading_step_text = "じゅんび できたよ！"
		
		var p_label = loading_panel.get_node("ProgressLabel") as Label
		var c_label = loading_panel.get_node("CommentaryLabel") as Label
		if p_label: p_label.text = "%d%%" % int(loading_progress)
		if c_label: c_label.text = loading_step_text

	elif current_state == GameState.GAME:
		ice_drop_timer += delta
		if ice_drop_timer >= ice_drop_interval:
			ice_drop_timer = 0.0
			spawn_ice()

		var speed = 150.0
		for i in range(falling_ices.size() - 1, -1, -1):
			var ice = falling_ices[i]
			ice.y += speed * delta
			
			# Dynamic catch Y threshold based on current stack height (top of stacked ices)
			var catch_y = 750.0 - (stacked_ice_types.size() * 12.0)
			if ice.y >= catch_y - 12.0 and ice.y <= catch_y + 12.0:
				if subordinate_rabbits and ice.lane == subordinate_rabbits.current_lane:
					subordinate_rabbits.set_animation_state("catch")
					stacked_ice_types.append(ice.type)
					score += 100
					play_sfx(sfx_catch)
					falling_ices.remove_at(i)
					
					if stacked_ice_types.size() >= 5:
						score += 500
						play_sfx(sfx_princess)
						var served_parfait = stacked_ice_types.duplicate()
						stacked_ice_types.clear()
						if rabbit_princess and rabbit_princess.has_method("serve_parfait"):
							rabbit_princess.serve_parfait(served_parfait)
					update_game_ui()
					continue
			
			if ice.y >= 850:
				if subordinate_rabbits:
					subordinate_rabbits.set_animation_state("miss")
				carrots -= 1
				play_sfx(sfx_drop)
				falling_ices.remove_at(i)
				update_game_ui()
				
				if carrots <= 0:
					change_state(GameState.GAMEOVER)
				continue

		queue_redraw()

func spawn_ice() -> void:
	var lane = randi() % 5
	if chef_rabbit:
		chef_rabbit.set_lane(lane)
		chef_rabbit.set_animation_state("drop")
	var ice = { "lane": lane, "y": 180.0, "type": randi() % 4 }
	falling_ices.append(ice)

func update_game_ui() -> void:
	var s_label = game_ui.get_node("ScoreLabel") as Label
	var c_label = game_ui.get_node("CarrotsLabel") as Label
	if s_label: s_label.text = "%05d" % score
	if c_label:
		var carrot_str = ""
		for i in range(carrots):
			carrot_str += "🥕"
		c_label.text = carrot_str
