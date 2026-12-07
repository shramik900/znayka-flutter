extends Node3D

const SUBJECTS := [
	{"name":"Математика","color":Color("#168CF5"),"kind":0},
	{"name":"Русский язык","color":Color("#A63DEB"),"kind":1},
	{"name":"Физика","color":Color("#25C95B"),"kind":2},
	{"name":"Химия","color":Color("#FF9D18"),"kind":3},
	{"name":"География","color":Color("#12BFC2"),"kind":4},
	{"name":"История","color":Color("#F59A17"),"kind":5},
	{"name":"Информатика","color":Color("#20BE64"),"kind":6},
	{"name":"Татарский язык","color":Color("#E83B9D"),"kind":7},
	{"name":"Татарская литература","color":Color("#9D43DB"),"kind":8},
	{"name":"Биология","color":Color("#137EEA"),"kind":9}
]
const NAV := ["Главная","Школа","Классы","Олимпиады","Экзамены","Игры","Мир открытий","Настройки","Помощь"]
var camera: Camera3D
var root_world: Node3D
var selected_class := 5
var is_landscape := false
var last_size := Vector2.ZERO
var clickable: Array[Area3D] = []
var mascot_animations: Array[Dictionary] = []

func _ready() -> void:
	_build_world()
	_layout_scene()
	get_viewport().size_changed.connect(_on_viewport_changed)

func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in range(clickable.size()):
		var node := clickable[i]
		if is_instance_valid(node):
			node.position.y += sin(t * 1.25 + i * 0.7) * delta * 0.035
	_update_mascot_animations(delta)

func _on_viewport_changed() -> void:
	if get_viewport().get_visible_rect().size != last_size:
		_layout_scene()

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#1876D8")
	sky_mat.sky_horizon_color = Color("#9BD8FF")
	sky_mat.ground_bottom_color = Color("#D5F0FF")
	sky_mat.ground_horizon_color = Color("#B5E5FF")
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#B8D9FF")
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -25, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 26)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 15
	add_child(camera)
	camera.current = true

	# Объёмные облака и парящие острова — геометрия, не плоские картинки.
	for i in range(7):
		var cloud := _sphere(Color("#FFFFFF"), Vector3(1.0 + (i % 3) * 0.35, 0.32, 0.45), Vector3(-9.0 + i * 3.0, 5.8 + sin(i) * 1.1, -3.0))
		cloud.name = "Cloud3D_%d" % i
	for i in range(3):
		var island := _box(Color("#57B66D"), Vector3(1.4, 0.25, 1.1), Vector3(-7.0 + i * 7.0, 6.7 + (i % 2), -2.0))
		_sphere(Color("#4B9EED"), Vector3(0.35, 0.35, 0.35), Vector3(-7.0 + i * 7.0, 7.15 + (i % 2), -2.0))

func _layout_scene() -> void:
	last_size = get_viewport().get_visible_rect().size
	is_landscape = last_size.x > last_size.y
	var h := 15.0 if is_landscape else 25.0
	camera.size = h
	camera.position = Vector3(0, 0, 28)
	for child in get_children():
		if child.name.begins_with("UI3D_"):
			child.queue_free()
	clickable.clear()
	mascot_animations.clear()
	if is_landscape:
		_build_landscape(h)
	else:
		_build_portrait(h)

