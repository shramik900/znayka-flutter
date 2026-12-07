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
	_update_mascot_animations(delta)

func _unhandled_input(event: InputEvent) -> void:
	var screen_position := Vector2.ZERO
	var pressed := false
	if event is InputEventScreenTouch:
		screen_position = event.position
		pressed = event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		screen_position = event.position
		pressed = event.pressed
	if not pressed or camera == null:
		return
	var ray_origin := camera.project_ray_origin(screen_position)
	var ray_end := ray_origin + camera.project_ray_normal(screen_position) * 100.0
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var target := hit.get("collider") as Area3D
	if target == null:
		return
	if target.has_meta("mascot"):
		_play_mascot_action(target.get_meta("mascot") as Node3D)
	elif target.has_meta("action"):
		_activate(str(target.get_meta("action")), target)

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
	environment.ambient_light_color = Color("#D9EAFF")
	environment.ambient_light_energy = 0.95
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 36.0
	add_child(sun)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-6.0, 3.5, 8.0)
	fill_light.light_color = Color("#B8DCFF")
	fill_light.light_energy = 0.7
	fill_light.omni_range = 24.0
	add_child(fill_light)

	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(7.0, 2.5, -4.0)
	rim_light.light_color = Color("#FFDDA6")
	rim_light.light_energy = 1.1
	rim_light.omni_range = 20.0
	add_child(rim_light)

	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 26)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 15
	add_child(camera)
	camera.current = true

	# Парящие острова с травяной кромкой, каменным основанием и мягкими облаками.
	for i in range(8):
		var cloud := _sphere(Color("#FFFFFF"), Vector3(1.1 + (i % 3) * 0.42, 0.28, 0.5), Vector3(-10.0 + i * 2.9, 6.0 + sin(float(i)) * 0.9, -4.0))
		cloud.name = "Cloud3D_%d" % i
	for i in range(3):
		_build_floating_island(-7.0 + i * 7.0, 6.8 + (i % 2), -2.5, 1.0 + (i % 2) * 0.18)

func _layout_scene() -> void:
	last_size = get_viewport().get_visible_rect().size
	is_landscape = last_size.x > last_size.y
	var h := 15.0 if is_landscape else 25.0
	camera.size = h
	camera.position = Vector3(0, 0, 28)
	for child in get_children():
		if child.name.begins_with("UI3D_"):
			child.free()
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
	var shadow_mesh := BoxMesh.new()
	shadow_mesh.size = Vector3(size.x * 1.035, size.y * 1.035, size.z * 0.72)
	var shadow := MeshInstance3D.new()
	shadow.name = "UI3D_" + n + "_shadow"
	shadow.mesh = shadow_mesh
	shadow.position = p + Vector3(0.0, -0.07, -0.18)
	shadow.material_override = _mat(Color("#557DAA"), 0.0, 0.85)
	add_child(shadow)

	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = "UI3D_" + n
	node.mesh = mesh
	node.position = p
	node.material_override = _mat(color, 0.08, 0.2)
	add_child(node)

	var sheen_mesh := BoxMesh.new()
	sheen_mesh.size = Vector3(size.x * 0.92, maxf(0.025, size.y * 0.035), 0.018)
	var sheen := MeshInstance3D.new()
	sheen.name = "UI3D_" + n + "_sheen"
	sheen.mesh = sheen_mesh
	sheen.position = p + Vector3(0.0, size.y * 0.43, size.z * 0.5 + 0.012)
	sheen.material_override = _mat(Color("#FFFFFF", 0.36), 0.0, 0.12)
	add_child(sheen)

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
	material.roughness = clampf(roughness, 0.12, 0.92)
	material.clearcoat_enabled = true
	material.clearcoat = 0.82
	material.clearcoat_roughness = 0.16
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material