func _build_landscape(h: float) -> void:
	var w := h * last_size.x / maxf(last_size.y, 1.0)
	_panel("UI3D_sidebar", Vector3(-w * 0.405, 0, 0), Vector3(w * 0.18, h * 0.94, 0.42), Color("#E9F7FF"))
	_text("Знайка", Vector3(-w * 0.405, h * 0.39, 0.5), 0.72, Color("#0755B9"))
	_text("Учись. Играй. Развивайся!", Vector3(-w * 0.405, h * 0.335, 0.5), 0.19, Color("#17447A"))
	_book_logo(Vector3(-w * 0.405, h * 0.43, 0.8))
	for i in range(NAV.size()):
		var y := h * 0.245 - i * h * 0.075
		_button3d("nav_" + str(i), NAV[i], Vector3(-w * 0.405, y, 0.8), Vector2(w * 0.155, h * 0.059), Color("#FFFFFF"), Color("#123B79"), "nav:" + str(i), 0.25)

	_panel("UI3D_welcome", Vector3(-w * 0.025, h * 0.36, -0.4), Vector3(w * 0.49, h * 0.19, 0.3), Color("#CBEAFF"))
	_text("Привет, Знайка!", Vector3(-w * 0.025, h * 0.385, 0.2), 0.62, Color("#092E8C"))
	_text("Сегодня отличный день для новых открытий!", Vector3(-w * 0.025, h * 0.325, 0.2), 0.25, Color("#123C7B"))
	_spawn_mascot_pair(Vector3(-w * 0.025, h * 0.105, 0.1), 0.68)
	_button3d("start_learning", "▶  Начать обучение", Vector3(-w * 0.025, h * 0.215, 1.0), Vector2(w * 0.26, h * 0.085), Color("#FF9A00"), Color.WHITE, "start", 0.43)

	var tile_w := w * 0.105
	var gap := w * 0.012
	var start_x := -w * 0.27
	for i in range(10):
		var col := i % 5
		var row := i / 5
		var pos := Vector3(start_x + col * (tile_w + gap), h * 0.005 - row * h * 0.19, 0.5)
		_subject_tile(SUBJECTS[i], pos, Vector2(tile_w, h * 0.16))
	for i in range(3):
		var labels := ["Олимпиады и соревнования","Игровые задания","Развивающие игры"]
		var colors := [Color("#7A22D7"),Color("#12AD43"),Color("#F18A05")]
		var x := -w * 0.18 + i * w * 0.18
		_button3d("bottom_" + str(i), labels[i], Vector3(x, -h * 0.405, 1.0), Vector2(w * 0.17, h * 0.13), colors[i], Color.WHITE, "bottom:" + str(i), 0.27)

	_panel("UI3D_profile", Vector3(w * 0.405, h * 0.30, 0), Vector3(w * 0.17, h * 0.37, 0.4), Color("#E8F6FF"))
	_text("Иван", Vector3(w * 0.405, h * 0.39, 0.5), 0.44, Color("#092E8C"))
	_text("%d класс  ▾" % selected_class, Vector3(w * 0.405, h * 0.335, 0.5), 0.25, Color("#17447A"))
	_text("Очки: 1280   +50", Vector3(w * 0.405, h * 0.25, 0.5), 0.38, Color("#17447A"))
	_text("Успеваемость: 85%", Vector3(w * 0.405, h * 0.18, 0.5), 0.36, Color("#17447A"))
	_panel("UI3D_progress", Vector3(w * 0.405, -h * 0.19, 0), Vector3(w * 0.17, h * 0.48, 0.4), Color("#E8F6FF"))
	_text("Твой прогресс", Vector3(w * 0.405, -h * 0.04, 0.5), 0.37, Color("#092E8C"))
	_torus(Vector3(w * 0.405, -h * 0.19, 0.65), 0.52, Color("#18B7E8"))
	_text("78%", Vector3(w * 0.405, -h * 0.20, 0.8), 0.48, Color("#092E8C"))
	_text("Твои достижения", Vector3(w * 0.405, -h * 0.34, 0.5), 0.31, Color("#092E8C"))
	_text("Награды и достижения", Vector3(w * 0.405, -h * 0.405, 0.5), 0.4, Color("#E99A16"))

func _build_portrait(h: float) -> void:
	var w := h * last_size.x / maxf(last_size.y, 1.0)
	_text("Знайка", Vector3(0, h * 0.455, 0.8), 0.65, Color("#0755B9"))
	_button3d("drawer", "Меню", Vector3(-w * 0.40, h * 0.455, 1.0), Vector2(w * 0.13, h * 0.065), Color("#FFFFFF"), Color("#123B79"), "drawer", 0.3)
	_button3d("profile_small", "Иван · %d класс · 1280 очков" % selected_class, Vector3(w * 0.15, h * 0.455, 1.0), Vector2(w * 0.42, h * 0.065), Color("#E9F6FF"), Color("#123B79"), "profile", 0.24)
	_panel("UI3D_welcome", Vector3(0, h * 0.345, 0), Vector3(w * 0.9, h * 0.12, 0.3), Color("#CBEAFF"))
	_text("Привет, Знайка!", Vector3(0, h * 0.365, 0.5), 0.48, Color("#092E8C"))
	_spawn_mascot_pair(Vector3(0, h * 0.19, 0.5), 0.42)
	_button3d("start_learning", "▶  Начать обучение", Vector3(0, h * 0.10, 1), Vector2(w * 0.72, h * 0.055), Color("#FF9900"), Color.WHITE, "start", 0.35)
	for i in range(10):
		var col := i % 2
		var row := i / 2
		var x := (-0.25 if col == 0 else 0.25) * w
		var y := h * 0.015 - row * h * 0.09
		_subject_tile(SUBJECTS[i], Vector3(x, y, 0.8), Vector2(w * 0.43, h * 0.078))
	for i in range(3):
		var labels := ["Олимпиады и соревнования","Игровые задания","Развивающие игры"]
		var colors := [Color("#7A22D7"),Color("#12AD43"),Color("#F18A05")]
		_button3d("bottom_" + str(i), labels[i], Vector3(0, -h * 0.39 - i * h * 0.07, 1), Vector2(w * 0.86, h * 0.06), colors[i], Color.WHITE, "bottom:" + str(i), 0.24)

func _panel(n: String, p: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = "UI3D_" + n
	node.mesh = mesh
	node.position = p
	node.material_override = _mat(color, 0.12, 0.0)
	add_child(node)

func _box(color: Color, size: Vector3, pos: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color, 0.0, 0.0)
	add_child(node)
	return node

func _sphere(color: Color, scale: Vector3, pos: Vector3) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.scale = scale
	node.position = pos
	node.material_override = _mat(color, 0.0, 0.0)
	add_child(node)
	return node

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.27 if roughness == 0.0 else roughness
	material.clearcoat_enabled = true
	material.clearcoat = 0.7
	return material

func _text(value: String, pos: Vector3, size: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.name = "UI3D_Label"
	label.text = value
	label.position = pos
	label.font_size = int(64.0 * size)
	label.pixel_size = 0.006
	label.modulate = color
	label.outline_size = 8
	label.outline_modulate = Color("#FFFFFF")
	add_child(label)
	return label

func _button3d(n: String, title: String, pos: Vector3, size: Vector2, bg: Color, fg: Color, action: String, font_scale: float) -> void:
	var area := Area3D.new()
	area.name = "UI3D_" + n
	area.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, size.y, 0.6)
	collision.shape = shape
	area.add_child(collision)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, size.y, 0.24)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = _mat(bg, 0.1, 0.18)
	area.add_child(visual)
	var label := Label3D.new()
	label.text = title
	label.font_size = maxi(18, int(52 * font_scale))
	label.pixel_size = 0.006
	label.position.z = 0.15
	label.modulate = fg
	label.outline_size = 5
	label.outline_modulate = bg.darkened(0.35)
	area.add_child(label)
	area.input_event.connect(_on_button_input.bind(action, area))
	add_child(area)
	clickable.append(area)

func _on_button_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape: int, action: String, area: Area3D) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_activate(action, area)
	elif event is InputEventScreenTouch and event.pressed:
		_activate(action, area)

func _activate(action: String, area: Area3D) -> void:
	if action.begins_with("subject:"):
		area.scale = Vector3.ONE * 0.94
		print("Открыть предмет: ", action.trim_prefix("subject:"))
	elif action == "start":
		print("Начать обучение")
	elif action == "drawer":
		print("Открыть меню")
	elif action.begins_with("nav:"):
		print("Навигация: ", NAV[int(action.get_slice(":", 1))])
	else:
		print("Открыть раздел: ", action)