func _text(value: String, pos: Vector3, size: float, color: Color) -> Label3D:
	var label := Label3D.new()
	label.name = "UI3D_Label"
	label.text = value
	label.position = pos
	label.font_size = maxi(30, int(64.0 * size))
	label.pixel_size = 0.014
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
	var edge_mesh := BoxMesh.new()
	edge_mesh.size = Vector3(size.x * 1.035, size.y * 1.04, 0.14)
	var edge := MeshInstance3D.new()
	edge.mesh = edge_mesh
	edge.position.z = -0.13
	edge.material_override = _mat(bg.darkened(0.22), 0.12, 0.28)
	area.add_child(edge)
	var label := Label3D.new()
	label.text = title
	label.font_size = maxi(32, int(68 * font_scale))
	label.pixel_size = 0.014
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position.z = 0.15
	label.modulate = fg
	label.outline_size = 5
	label.outline_modulate = bg.darkened(0.35)
	area.add_child(label)
	area.set_meta("action", action)
	area.input_ray_pickable = true
	add_child(area)
	clickable.append(area)
	_animate_ui_entry(area, float(clickable.size() - 1) * 0.025)

func _on_button_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape: int, action: String, area: Area3D) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_activate(action, area)
	elif event is InputEventScreenTouch and event.pressed:
		_activate(action, area)

func _activate(action: String, area: Area3D) -> void:
	_press_feedback(area)
	if action == "drawer":
		_show_drawer()
	elif action == "close_drawer":
		_clear_named_nodes("UI3D_Drawer")
	elif action == "back":
		_clear_named_nodes("UI3D_Section")
	elif action.begins_with("subject:"):
		_open_section(action.trim_prefix("subject:"))
	elif action.begins_with("nav:"):
		var index := int(action.get_slice(":", 1))
		if index >= 0 and index < NAV.size():
			_open_section(NAV[index])
	elif action == "start":
		_open_section("Начать обучение")
	elif action.begins_with("bottom:"):
		var index := int(action.get_slice(":", 1))
		var titles := ["Олимпиады и соревнования", "Игровые задания", "Развивающие игры"]
		if index >= 0 and index < titles.size():
			_open_section(titles[index])
	else:
		_open_section(action)

func _clear_named_nodes(prefix: String) -> void:
	for child in get_children():
		if child.name.begins_with(prefix):
			child.free()

func _show_drawer() -> void:
	_clear_named_nodes("UI3D_Drawer")
	_clear_named_nodes("UI3D_Section")
	var h := 25.0
	var w := h * last_size.x / maxf(last_size.y, 1.0)
	_panel("UI3D_Drawer_Background", Vector3(-w * 0.22, 0.0, 2.4), Vector3(w * 0.52, h * 0.88, 0.55), Color("#EAF7FF"))
	_text("Разделы Знайки", Vector3(-w * 0.22, h * 0.36, 2.9), 0.46, Color("#0755B9")).name = "UI3D_Drawer_Title"
	for i in range(NAV.size()):
		var y := h * 0.27 - i * h * 0.071
		_button3d("Drawer_Item_" + str(i), NAV[i], Vector3(-w * 0.22, y, 3.1), Vector2(w * 0.43, h * 0.058), Color("#FFFFFF"), Color("#123B79"), "nav:" + str(i), 0.48)
	_button3d("Drawer_Close", "Закрыть", Vector3(-w * 0.22, -h * 0.34, 3.1), Vector2(w * 0.34, h * 0.06), Color("#D7E9FF"), Color("#123B79"), "close_drawer", 0.42)