func _subject_tile(subject: Dictionary, pos: Vector3, size: Vector2) -> void:
	var area := Area3D.new()
	area.name = "UI3D_Subject_" + str(subject.name)
	area.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, size.y, 0.65)
	collision.shape = shape
	area.add_child(collision)
	var base := BoxMesh.new()
	base.size = Vector3(size.x, size.y, 0.3)
	var tile := MeshInstance3D.new()
	tile.mesh = base
	tile.material_override = _mat(subject.color, 0.18, 0.2)
	area.add_child(tile)
	var pedestal := CylinderMesh.new()
	pedestal.top_radius = size.x * 0.48
	pedestal.bottom_radius = size.x * 0.52
	pedestal.height = 0.12
	var stand := MeshInstance3D.new()
	stand.mesh = pedestal
	stand.position.y = -size.y * 0.48
	stand.position.z = 0.18
	stand.material_override = _mat(subject.color.lightened(0.28), 0.28, 0.2)
	area.add_child(stand)
	var icon := Label3D.new()
	icon.text = ["М","Я","Ф","Х","Г","И","К","Т","Л","Б"][int(subject.kind)]
	icon.font_size = 70 if is_landscape else 52
	icon.position.y = size.y * 0.10
	icon.position.z = 0.22
	icon.modulate = Color.WHITE
	area.add_child(icon)
	var label := Label3D.new()
	label.text = str(subject.name)
	label.font_size = 25 if is_landscape else 19
	label.position.y = -size.y * 0.30
	label.position.z = 0.23
	label.modulate = Color.WHITE
	label.outline_size = 7
	label.outline_modulate = subject.color.darkened(0.5)
	area.add_child(label)
	area.input_event.connect(_on_subject_input.bind(str(subject.name)))
	add_child(area)

func _on_subject_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape: int, subject: String) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		print("Выбран предмет: ", subject)

func _book_logo(pos: Vector3) -> void:
	_box(Color("#F8FBFF"), Vector3(1.5, 0.12, 0.7), pos)
	_box(Color("#E9B849"), Vector3(0.08, 0.18, 0.72), pos + Vector3(0, 0.12, 0))

func _spawn_mascot_pair(center: Vector3, model_scale: float) -> void:
	_spawn_animated_animal("res://assets/models/Corgi.glb", center + Vector3(-0.78 * model_scale, 0.0, 0.0), model_scale, "Corgi")
	_spawn_animated_animal("res://assets/models/Duck.glb", center + Vector3(0.78 * model_scale, -0.08, 0.05), model_scale * 0.82, "Duck")

func _spawn_animated_animal(path: String, pos: Vector3, model_scale: float, model_name: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Бесплатная 3D-модель не найдена: " + path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("Не удалось загрузить GLB: " + path)
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("GLB не содержит корневой Node3D: " + path)
		return
	instance.name = "UI3D_Mascot_" + model_name
	instance.position = pos
	instance.scale = Vector3.ONE * model_scale
	add_child(instance)
	var player := _find_animation_player(instance)
	if player == null:
		_animate_fallback(instance)
		push_warning("В модели %s нет AnimationPlayer; включена мягкая Tween-анимация." % model_name)
		return
	var animation_name := ""
	for candidate in player.get_animation_list():
		if candidate != "RESET":
			animation_name = candidate
			break
	if animation_name.is_empty():
		_animate_fallback(instance)
		return
	# Gobkit packs actions into a baked 24-fps track. Scrub only idle and walk ranges.
	player.play(animation_name)
	player.speed_scale = 0.0
	player.seek(0.0, true)
	mascot_animations.append({"player": player, "elapsed": 0.0})
	var float_tween := create_tween().set_loops()
	float_tween.tween_property(instance, "position:y", pos.y + 0.10, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	float_tween.tween_property(instance, "position:y", pos.y, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _update_mascot_animations(delta: float) -> void:
	for entry in mascot_animations:
		var player: AnimationPlayer = entry["player"]
		if not is_instance_valid(player):
			continue
		entry["elapsed"] = float(entry["elapsed"]) + delta
		var cycle_time: float = fposmod(float(entry["elapsed"]), 7.0)
		var frame: float
		if cycle_time < 5.0:
			frame = fposmod(cycle_time * 24.0, 30.0)
		else:
			frame = 90.0 + fposmod((cycle_time - 5.0) * 24.0, 30.0)
		player.seek(frame / 24.0, true)

func _animate_fallback(node: Node3D) -> void:
	var start_y := node.position.y
	var tween := create_tween().set_loops()
	tween.tween_property(node, "position:y", start_y + 0.12, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "position:y", start_y, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _torus(pos: Vector3, radius: float, color: Color) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius * 0.72
	mesh.outer_radius = radius
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color, 0.3, 0.18)
	add_child(node)