func _open_section(title: String) -> void:
	_clear_named_nodes("UI3D_Drawer")
	_clear_named_nodes("UI3D_Section")
	var h := camera.size
	var w := h * last_size.x / maxf(last_size.y, 1.0)
	_panel("UI3D_Section_Background", Vector3(0.0, 0.0, 2.6), Vector3(w * 0.88, h * 0.72, 0.6), Color("#EAF7FF"))
	_text(title, Vector3(0.0, h * 0.20, 3.05), 0.58, Color("#0755B9")).name = "UI3D_Section_Title"
	_text("Раздел выбран. Учебные материалы и задания подключаются следующим этапом.", Vector3(0.0, h * 0.04, 3.05), 0.25, Color("#17447A")).name = "UI3D_Section_Description"
	_button3d("Section_Back", "Вернуться на главную", Vector3(0.0, -h * 0.19, 3.1), Vector2(w * 0.52, h * 0.085), Color("#168CF5"), Color.WHITE, "back", 0.48)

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
	base.size = Vector3(size.x, size.y, 0.36)
	var tile := MeshInstance3D.new()
	tile.mesh = base
	tile.material_override = _mat(subject.color, 0.12, 0.18)
	area.add_child(tile)

	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(size.x * 1.035, size.y * 1.06, 0.18)
	var back := MeshInstance3D.new()
	back.mesh = back_mesh
	back.position.z = -0.17
	back.material_override = _mat(subject.color.darkened(0.30), 0.18, 0.28)
	area.add_child(back)

	var shine_mesh := BoxMesh.new()
	shine_mesh.size = Vector3(size.x * 0.86, maxf(0.025, size.y * 0.045), 0.025)
	var shine := MeshInstance3D.new()
	shine.mesh = shine_mesh
	shine.position = Vector3(0.0, size.y * 0.40, 0.205)
	shine.material_override = _mat(Color("#FFFFFF", 0.48), 0.0, 0.12)
	area.add_child(shine)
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
	icon.font_size = 84 if is_landscape else 68
	icon.pixel_size = 0.014
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.position.y = size.y * 0.10
	icon.position.z = 0.22
	icon.modulate = Color.WHITE
	area.add_child(icon)
	var label := Label3D.new()
	label.text = str(subject.name)
	label.font_size = 40 if is_landscape else 34
	label.pixel_size = 0.014
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position.y = -size.y * 0.30
	label.position.z = 0.23
	label.modulate = Color.WHITE
	label.outline_size = 7
	label.outline_modulate = subject.color.darkened(0.5)
	area.add_child(label)
	area.set_meta("action", "subject:" + str(subject.name))
	area.input_ray_pickable = true
	add_child(area)
	clickable.append(area)
	_animate_ui_entry(area, float(clickable.size() - 1) * 0.02)

func _on_subject_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape: int, subject: String, area: Area3D) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		_activate("subject:" + subject, area)

func _book_logo(pos: Vector3) -> void:
	_box(Color("#F8FBFF"), Vector3(1.5, 0.12, 0.7), pos)
	_box(Color("#E9B849"), Vector3(0.08, 0.18, 0.72), pos + Vector3(0, 0.12, 0))

func _spawn_mascot_pair(center: Vector3, model_scale: float) -> void:
	_spawn_mascot("res://assets/models/Schoolboy.glb", center + Vector3(-0.68 * model_scale, -0.05, 0.0), model_scale * 0.72, "Schoolboy")
	_spawn_mascot("res://assets/models/TinToyRobot.glb", center + Vector3(0.68 * model_scale, -0.05, 0.05), model_scale * 0.72, "TinToyRobot")

func _spawn_mascot(path: String, pos: Vector3, model_scale: float, mascot_name: String) -> void:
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

	instance.name = "UI3D_Mascot_" + mascot_name
	instance.position = pos
	var target_scale := Vector3.ONE * model_scale
	instance.scale = Vector3.ONE * 0.001
	add_child(instance)

	var hit_area := Area3D.new()
	hit_area.name = "UI3D_Mascot_HitArea"
	var hit_shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.88
	hit_shape.shape = sphere
	hit_shape.position.y = 0.92
	hit_area.add_child(hit_shape)
	hit_area.input_ray_pickable = true
	hit_area.set_meta("mascot", instance)
	instance.add_child(hit_area)

	var entrance := create_tween()
	entrance.tween_property(instance, "scale", target_scale, 0.62).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var player := _find_animation_player(instance)
	var idle_name := _find_animation_name(player, "Idle")
	var greeting_name := _find_animation_name(player, "Special")
	if player == null or idle_name.is_empty():
		mascot_animations.append({"player": null, "node": instance, "base_y": pos.y, "elapsed": 0.0})
		return

	player.animation_finished.connect(_on_mascot_animation_finished.bind(player, idle_name, greeting_name))
	player.play(idle_name)
	mascot_animations.append({"player": player, "node": instance, "base_y": pos.y, "elapsed": 0.0, "idle": idle_name, "greeting": greeting_name})
	if not greeting_name.is_empty():
		player.play(greeting_name)

func _on_mascot_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape: int, mascot: Node3D) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		_play_mascot_action(mascot)

func _play_mascot_action(mascot: Node3D) -> void:
	if not is_instance_valid(mascot):
		return
	var player := _find_animation_player(mascot)
	var action_name := _find_animation_name(player, "Special")
	if action_name.is_empty():
		action_name = _find_animation_name(player, "Walk")
	if player != null and not action_name.is_empty():
		player.play(action_name)
	var base_scale := mascot.scale
	var bounce := create_tween()
	bounce.tween_property(mascot, "scale", base_scale * 1.09, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bounce.tween_property(mascot, "scale", base_scale, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _find_animation_name(player: AnimationPlayer, wanted: String) -> String:
	if player == null:
		return ""
	for animation_name in player.get_animation_list():
		if str(animation_name).to_lower() == wanted.to_lower():
			return str(animation_name)
	return ""

func _on_mascot_animation_finished(animation_name: StringName, player: AnimationPlayer, idle_name: String, greeting_name: String) -> void:
	if str(animation_name) == greeting_name and is_instance_valid(player):
		player.play(idle_name)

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
		entry["elapsed"] = float(entry["elapsed"]) + delta
		var mascot := entry["node"] as Node3D
		if is_instance_valid(mascot):
			var phase := float(entry["elapsed"])
			mascot.position.y = float(entry["base_y"]) + sin(phase * 1.7) * 0.055

func _animate_ui_entry(node: Node3D, delay: float = 0.0) -> void:
	node.scale = Vector3.ONE * 0.001
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_property(node, "scale", Vector3.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _press_feedback(node: Node3D) -> void:
	var tween := create_tween()
	tween.tween_property(node, "scale", Vector3.ONE * 0.94, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _build_floating_island(x: float, y: float, z: float, scale_factor: float) -> void:
	var island := Node3D.new()
	island.name = "FloatingIsland3D"
	island.position = Vector3(x, y, z)
	add_child(island)

	var rock := MeshInstance3D.new()
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 1.0
	rock_mesh.height = 2.0
	rock.mesh = rock_mesh
	rock.scale = Vector3(1.65, 0.42, 1.12) * scale_factor
	rock.position.y = -0.16
	rock.material_override = _mat(Color("#7C91A7"), 0.0, 0.92)
	island.add_child(rock)

	var grass := MeshInstance3D.new()
	var grass_mesh := SphereMesh.new()
	grass_mesh.radius = 1.0
	grass_mesh.height = 2.0
	grass.mesh = grass_mesh
	grass.scale = Vector3(1.68, 0.22, 1.15) * scale_factor
	grass.position.y = 0.06
	grass.material_override = _mat(Color("#55BD75"), 0.0, 0.78)
	island.add_child(grass)

	var crystal := MeshInstance3D.new()
	var crystal_mesh := SphereMesh.new()
	crystal_mesh.radius = 0.22
	crystal_mesh.height = 0.44
	crystal.mesh = crystal_mesh
	crystal.position = Vector3(0.0, 0.42, 0.0)
	crystal.material_override = _mat(Color("#70D9FF"), 0.28, 0.12)
	island.add_child(crystal)

func _torus(pos: Vector3, radius: float, color: Color) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius * 0.72
	mesh.outer_radius = radius
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color, 0.3, 0.18)
	add_child(node)
