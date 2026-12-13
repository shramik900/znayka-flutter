extends Node3D

const MAIN_TILES: Array[Dictionary] = [
	{"title":"Математика", "subtitle":"Счёт и логика", "icon":"res://assets/images/icon_11.png", "color":Color("#0B9DFF"), "action":"category:Математика"},
	{"title":"Русский язык", "subtitle":"Читаем и пишем", "icon":"res://assets/images/icon_12.png", "color":Color("#A52BFF"), "action":"category:Русский язык"},
	{"title":"Физика", "subtitle":"Законы природы", "icon":"res://assets/images/icon_13.png", "color":Color("#10BD34"), "action":"category:Физика"},
	{"title":"Химия", "subtitle":"Вещества и реакции", "icon":"res://assets/images/icon_14.png", "color":Color("#FF9D00"), "action":"category:Химия"},
	{"title":"География", "subtitle":"Страны и планета", "icon":"res://assets/images/icon_17.png", "color":Color("#00BFC8"), "action":"category:География"},
	{"title":"История", "subtitle":"События и эпохи", "icon":"res://assets/images/icon_16.png", "color":Color("#FFB000"), "action":"category:История"},
	{"title":"Информатика", "subtitle":"Цифровой мир", "icon":"res://assets/images/icon_18.png", "color":Color("#0CBF58"), "action":"category:Информатика"},
	{"title":"Татарский язык", "subtitle":"Тел һәм сөйләм", "icon":"res://assets/images/icon_01.png", "color":Color("#F23DA6"), "action":"category:Татарский язык"},
	{"title":"Татарская литература", "subtitle":"Әдәбият дөньясы", "icon":"res://assets/images/icon_03.png", "color":Color("#A33BEF"), "action":"category:Татарская литература"},
	{"title":"Биология", "subtitle":"Жизнь вокруг нас", "icon":"res://assets/images/icon_15.png", "color":Color("#078BFA"), "action":"category:Биология"}
]
const FEATURE_TILES: Array[Dictionary] = [
	{"title":"Олимпиады и соревнования", "icon":"res://assets/images/banner_olympiad.svg", "action":"Олимпиады", "color":Color("#9024F5")},
	{"title":"Игровые задания", "icon":"res://assets/images/banner_game_tasks.svg", "action":"Игровые задания", "color":Color("#09A64A")},
	{"title":"Развивающие игры", "icon":"res://assets/images/banner_development_games.svg", "action":"Развивающие игры", "color":Color("#F47B00")}
]
const AGE_GROUPS: Array[Dictionary] = [
	{"title":"Дошкольники", "action":"age:preschool", "color":Color("#F7C96A")},
	{"title":"1–4 классы", "action":"age:primary", "color":Color("#6EC8E8")},
	{"title":"5–11 классы", "action":"age:senior", "color":Color("#9B8AE8")}
]
const PRESCHOOL_ACTIVITIES: Array[Dictionary] = [
	{"id":"sound_safari", "title":"Звуковое сафари", "subtitle":"Слушай и находи животных", "icon":"res://assets/images/icon_04.png", "color":Color("#18B98A")},
	{"id":"word_builder", "title":"Собери слово", "subtitle":"Буквы и первые слова", "icon":"res://assets/images/icon_05.png", "color":Color("#8C63E8")},
	{"id":"shapes_colors", "title":"Формы и цвета", "subtitle":"Замечай и сравнивай", "icon":"res://assets/images/icon_06.png", "color":Color("#F28A35")}
]
const NAV_ITEMS: Array[String] = [
	"Главная", "Школа", "Классы", "Олимпиады", "Экзамены",
	"Игры", "Мир открытий", "Настройки", "Помощь"
]
const SUBJECTS: Array[Dictionary] = [
	{"name":"Математика", "min":1, "max":11},
	{"name":"Русский язык", "min":1, "max":11},
	{"name":"Физика", "min":7, "max":11},
	{"name":"Химия", "min":8, "max":11},
	{"name":"География", "min":5, "max":11},
	{"name":"История", "min":5, "max":11},
	{"name":"Информатика", "min":7, "max":11},
	{"name":"Татарский язык", "min":1, "max":11},
	{"name":"Татарская литература", "min":1, "max":11},
	{"name":"Биология", "min":5, "max":11}
]

var camera: Camera3D
var last_size: Vector2 = Vector2.ZERO
var is_landscape: bool = false
var selected_class: int = 3
var selected_age: String = "primary"
var xp: int = 1280
var stars: int = 12
var completed_lessons: int = 8
var total_lessons: int = 24
var clickable: Array[Area3D] = []
var mascot_animations: Array[Dictionary] = []
var active_panel: String = ""

func _ready() -> void:
	_load_progress()
	_build_world()
	_layout_scene()
	get_viewport().size_changed.connect(_on_viewport_changed)

func _process(delta: float) -> void:
	_update_mascot_animations(delta)

func _unhandled_input(event: InputEvent) -> void:
	var screen_position: Vector2 = Vector2.ZERO
	var pressed: bool = false
	if event is InputEventScreenTouch:
		screen_position = event.position
		pressed = event.pressed
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		screen_position = event.position
		pressed = event.pressed
	if not pressed or camera == null or get_world_3d() == null:
		return
	var origin: Vector3 = camera.project_ray_origin(screen_position)
	var finish: Vector3 = origin + camera.project_ray_normal(screen_position) * 120.0
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, finish)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var target: Area3D = hit.get("collider") as Area3D
	if target == null:
		return
	if target.has_meta("mascot"):
		_play_mascot_action(target.get_meta("mascot") as Node3D)
	elif target.has_meta("action"):
		_activate(str(target.get_meta("action")), target)

func _load_progress() -> void:
	var data := ConfigFile.new()
	if data.load("user://znayka_menu.cfg") != OK:
		return
	selected_class = clampi(int(data.get_value("profile", "class", 3)), 0, 11)
	selected_age = str(data.get_value("profile", "age", "primary"))
	xp = maxi(0, int(data.get_value("progress", "xp", 1280)))
	stars = maxi(0, int(data.get_value("progress", "stars", 12)))
	completed_lessons = maxi(0, int(data.get_value("progress", "completed", 8)))
	total_lessons = maxi(1, int(data.get_value("progress", "total", 24)))

func _save_progress() -> void:
	var data := ConfigFile.new()
	data.set_value("profile", "class", selected_class)
	data.set_value("profile", "age", selected_age)
	data.set_value("progress", "xp", xp)
	data.set_value("progress", "stars", stars)
	data.set_value("progress", "completed", completed_lessons)
	data.set_value("progress", "total", total_lessons)
	var error: Error = data.save("user://znayka_menu.cfg")
	if error != OK:
		push_warning("Не удалось сохранить прогресс Знайки: %s" % error_string(error))

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#2376C9")
	sky_material.sky_horizon_color = Color("#B5E5FF")
	sky_material.ground_bottom_color = Color("#D7F2FF")
	sky_material.ground_horizon_color = Color("#D4EDFF")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#DCEEFF")
	environment.ambient_light_energy = 1.05
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42.0
	add_child(sun)

	var fill := OmniLight3D.new()
	fill.position = Vector3(-7.0, 4.0, 9.0)
	fill.light_color = Color("#B8DDFF")
	fill.light_energy = 0.72
	fill.omni_range = 30.0
	add_child(fill)

	var rim := OmniLight3D.new()
	rim.position = Vector3(8.0, 5.0, -5.0)
	rim.light_color = Color("#FFE1B1")
	rim.light_energy = 1.05
	rim.omni_range = 28.0
	add_child(rim)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, 0.0, 30.0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 24.0
	camera.far = 140.0
	add_child(camera)
	camera.current = true

	_build_city_world()
	_build_schoolyard()
	for index in range(7):
		var cloud := _world_sphere(Color("#FFFFFF"), Vector3(1.25 + float(index % 3) * 0.35, 0.30, 0.52))
		cloud.name = "World_Cloud_%d" % index
		cloud.position = Vector3(-12.0 + float(index) * 4.0, 9.0 + sin(float(index)) * 0.8, -12.0)

func _build_city_world() -> void:
	# A distant 3D skyline gives the menu a real city-world backdrop.
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(34.0, 0.34, 5.0)
	var ground := MeshInstance3D.new()
	ground.name = "World_City_Ground"
	ground.mesh = ground_mesh
	ground.position = Vector3(0.0, -9.05, -14.0)
	ground.material_override = _mat(Color("#72B98A"), 0.0, 0.92)
	add_child(ground)
	_build_city_street()

	var buildings: Array[Dictionary] = [
		{"path":"res://assets/city/Suburban/Models/building-type-a.glb", "x":-12.0, "scale":0.78},
		{"path":"res://assets/city/Commercial/Models/building-b.glb", "x":-8.0, "scale":0.78},
		{"path":"res://assets/city/Commercial/Models/building-skyscraper-a.glb", "x":-4.0, "scale":0.62},
		{"path":"res://assets/city/Suburban/Models/building-type-h.glb", "x":0.0, "scale":0.78},
		{"path":"res://assets/city/Commercial/Models/building-f.glb", "x":4.0, "scale":0.78},
		{"path":"res://assets/city/Commercial/Models/building-skyscraper-c.glb", "x":8.0, "scale":0.60},
		{"path":"res://assets/city/Suburban/Models/building-type-p.glb", "x":12.0, "scale":0.78}
	]
	for index in range(buildings.size()):
		var entry: Dictionary = buildings[index]
		var model_path := str(entry.path)
		var packed := load(model_path) as PackedScene
		if packed == null:
			push_warning("Не удалось загрузить городскую модель: %s" % model_path)
			continue
		var building := packed.instantiate() as Node3D
		if building == null:
			push_warning("Городская модель не является Node3D: %s" % model_path)
			continue
		building.name = "World_City_Building_%02d" % index
		building.position = Vector3(float(entry.x), -8.86, -13.2 - float(index % 2) * 0.25)
		building.rotation_degrees.y = -8.0 if index % 2 == 0 else 8.0
		var scale_value := float(entry.scale)
		building.scale = Vector3.ONE * scale_value
		add_child(building)

	var tree_paths := [
		"res://assets/city/Suburban/Models/tree-large.glb",
		"res://assets/city/Suburban/Models/tree-small.glb"
	]
	for index in range(4):
		var tree_path: String = tree_paths[index % tree_paths.size()]
		var tree_scene := load(tree_path) as PackedScene
		if tree_scene == null:
			push_warning("Не удалось загрузить дерево: %s" % tree_path)
			continue
		var tree := tree_scene.instantiate() as Node3D
		if tree == null:
			continue
		tree.name = "World_City_Tree_%02d" % index
		tree.position = Vector3(-14.0 + float(index) * 9.3, -8.9, -12.2)
		tree.scale = Vector3.ONE * (0.72 if index % 2 == 0 else 0.58)
		add_child(tree)

func _build_schoolyard() -> void:
	# A compact sports yard sits beside the street, built from native 3D meshes.
	var yard := MeshInstance3D.new()
	yard.name = "World_Schoolyard_Ground"
	var yard_mesh := BoxMesh.new()
	yard_mesh.size = Vector3(7.8, 0.18, 5.2)
	yard.mesh = yard_mesh
	yard.position = Vector3(9.2, -8.72, -6.8)
	yard.material_override = _mat(Color("#72B98A"), 0.0, 0.88)
	add_child(yard)

	var court := MeshInstance3D.new()
	court.name = "World_Schoolyard_Court"
	var court_mesh := BoxMesh.new()
	court_mesh.size = Vector3(5.8, 0.08, 3.65)
	court.mesh = court_mesh
	court.position = Vector3(9.2, -8.60, -6.8)
	court.material_override = _mat(Color("#4F9FD4"), 0.0, 0.62)
	add_child(court)

	for line_data in [
		{"name":"World_Schoolyard_Line_Top", "size":Vector3(5.55, 0.025, 0.055), "pos":Vector3(9.2, -8.545, -8.52)},
		{"name":"World_Schoolyard_Line_Bottom", "size":Vector3(5.55, 0.025, 0.055), "pos":Vector3(9.2, -8.545, -5.08)},
		{"name":"World_Schoolyard_Line_Left", "size":Vector3(0.055, 0.025, 3.45), "pos":Vector3(6.48, -8.545, -6.8)},
		{"name":"World_Schoolyard_Line_Right", "size":Vector3(0.055, 0.025, 3.45), "pos":Vector3(11.92, -8.545, -6.8)}
	]:
		var court_line := MeshInstance3D.new()
		court_line.name = str(line_data.name)
		var line_mesh := BoxMesh.new()
		line_mesh.size = line_data.size
		court_line.mesh = line_mesh
		court_line.position = line_data.pos
		court_line.material_override = _mat(Color("#F8F5E8"), 0.0, 0.7)
		add_child(court_line)

	var pole := MeshInstance3D.new()
	pole.name = "World_Schoolyard_Hoop_Pole"
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.075
	pole_mesh.bottom_radius = 0.11
	pole_mesh.height = 1.65
	pole.mesh = pole_mesh
	pole.position = Vector3(11.55, -7.72, -6.65)
	pole.material_override = _mat(Color("#E9EEF4"), 0.35, 0.28)
	add_child(pole)

	var backboard := MeshInstance3D.new()
	backboard.name = "World_Schoolyard_Hoop_Backboard"
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.95, 0.68, 0.10)
	backboard.mesh = board_mesh
	backboard.position = Vector3(11.55, -6.95, -6.65)
	backboard.material_override = _mat(Color("#FFFFFF"), 0.0, 0.32)
	add_child(backboard)

	var rim := MeshInstance3D.new()
	rim.name = "World_Schoolyard_Hoop_Rim"
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 0.19
	rim_mesh.outer_radius = 0.235
	rim_mesh.rings = 12
	rim_mesh.ring_segments = 16
	rim.mesh = rim_mesh
	rim.position = Vector3(11.55, -7.23, -6.38)
	rim.material_override = _mat(Color("#F08B45"), 0.2, 0.3)
	add_child(rim)

	_spawn_city_prop("res://assets/city/KayKit/gltf/bench.gltf", Vector3(7.0, -7.88, -4.15), 0.58, "World_Schoolyard_Bench")
	_spawn_city_prop("res://assets/city/KayKit/gltf/bush.gltf", Vector3(6.0, -7.90, -8.95), 0.52, "World_Schoolyard_Bush_Left")
	_spawn_city_prop("res://assets/city/KayKit/gltf/bush.gltf", Vector3(12.4, -7.90, -8.95), 0.52, "World_Schoolyard_Bush_Right")

func _build_city_street() -> void:
	# Layered street and sidewalks add depth without covering the learning cards.
	var road := MeshInstance3D.new()
	road.name = "World_City_Road"
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(30.0, 0.12, 1.65)
	road.mesh = road_mesh
	road.position = Vector3(0.0, -8.15, -10.6)
	road.material_override = _mat(Color("#52677A"), 0.0, 0.94)
	add_child(road)

	for side in [-1.0, 1.0]:
		var sidewalk := MeshInstance3D.new()
		sidewalk.name = "World_City_Sidewalk_Left" if side < 0.0 else "World_City_Sidewalk_Right"
		var sidewalk_mesh := BoxMesh.new()
		sidewalk_mesh.size = Vector3(30.0, 0.18, 0.42)
		sidewalk.mesh = sidewalk_mesh
		sidewalk.position = Vector3(0.0, -8.02, -10.6 + side * 1.02)
		sidewalk.material_override = _mat(Color("#D8E3E9"), 0.0, 0.88)
		add_child(sidewalk)

	for index in range(9):
		var marking := MeshInstance3D.new()
		marking.name = "World_City_Road_Marking_%02d" % index
		var marking_mesh := BoxMesh.new()
		marking_mesh.size = Vector3(1.35, 0.025, 0.075)
		marking.mesh = marking_mesh
		marking.position = Vector3(-12.0 + float(index) * 3.0, -8.075, -10.6)
		marking.material_override = _mat(Color("#F8F3D7"), 0.0, 0.72)
		add_child(marking)

	_spawn_city_prop("res://assets/city/KayKit/gltf/bench.gltf", Vector3(-7.0, -7.88, -9.45), 0.72, "World_City_Bench_Left")
	_spawn_city_prop("res://assets/city/KayKit/gltf/bench.gltf", Vector3(7.0, -7.88, -9.45), 0.72, "World_City_Bench_Right")
	_spawn_city_prop("res://assets/city/KayKit/gltf/streetlight.gltf", Vector3(-11.0, -7.90, -9.45), 0.72, "World_City_Light_Left")
	_spawn_city_prop("res://assets/city/KayKit/gltf/streetlight.gltf", Vector3(11.0, -7.90, -9.45), 0.72, "World_City_Light_Right")
	# Existing KayKit vehicles make the street feel lived-in while staying within the road bounds.
	_spawn_city_prop("res://assets/city/KayKit/gltf/car_sedan.gltf", Vector3(-4.6, -7.98, -10.58), 0.58, "World_City_Car_Sedan")
	_spawn_city_prop("res://assets/city/KayKit/gltf/car_taxi.gltf", Vector3(5.2, -7.98, -10.58), 0.58, "World_City_Car_Taxi")
	for index in range(4):
		var x := -10.0 + float(index) * 6.7
		_spawn_city_prop("res://assets/city/KayKit/gltf/bush.gltf", Vector3(x, -7.90, -11.65), 0.62, "World_City_Bush_%02d" % index)

func _spawn_city_prop(resource_path: String, position_3d: Vector3, scale_value: float, node_name: String) -> void:
	if not ResourceLoader.exists(resource_path):
		push_warning("Не найден городской объект: %s" % resource_path)
		return
	var packed := load(resource_path) as PackedScene
	if packed == null:
		push_warning("Не удалось импортировать городской объект: %s" % resource_path)
		return
	var prop := packed.instantiate() as Node3D
	if prop == null:
		push_warning("Городской объект не является Node3D: %s" % resource_path)
		return
	prop.name = node_name
	prop.position = position_3d
	prop.scale = Vector3.ONE * scale_value
	add_child(prop)

func _on_viewport_changed() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	if size != last_size:
		_layout_scene()

func _layout_city_world() -> void:
	# Keep the city in the visible hero band instead of hiding it beneath the
	# subject and feature cards at the bottom of the screen.
	var side_x: float = 5.65 if not is_landscape else 8.0
	var road_y: float = 3.10 if not is_landscape else 2.05
	var road_width: float = 13.0 if not is_landscape else 20.0
	var road := get_node_or_null("World_City_Road") as MeshInstance3D
	if road != null:
		road.position = Vector3(0.0, road_y, -10.6)
		var road_mesh := road.mesh as BoxMesh
		if road_mesh != null:
			road_mesh.size.x = road_width
	var ground := get_node_or_null("World_City_Ground") as MeshInstance3D
	if ground != null:
		ground.position = Vector3(0.0, road_y - 0.55, -14.0)
	for side in [-1.0, 1.0]:
		var side_name := "World_City_Sidewalk_Left" if side < 0.0 else "World_City_Sidewalk_Right"
		var sidewalk := get_node_or_null(side_name) as MeshInstance3D
		if sidewalk != null:
			sidewalk.position = Vector3(0.0, road_y + side * 0.72, -10.6)
	for index in range(9):
		var marking := get_node_or_null("World_City_Road_Marking_%02d" % index) as MeshInstance3D
		if marking != null:
			marking.position = Vector3(-road_width * 0.43 + float(index) * road_width * 0.1075, road_y + 0.07, -10.58)
	var sedan := get_node_or_null("World_City_Car_Sedan") as Node3D
	if sedan != null:
		sedan.position = Vector3(-side_x, road_y + 0.10, -9.55)
	var taxi := get_node_or_null("World_City_Car_Taxi") as Node3D
	if taxi != null:
		taxi.position = Vector3(side_x, road_y + 0.10, -9.55)
	for index in range(7):
		var building := get_node_or_null("World_City_Building_%02d" % index) as Node3D
		if building != null:
			var x_step: float = 1.85 if not is_landscape else 2.35
			building.position = Vector3((float(index) - 3.0) * x_step, 6.55 if not is_landscape else 5.35, -13.2)
	for index in range(4):
		var tree := get_node_or_null("World_City_Tree_%02d" % index) as Node3D
		if tree != null:
			var x := (-1.0 if index < 2 else 1.0) * (4.8 if index % 2 == 0 else 6.15)
			tree.position = Vector3(x, 4.55 if not is_landscape else 3.75, -12.2)
	for name_and_x in [
		["World_City_Bench_Left", -side_x * 0.82],
		["World_City_Bench_Right", side_x * 0.82],
		["World_City_Light_Left", -side_x * 1.04],
		["World_City_Light_Right", side_x * 1.04]
	]:
		var prop := get_node_or_null(str(name_and_x[0])) as Node3D
		if prop != null:
			prop.position = Vector3(float(name_and_x[1]), road_y + 0.72, -9.45)
	for index in range(4):
		var bush := get_node_or_null("World_City_Bush_%02d" % index) as Node3D
		if bush != null:
			bush.position = Vector3(-side_x + float(index) * (side_x * 0.66), road_y - 0.15, -11.65)

func _layout_scene() -> void:
	last_size = get_viewport().get_visible_rect().size
	is_landscape = last_size.x > last_size.y
	camera.size = 16.0 if is_landscape else 24.0
	camera.position = Vector3(0.0, 0.0, 30.0)
	_layout_city_world()
	for child in get_children():
		if child.name.begins_with("UI3D_"):
			child.free()
	clickable.clear()
	mascot_animations.clear()
	active_panel = ""
	if selected_age == "preschool" or selected_class == 0:
		selected_age = "preschool"
		selected_class = 0
		_build_preschool()
	elif is_landscape:
		_build_landscape()
	else:
		_build_portrait()

func _build_preschool() -> void:
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	_button3d("preschool_switch_age", "Для школьников", Vector3(-w * 0.30, h * 0.455, 1.2), Vector2(w * 0.34, h * 0.052), Color("#FFFFFF"), Color("#17477C"), "age:primary", 22)
	_text("МИР МАЛЕНЬКИХ ОТКРЫТИЙ", Vector3(0.0, h * 0.375, 0.8), 0.48, Color("#124A91"), 36)
	_text("Играем, слушаем, пробуем и узнаём новое", Vector3(0.0, h * 0.325, 0.8), 0.24, Color("#315F8E"), 21)
	_spawn_mascot_pair(Vector3(0.0, h * 0.215, 0.6), 0.38 if is_landscape else 0.43)
	for index in range(PRESCHOOL_ACTIVITIES.size()):
		var activity: Dictionary = PRESCHOOL_ACTIVITIES[index]
		var position_3d: Vector3
		var card_size: Vector2
		if is_landscape:
			card_size = Vector2(w * 0.19, h * 0.22)
			position_3d = Vector3((float(index) - 1.0) * w * 0.215, -h * 0.145, 1.0)
		else:
			card_size = Vector2(w * 0.84, h * 0.092)
			position_3d = Vector3(0.0, h * 0.035 - float(index) * h * 0.12, 1.0)
		_preschool_activity_card(activity, position_3d, card_size)

func _preschool_activity_card(activity: Dictionary, position_3d: Vector3, size: Vector2) -> void:
	var activity_id: String = str(activity.id)
	var area := _interactive_card("Preschool_Activity_" + activity_id, position_3d, size, activity.color, "preschool:" + activity_id)
	var icon_path: String = str(activity.icon)
	if ResourceLoader.exists(icon_path):
		var sprite := Sprite3D.new()
		sprite.name = "Activity_Art"
		sprite.texture = load(icon_path) as Texture2D
		sprite.pixel_size = 0.0028
		sprite.position = Vector3(-size.x * 0.30, 0.0, 0.30)
		sprite.scale = Vector3.ONE * 0.72
		area.add_child(sprite)
	_text_child(area, str(activity.title), Vector3(size.x * 0.13, size.y * 0.12, 0.30), 0.28, Color.WHITE, _fit_font(str(activity.title), 25))
	_text_child(area, str(activity.subtitle), Vector3(size.x * 0.13, -size.y * 0.20, 0.30), 0.20, Color.WHITE, _fit_font(str(activity.subtitle), 17))

func _build_achievements_screen() -> void:
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	var panel_w: float = w * 0.92
	var panel_h: float = h * 0.90
	_panel("UI3D_Overlay_Achievements", Vector3(0.0, 0.0, 3.0), Vector3(panel_w, panel_h, 0.62), Color("#F7F5FF"))
	_text("МОИ ДОСТИЖЕНИЯ", Vector3(0.0, h * 0.355, 3.55), 0.48, Color("#563A9C"), 38)
	_text("Каждый шаг приближает к новой победе", Vector3(0.0, h * 0.295, 3.55), 0.23, Color("#655A86"), 21)
	var entries: Array[Dictionary] = [
		{"id":"stars", "title":"Мои звёзды", "value":str(stars), "icon":"res://assets/images/icon_16.png", "color":Color("#F2B84B")},
		{"id":"xp", "title":"Опыт ученика", "value":"%d XP" % xp, "icon":"res://assets/images/icon_11.png", "color":Color("#5C9CEB")},
		{"id":"lessons", "title":"Пройдено уроков", "value":"%d из %d" % [completed_lessons, total_lessons], "icon":"res://assets/images/icon_12.png", "color":Color("#25B88A")},
		{"id":"level", "title":"Твой уровень", "value":"%d" % (1 + int(xp / 500)), "icon":"res://assets/images/icon_17.png", "color":Color("#A16BE8")}
	]
	for index in range(entries.size()):
		var entry: Dictionary = entries[index]
		var position_3d: Vector3
		var card_size: Vector2
		if is_landscape:
			card_size = Vector2(w * 0.19, h * 0.24)
			position_3d = Vector3((float(index) - 1.5) * w * 0.205, -h * 0.015, 3.65)
		else:
			card_size = Vector2(w * 0.40, h * 0.19)
			var column: int = index % 2
			var row: int = index / 2
			position_3d = Vector3((-0.235 if column == 0 else 0.235) * w, h * 0.105 - float(row) * h * 0.22, 3.65)
		var area := _interactive_card("Overlay_Achievement_" + str(entry.id), position_3d, card_size, entry.color, "achievement:" + str(entry.id))
		var sprite := Sprite3D.new()
		sprite.name = "Achievement_Art"
		var icon_path: String = str(entry.icon)
		if ResourceLoader.exists(icon_path):
			sprite.texture = load(icon_path) as Texture2D
		else:
			push_warning("Не найдена иллюстрация достижения: " + icon_path)
		sprite.pixel_size = 0.0028
		sprite.position = Vector3(0.0, card_size.y * 0.19, 0.30)
		sprite.scale = Vector3.ONE * 0.72
		area.add_child(sprite)
		_text_child(area, str(entry.title), Vector3(0.0, -card_size.y * 0.19, 0.30), 0.27, Color.WHITE, _fit_font(str(entry.title), 23))
		_text_child(area, str(entry.value), Vector3(0.0, -card_size.y * 0.36, 0.30), 0.22, Color.WHITE, 20)
	_button3d("Overlay_Achievements_Back", "← На главную", Vector3(0.0, -h * 0.405, 3.7), Vector2(panel_w * 0.36, h * (0.06 if not is_landscape else 0.08)), Color("#E5DDF8"), Color("#563A9C"), "back", 24)

func _build_discovery_world() -> void:
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	var panel_w: float = w * 0.92
	var panel_h: float = h * 0.90
	_panel("UI3D_Overlay_DiscoveryWorld", Vector3(0.0, 0.0, 3.0), Vector3(panel_w, panel_h, 0.62), Color("#EAF6FF"))
	_text("МИР ОТКРЫТИЙ", Vector3(0.0, h * 0.355, 3.55), 0.48, Color("#124A91"), 38)
	_text("Выбери остров и отправляйся в путешествие", Vector3(0.0, h * 0.295, 3.55), 0.23, Color("#315F8E"), 21)
	var islands: Array[Dictionary] = [
		{"id":"logic", "title":"Остров логики", "subtitle":"Математика и задачи", "icon":"res://assets/images/icon_11.png", "color":Color("#168EF0")},
		{"id":"nature", "title":"Остров природы", "subtitle":"Животные и открытия", "icon":"res://assets/images/icon_15.png", "color":Color("#20A96B")},
		{"id":"languages", "title":"Остров языков", "subtitle":"Русский и татарский", "icon":"res://assets/images/icon_01.png", "color":Color("#A45BE5")},
		{"id":"space", "title":"Остров исследований", "subtitle":"Эксперименты и мир вокруг", "icon":"res://assets/images/icon_17.png", "color":Color("#E58A32")}
	]
	for index in range(islands.size()):
		var island: Dictionary = islands[index]
		var position_3d: Vector3
		var card_size: Vector2
		if is_landscape:
			card_size = Vector2(w * 0.19, h * 0.24)
			position_3d = Vector3((float(index) - 1.5) * w * 0.205, -h * 0.015, 3.65)
		else:
			card_size = Vector2(w * 0.40, h * 0.19)
			var column: int = index % 2
			var row: int = index / 2
			position_3d = Vector3((-0.235 if column == 0 else 0.235) * w, h * 0.105 - float(row) * h * 0.22, 3.65)
		var area := _interactive_card("Overlay_Discovery_Island_" + str(island.id), position_3d, card_size, island.color, "world:" + str(island.id))
		var sprite := Sprite3D.new()
		sprite.name = "Island_Art"
		var icon_path: String = str(island.icon)
		if ResourceLoader.exists(icon_path):
			sprite.texture = load(icon_path) as Texture2D
		else:
			push_warning("Не найдена иллюстрация острова: " + icon_path)
		sprite.pixel_size = 0.0028
		sprite.position = Vector3(0.0, card_size.y * 0.19, 0.30)
		sprite.scale = Vector3.ONE * 0.72
		area.add_child(sprite)
		_text_child(area, str(island.title), Vector3(0.0, -card_size.y * 0.19, 0.30), 0.27, Color.WHITE, _fit_font(str(island.title), 23))
		_text_child(area, str(island.subtitle), Vector3(0.0, -card_size.y * 0.36, 0.30), 0.18, Color.WHITE, _fit_font(str(island.subtitle), 16))
	_button3d("Overlay_Discovery_Back", "← На главную", Vector3(0.0, -h * 0.405, 3.7), Vector2(panel_w * 0.36, h * (0.06 if not is_landscape else 0.08)), Color("#D3E9FB"), Color("#214B78"), "back", 24)

func _build_portrait() -> void:
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	_button3d("drawer", "Разделы", Vector3(-w * 0.34, h * 0.455, 1.2), Vector2(w * 0.27, h * 0.052), Color("#FFFFFF"), Color("#17477C"), "drawer", 25)
	_button3d("profile", "%s · %d XP" % [_class_label(), xp], Vector3(w * 0.27, h * 0.455, 1.2), Vector2(w * 0.34, h * 0.052), Color("#FFFFFF"), Color("#17477C"), "nav:Профиль", 22)
	_text("Привет, Знайка!", Vector3(0.0, h * 0.375, 0.8), 0.54, Color("#123E78"), 42)
	_text("Выбери предмет и начни обучение", Vector3(0.0, h * 0.335, 0.8), 0.25, Color("#315F8E"), 23)
	_spawn_mascot_pair(Vector3(0.0, h * 0.245, 0.6), 0.42)
	_button3d("start_learning", "Начать обучение →", Vector3(0.0, h * 0.175, 1.0), Vector2(w * 0.72, h * 0.052), Color("#55B98C"), Color("#FFFFFF"), "nav:Школа", 24)
	var card_size := Vector2(w * 0.455, h * 0.066)
	for index in range(MAIN_TILES.size()):
		var column: int = index % 2
		var row: int = index / 2
		var x: float = (-0.235 if column == 0 else 0.235) * w
		var y: float = h * 0.105 - float(row) * h * 0.079
		_category_card(MAIN_TILES[index], Vector3(x, y, 1.0), card_size)
	var feature_size := Vector2(w * 0.455, h * 0.055)
	for index in range(FEATURE_TILES.size()):
		var column: int = index % 2
		var row: int = index / 2
		var x: float = (-0.235 if column == 0 else 0.235) * w
		var y: float = -h * 0.315 - float(row) * h * 0.068
		_feature_card(FEATURE_TILES[index], Vector3(x, y, 1.0), feature_size)
	_progress_panel(Vector3(0.0, -h * 0.455, 0.3), Vector2(w * 0.91, h * 0.055))

func _build_landscape() -> void:
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	var side_width: float = w * 0.18
	var panel_height: float = h * 0.94
	_panel("UI3D_Sidebar", Vector3(-w * 0.405, 0.0, 0.1), Vector3(side_width, panel_height, 0.52), Color("#EAF6FF"))
	_text("ЗНАЙКА", Vector3(-w * 0.405, h * 0.405, 0.55), 0.54, Color("#124A91"), 40)
	_text("Учись и открывай новое", Vector3(-w * 0.405, h * 0.355, 0.55), 0.18, Color("#416B92"), 16)
	for index in range(NAV_ITEMS.size()):
		var y: float = h * 0.265 - float(index) * h * 0.071
		var active: bool = index == 0
		_button3d("side_%d" % index, NAV_ITEMS[index], Vector3(-w * 0.405, y, 0.9), Vector2(side_width * 0.88, h * 0.061), Color("#0878F5") if active else Color("#F8FCFF"), Color("#FFFFFF") if active else Color("#071B70"), "nav:" + NAV_ITEMS[index], 20)
	_button3d("sidebar_bonus", "Бонусы и награды!", Vector3(-w * 0.405, -h * 0.405, 0.95), Vector2(side_width * 0.88, h * 0.070), Color("#9024F5"), Color("#FFFFFF"), "Бонусы и награды", 18)

	_text("Привет, Знайка!", Vector3(-w * 0.17, h * 0.405, 0.8), 0.54, Color("#071B70"), 40)
	_text("Сегодня отличный день для новых открытий!", Vector3(-w * 0.17, h * 0.355, 0.8), 0.22, Color("#071B70"), 20)
	_spawn_mascot_pair(Vector3(w * 0.075, h * 0.265, 0.7), 0.34)
	_button3d("start_learning", "Начать обучение →", Vector3(-w * 0.17, h * 0.165, 1.0), Vector2(w * 0.29, h * 0.062), Color("#FF9000"), Color("#FFFFFF"), "nav:Школа", 23)

	var subject_size := Vector2(w * 0.112, h * 0.112)
	var subject_gap: float = w * 0.007
	var subject_start_x: float = -w * 0.25
	for index in range(MAIN_TILES.size()):
		var column: int = index % 5
		var row: int = index / 5
		var x: float = subject_start_x + float(column) * (subject_size.x + subject_gap)
		var y: float = h * 0.035 - float(row) * h * 0.137
		_category_card(MAIN_TILES[index], Vector3(x, y, 1.0), subject_size)

	var feature_size := Vector2(w * 0.18, h * 0.105)
	for index in range(FEATURE_TILES.size()):
		var x: float = -w * 0.20 + float(index) * w * 0.20
		_feature_card(FEATURE_TILES[index], Vector3(x, -h * 0.36, 1.0), feature_size)

	_profile_panel(Vector3(w * 0.405, 0.0, 0.2), Vector2(side_width * 0.91, h * 0.86))

func _feature_card(tile: Dictionary, position_3d: Vector3, size: Vector2) -> void:
	var area := _interactive_card("Feature_" + str(tile.action).replace(" ", "_"), position_3d, size, tile.color, str(tile.action))
	var icon_path: String = str(tile.get("icon", ""))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		var sprite := Sprite3D.new()
		sprite.name = "Feature_Art"
		sprite.texture = load(icon_path) as Texture2D
		sprite.pixel_size = 0.018
		sprite.position = Vector3(-size.x * 0.30, 0.0, 0.30)
		sprite.scale = Vector3.ONE * 0.72
		area.add_child(sprite)
	_text_child(area, str(tile.title), Vector3(size.x * 0.13, 0.0, 0.30), 0.28, Color("#FFFFFF"), _fit_font(str(tile.title), 22))


func _category_card(tile: Dictionary, position_3d: Vector3, size: Vector2) -> void:
	var area := _interactive_card(
		"Category_" + str(tile.title),
		position_3d,
		size,
		tile.color,
		str(tile.action)
	)
	var icon_path: String = str(tile.icon)
	if ResourceLoader.exists(icon_path):
		var sprite := Sprite3D.new()
		sprite.name = "Tile_Art"
		sprite.texture = load(icon_path) as Texture2D
		sprite.pixel_size = 0.0028
		sprite.position = Vector3(0.0, size.y * 0.23, 0.27)
		sprite.scale = Vector3.ONE * 0.62
		area.add_child(sprite)
	else:
		_text_child(area, str(tile.title).substr(0, 1), Vector3(0.0, size.y * 0.22, 0.28), 0.40, Color.WHITE, 34)
	_text_child(area, str(tile.title), Vector3(0.0, -size.y * 0.13, 0.28), 0.30, Color("#FFFFFF"), _fit_font(str(tile.title), 31))
	_text_child(area, str(tile.subtitle), Vector3(0.0, -size.y * 0.34, 0.28), 0.20, Color("#FFFFFF"), 20)

func _interactive_card(node_name: String, position_3d: Vector3, size: Vector2, color: Color, action: String) -> Area3D:
	var area := Area3D.new()
	area.name = "UI3D_" + node_name
	area.position = position_3d
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, size.y, 0.9)
	collision.shape = shape
	area.add_child(collision)

	_add_rounded_box(area, Vector3(size.x, size.y, 0.34), minf(size.y * 0.18, 0.38), _mat(color.darkened(0.30), 0.08, 0.32), Vector3(0.0, -0.10, -0.18))
	_add_rounded_box(area, Vector3(size.x, size.y, 0.32), minf(size.y * 0.18, 0.38), _mat(color, 0.08, 0.20), Vector3.ZERO)
	_add_rounded_box(area, Vector3(size.x * 0.84, maxf(0.035, size.y * 0.035), 0.025), 0.025, _mat(Color("#FFFFFF", 0.35), 0.0, 0.16), Vector3(0.0, size.y * 0.43, 0.19))
	area.set_meta("action", action)
	area.input_ray_pickable = true
	add_child(area)
	clickable.append(area)
	_animate_ui_entry(area, float(clickable.size() - 1) * 0.018)
	return area

func _button3d(node_name: String, title: String, position_3d: Vector3, size: Vector2, color: Color, text_color: Color, action: String, font_size: int) -> Area3D:
	var area := _interactive_card(node_name, position_3d, size, color, action)
	var fitted: int = _fit_font(title, font_size)
	_text_child(area, title, Vector3(0.0, 0.0, 0.27), 0.31, text_color, fitted)
	return area

func _panel(node_name: String, position_3d: Vector3, size: Vector3, color: Color) -> Node3D:
	var panel := Node3D.new()
	panel.name = node_name
	panel.position = position_3d
	_add_rounded_box(panel, Vector3(size.x * 1.01, size.y * 1.01, size.z * 0.72), minf(size.y * 0.10, 0.48), _mat(Color("#557DAA"), 0.0, 0.9), Vector3(0.0, -0.10, -0.16))
	_add_rounded_box(panel, size, minf(size.y * 0.10, 0.48), _mat(color, 0.04, 0.24), Vector3.ZERO)
	add_child(panel)
	panel.scale = Vector3.ONE * 0.94
	var panel_tween := create_tween()
	panel_tween.tween_property(panel, "scale", Vector3.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return panel

func _add_rounded_box(parent: Node3D, size: Vector3, radius: float, material: Material, offset: Vector3) -> void:
	var holder := Node3D.new()
	holder.position = offset
	parent.add_child(holder)
	var r: float = clampf(radius, 0.06, minf(size.x, size.y) * 0.45)
	_add_box_piece(holder, Vector3(maxf(0.02, size.x - 2.0 * r), maxf(0.02, size.y - 2.0 * r), size.z), Vector3.ZERO, material)
	_add_box_piece(holder, Vector3(maxf(0.02, size.x - 2.0 * r), 2.0 * r, size.z), Vector3(0.0, size.y * 0.5 - r, 0.0), material)
	_add_box_piece(holder, Vector3(maxf(0.02, size.x - 2.0 * r), 2.0 * r, size.z), Vector3(0.0, -size.y * 0.5 + r, 0.0), material)
	_add_box_piece(holder, Vector3(2.0 * r, maxf(0.02, size.y - 2.0 * r), size.z), Vector3(size.x * 0.5 - r, 0.0, 0.0), material)
	_add_box_piece(holder, Vector3(2.0 * r, maxf(0.02, size.y - 2.0 * r), size.z), Vector3(-size.x * 0.5 + r, 0.0, 0.0), material)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var sphere_mesh := SphereMesh.new()
			sphere_mesh.radius = 1.0
			sphere_mesh.height = 2.0
			var corner := MeshInstance3D.new()
			corner.mesh = sphere_mesh
			corner.scale = Vector3(r, r, size.z * 0.5)
			corner.position = Vector3(sx * (size.x * 0.5 - r), sy * (size.y * 0.5 - r), 0.0)
			corner.material_override = material
			holder.add_child(corner)

func _add_box_piece(parent: Node3D, size: Vector3, position_3d: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = position_3d
	piece.material_override = material
	parent.add_child(piece)

func _text(value: String, position_3d: Vector3, scale_value: float, color: Color, font_size: int = 34) -> Label3D:
	var label := Label3D.new()
	label.name = "UI3D_Label"
	label.text = value
	label.position = position_3d
	label.font_size = font_size
	label.pixel_size = 0.012
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = color
	label.outline_size = 7
	label.outline_modulate = Color("#FFFFFF")
	add_child(label)
	return label

func _text_child(parent: Node3D, value: String, position_3d: Vector3, _scale_value: float, color: Color, font_size: int) -> Label3D:
	var label := Label3D.new()
	label.text = value
	label.position = position_3d
	label.font_size = font_size
	label.pixel_size = 0.012
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = color
	label.outline_size = 6
	label.outline_modulate = Color("#31577D", 0.88)
	parent.add_child(label)
	return label

func _fit_font(value: String, preferred: int) -> int:
	if value.length() > 24:
		return mini(preferred, 20)
	if value.length() > 17:
		return mini(preferred, 24)
	if value.length() > 12:
		return mini(preferred, 28)
	return preferred

func _progress_panel(position_3d: Vector3, size: Vector2) -> void:
	var panel := _panel("UI3D_Progress", position_3d, Vector3(size.x, size.y, 0.34), Color("#F7FBFF"))
	var percent: int = roundi(100.0 * float(completed_lessons) / float(maxi(1, total_lessons)))
	_text_child(panel, "Мой прогресс     %d%%     ★ %d     %d XP" % [percent, stars, xp], Vector3(0.0, size.y * 0.17, 0.22), 0.27, Color("#164A83"), 25)
	var bar_width: float = size.x * 0.78
	_add_rounded_box(panel, Vector3(bar_width, size.y * 0.13, 0.16), size.y * 0.06, _mat(Color("#D7E8F7"), 0.0, 0.4), Vector3(0.0, -size.y * 0.20, 0.24))
	var fill_width: float = maxf(0.15, bar_width * float(completed_lessons) / float(maxi(1, total_lessons)))
	_add_rounded_box(panel, Vector3(fill_width, size.y * 0.13, 0.19), size.y * 0.06, _mat(Color("#35BE8B"), 0.05, 0.22), Vector3(-(bar_width - fill_width) * 0.5, -size.y * 0.20, 0.34))

func _profile_panel(position_3d: Vector3, size: Vector2) -> void:
	var panel := _panel("UI3D_Profile", position_3d, Vector3(size.x, size.y, 0.4), Color("#F5FAFF"))
	var profile_hit := Area3D.new()
	profile_hit.name = "UI3D_Profile_HitArea"
	profile_hit.position = position_3d + Vector3(0.0, size.y * 0.24, 0.0)
	var profile_collision := CollisionShape3D.new()
	var profile_shape := BoxShape3D.new()
	profile_shape.size = Vector3(size.x, size.y * 0.44, 0.9)
	profile_collision.shape = profile_shape
	profile_hit.add_child(profile_collision)
	profile_hit.set_meta("action", "nav:Профиль")
	profile_hit.input_ray_pickable = true
	add_child(profile_hit)
	clickable.append(profile_hit)
	_text("ТВОЙ ПРОФИЛЬ", position_3d + Vector3(0.0, size.y * 0.40, 0.45), 0.30, Color("#174A82"), 25)
	_text("Ученик Знайки", position_3d + Vector3(0.0, size.y * 0.30, 0.45), 0.27, Color("#315F8E"), 21)
	_text(_class_label(), position_3d + Vector3(0.0, size.y * 0.20, 0.45), 0.34, Color("#164A83"), 27)
	_text("Уведомления  ·  0", position_3d + Vector3(0.0, size.y * 0.10, 0.45), 0.22, Color("#315F8E"), 18)
	_text("%d XP   ·   ★ %d" % [xp, stars], position_3d + Vector3(0.0, 0.0, 0.45), 0.28, Color("#D58A25"), 23)
	var percent: int = roundi(100.0 * float(completed_lessons) / float(maxi(1, total_lessons)))
	_text("Уровень %d  ·  %d%%" % [1 + int(xp / 500), percent], position_3d + Vector3(0.0, -size.y * 0.10, 0.45), 0.25, Color("#315F8E"), 20)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.34
	ring.outer_radius = 0.43
	var ring_node := MeshInstance3D.new()
	ring_node.name = "UI3D_Profile_Progress_Ring"
	ring_node.mesh = ring
	ring_node.rotation_degrees.x = 90.0
	ring_node.position = position_3d + Vector3(0.0, -size.y * 0.22, 0.58)
	ring_node.material_override = _mat(Color("#43B98A"), 0.08, 0.24)
	add_child(ring_node)
	_button3d("profile_achievements", "Достижения  ·  ★ %d" % stars, position_3d + Vector3(0.0, -size.y * 0.32, 0.95), Vector2(size.x * 0.82, size.y * 0.075), Color("#8C63E8"), Color.WHITE, "nav:Достижения", 16)
	_spawn_kitten(position_3d + Vector3(0.0, -size.y * 0.455, 0.78), 1.35)

func _activate(action: String, area: Area3D = null) -> void:
	if area != null and is_instance_valid(area):
		_press_feedback(area)
	if action == "drawer":
		_show_drawer()
	elif action == "back" or action == "close":
		_layout_scene()
	elif action.begins_with("age:"):
		selected_age = action.trim_prefix("age:")
		if selected_age == "preschool":
			selected_class = 0
		elif selected_age == "primary":
			selected_class = 3
		else:
			selected_class = 7
		_save_progress()
		_layout_scene()
	elif action.begins_with("class:"):
		selected_class = clampi(int(action.trim_prefix("class:")), 1, 11)
		selected_age = "primary" if selected_class <= 4 else "senior"
		_save_progress()
		_layout_scene()
	elif action.begins_with("category:"):
		_open_section(action.trim_prefix("category:"))
	elif action.begins_with("preschool:"):
		_open_section("Дошкольное занятие: " + action.trim_prefix("preschool:").replace("_", " "))
	elif action.begins_with("world:"):
		_open_section("Остров: " + action.trim_prefix("world:").replace("_", " "))
	elif action.begins_with("achievement:"):
		_open_section("Достижение: " + action.trim_prefix("achievement:"))
	elif action.begins_with("nav:"):
		_handle_menu_item(action.trim_prefix("nav:"))
	elif action.begins_with("item:"):
		_handle_menu_item(action.trim_prefix("item:"))
	elif action == "mascot":
		return
	else:
		_open_section(action)

func _handle_menu_item(item: String) -> void:
	if item == "Главная":
		_layout_scene()
	elif item == "Школьные предметы" or item == "Школа":
		_open_section("Школьные предметы")
	elif item == "Классы":
		_open_section("Выбор класса")
	elif item == "Экзамены":
		_open_section("Экзамены")
	elif item == "Игры":
		_open_section("Развивающие игры")
	elif item == "Мир открытий":
		_open_section("3D-мир")
	elif item == "Профиль":
		_open_section("Профиль ученика")
	elif item == "Достижения":
		_open_section("Достижения")
	elif item == "Помощь":
		_open_section("Помощь")
	elif item == "Профили и возраст" or item == "Выбрать возраст":
		_open_section("Профили и возраст")
	elif item == "Дошкольники":
		_activate("age:preschool")
	elif item == "1–4 классы":
		_activate("age:primary")
	elif item == "5–11 классы":
		_activate("age:senior")
	elif item == "Мой прогресс":
		_open_section("Мой прогресс")
	elif item == "Настройки":
		_open_section("Настройки")
	elif item == "Выбрать класс":
		_open_section("Выбор класса")
	elif item == "Сбросить прогресс":
		xp = 0
		stars = 0
		completed_lessons = 0
		_save_progress()
		_open_section("Мой прогресс")
	elif item.begins_with("Предмет:"):
		_open_section(item.trim_prefix("Предмет:").strip_edges())
	elif item.ends_with(" класс") and item.left(1).is_valid_int():
		_activate("class:" + item.get_slice(" ", 0))
	else:
		_open_section(item)

func _show_drawer() -> void:
	_clear_overlay()
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	var panel_w: float = w * (0.86 if not is_landscape else 0.54)
	var panel_h: float = h * 0.88
	var center_x: float = -w * 0.06 if not is_landscape else -w * 0.10
	var drawer_panel := _panel("UI3D_Overlay_Drawer", Vector3(center_x, 0.0, 3.0), Vector3(panel_w, panel_h, 0.62), Color("#EAF6FF"))
	_text_child(drawer_panel, "РАЗДЕЛЫ ЗНАЙКИ", Vector3(0.0, panel_h * 0.39, 0.42), 0.43, Color("#124A91"), 34)
	var button_h: float = h * (0.055 if not is_landscape else 0.075)
	var step: float = button_h * 1.28
	for index in range(NAV_ITEMS.size()):
		var y: float = panel_h * 0.27 - float(index) * step
		_button3d("Overlay_Drawer_Item_%d" % index, NAV_ITEMS[index], Vector3(center_x, y, 3.5), Vector2(panel_w * 0.82, button_h), Color("#FFFFFF"), Color("#214B78"), "nav:" + NAV_ITEMS[index], 26)
	_button3d("Overlay_Drawer_Close", "Закрыть", Vector3(center_x, -panel_h * 0.40, 3.5), Vector2(panel_w * 0.48, button_h), Color("#CFE5FA"), Color("#214B78"), "close", 25)

func _open_section(title: String) -> void:
	_clear_overlay()
	active_panel = title
	if title == "3D-мир":
		_build_discovery_world()
		return
	if title == "Достижения":
		_build_achievements_screen()
		return
	var h: float = camera.size
	var w: float = h * last_size.x / maxf(last_size.y, 1.0)
	var panel_w: float = w * 0.90
	var panel_h: float = h * 0.88
	var section_panel := _panel("UI3D_Overlay_Section", Vector3(0.0, 0.0, 3.0), Vector3(panel_w, panel_h, 0.62), Color("#F0F8FF"))
	_text_child(section_panel, title.to_upper(), Vector3(0.0, panel_h * 0.39, 0.42), 0.46, Color("#124A91"), 36)

	var items: Array[String] = _section_items(title)
	if items.is_empty():
		items = ["Раздел готовится к подключению", "Прогресс сохраняется на устройстве"]
	if title == "Мой прогресс":
		_show_progress_details(section_panel, panel_w, panel_h)
	else:
		var button_h: float = h * (0.066 if not is_landscape else 0.078)
		var step: float = button_h * 1.22
		var start_y: float = panel_h * 0.24
		var item_w: float = panel_w * 0.43
		for index in range(items.size()):
			var column: int = index % 2
			var row: int = index / 2
			var x: float = (-0.235 if column == 0 else 0.235) * panel_w
			var y: float = start_y - float(row) * step
			_button3d("Overlay_Section_Item_%d" % index, items[index], Vector3(x, y, 3.5), Vector2(item_w, button_h), Color("#FFFFFF"), Color("#214B78"), "item:" + items[index], 24)
	_button3d("Overlay_Section_Back", "← На главную", Vector3(0.0, -panel_h * 0.40, 3.5), Vector2(panel_w * 0.40, h * (0.06 if not is_landscape else 0.08)), Color("#D3E9FB"), Color("#214B78"), "back", 25)

func _section_items(title: String) -> Array[String]:
	var result: Array[String] = []
	match title:
		"Обучающие игры", "Развивающие игры":
			result = ["Счёт и логика", "Слова и чтение", "Природа и открытия", "Математический маршрут", "Игровая сессия 5–10 минут"]
		"Игровые задания":
			result = ["Задания на внимание", "Логические цепочки", "Память и наблюдательность", "Собери последовательность"]
		"Бонусы и награды", "Достижения":
			result = ["Мои звёзды", "Награды за уроки", "Уровень и опыт", "История достижений"]
		"Школа", "Школа материалов", "Школьные предметы":
			if selected_class == 0:
				result = ["Развитие речи", "Подготовка к школе", "Логика и счёт", "Окружающий мир"]
			else:
				for subject in SUBJECTS:
					if selected_class >= int(subject.min) and selected_class <= int(subject.max):
						result.append("Предмет: " + str(subject.name))
		"Мини-игры":
			result = ["Память", "Собери слово", "Быстрый счёт", "Найди пару", "Логические цепочки"]
		"3D", "3D-мир":
			result = ["Мир Знайки", "Персонажи", "Коллекция наград", "Исследование островов"]
		"Профили и возраст":
			result = ["Дошкольники", "1–4 классы", "5–11 классы", "Выбрать класс"]
		"Выбор класса":
			for grade in range(1, 12):
				result.append("%d класс" % grade)
		"Настройки":
			result = ["Выбрать класс", "Выбрать возраст", "Сбросить прогресс"]
		"Олимпиады":
			result = ["Эверест", "Школьные олимпиады", "Предметная подготовка"]
		"Экзамены":
			result = ["ОГЭ", "ЕГЭ", "Пробные варианты", "Разбор ошибок"]
		"Мой прогресс":
			result = ["Завершённые уроки", "Звёзды и награды", "Опыт ученика"]
		"Помощь":
			result = ["Как выбрать класс", "Как начать урок", "Как сохраняется прогресс"]
		"Профиль", "Профиль ученика":
			result = ["Выбрать класс", "Выбрать возраст", "Мой прогресс"]
		_:
			if title in ["Математика", "Русский язык", "Физика", "Химия", "Биология", "История", "География", "Информатика", "Татарский язык", "Татарская литература"]:
				result = ["Темы и уроки", "Правила и примеры", "Упражнения", "Проверка знаний", "Олимпиадные задания"]
			else:
				result = ["Открыть раздел", "Вернуться на главную"]
	return result

func _show_progress_details(panel: Node3D, panel_w: float, panel_h: float) -> void:
	var percent: int = roundi(100.0 * float(completed_lessons) / float(maxi(1, total_lessons)))
	_text_child(panel, "Уроки: %d из %d" % [completed_lessons, total_lessons], Vector3(0.0, panel_h * 0.15, 0.42), 0.32, Color("#214B78"), 28)
	_text_child(panel, "Опыт: %d XP     Награды: %d ★" % [xp, stars], Vector3(0.0, panel_h * 0.05, 0.42), 0.30, Color("#D18B2A"), 26)
	var bar_width: float = panel_w * 0.64
	_add_rounded_box(panel, Vector3(bar_width, panel_h * 0.045, 0.18), panel_h * 0.02, _mat(Color("#D6E7F5"), 0.0, 0.4), Vector3(0.0, -panel_h * 0.06, 0.24))
	var fill_width: float = maxf(0.12, bar_width * float(completed_lessons) / float(maxi(1, total_lessons)))
	_add_rounded_box(panel, Vector3(fill_width, panel_h * 0.045, 0.21), panel_h * 0.02, _mat(Color("#35BE8B"), 0.05, 0.22), Vector3(-(bar_width - fill_width) * 0.5, -panel_h * 0.06, 0.34))
	_text_child(panel, "%d%% учебного пути пройдено" % percent, Vector3(0.0, -panel_h * 0.15, 0.42), 0.27, Color("#214B78"), 24)

func _clear_overlay() -> void:
	for child in get_children():
		if child.name.begins_with("UI3D_Overlay"):
			child.free()

func _class_label() -> String:
	return "Дошкольник" if selected_class == 0 else "%d класс" % selected_class

func _spawn_mascot_pair(center: Vector3, model_scale: float) -> void:
	_spawn_mascot("res://assets/models/Schoolboy.glb", center + Vector3(-0.72 * model_scale, -0.04, 0.0), model_scale * 0.72, "Schoolboy")
	_spawn_mascot("res://assets/models/TinToyRobot.glb", center + Vector3(0.72 * model_scale, -0.04, 0.05), model_scale * 0.72, "TinToyRobot")

func _spawn_mascot(path: String, position_3d: Vector3, model_scale: float, mascot_name: String) -> void:
	if not ResourceLoader.exists(path):
		push_warning("Не найдена GLB-модель: " + path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("Не удалось загрузить GLB: " + path)
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("Корень GLB не является Node3D: " + path)
		return
	instance.name = "UI3D_Mascot_" + mascot_name
	instance.position = position_3d
	instance.scale = Vector3.ONE * 0.001
	add_child(instance)

	var hit_area := Area3D.new()
	hit_area.name = "Mascot_Tap_Area"
	var hit_shape := CollisionShape3D.new()
	hit_shape.name = "CollisionShape3D"
	var sphere := SphereShape3D.new()
	sphere.radius = 0.92
	hit_shape.shape = sphere
	hit_shape.position.y = 0.9
	hit_area.add_child(hit_shape)
	hit_area.set_meta("mascot", instance)
	hit_area.input_ray_pickable = true
	instance.add_child(hit_area)

	var entrance := create_tween()
	entrance.tween_property(instance, "scale", Vector3.ONE * model_scale, 0.68).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var player: AnimationPlayer = _find_animation_player(instance)
	var clips: PackedStringArray = player.get_animation_list() if player != null else PackedStringArray()
	var idle_name: String = _find_animation_name(player, "Idle")
	if idle_name.is_empty() and not clips.is_empty():
		idle_name = str(clips[0])
	var greeting_name: String = _find_animation_name(player, "Special")
	if greeting_name.is_empty():
		greeting_name = _find_animation_name(player, "Wave")
	if player != null and not idle_name.is_empty():
		player.animation_finished.connect(_on_mascot_animation_finished.bind(player, idle_name, greeting_name))
		player.play(idle_name)
		mascot_animations.append({"player":player, "node":instance, "base_y":position_3d.y, "elapsed":0.0, "idle":idle_name, "greeting":greeting_name})
		if not greeting_name.is_empty():
			player.play(greeting_name)
	else:
		mascot_animations.append({"player":null, "node":instance, "base_y":position_3d.y, "elapsed":0.0})


func _spawn_kitten(position_3d: Vector3, model_scale: float) -> void:
	var path := "res://assets/models/CuteCat.glb"
	if not ResourceLoader.exists(path):
		push_warning("Не найдена GLB-модель котёнка: " + path)
		return
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("Не удалось загрузить GLB-модель котёнка: " + path)
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("Корень GLB котёнка не является Node3D")
		return
	instance.name = "UI3D_Mascot_Kitten"
	instance.position = position_3d
	instance.rotation_degrees.x = -90.0
	instance.scale = Vector3.ONE * 0.001
	add_child(instance)

	var hit_area := Area3D.new()
	hit_area.name = "Mascot_Tap_Area"
	var hit_shape := CollisionShape3D.new()
	hit_shape.name = "CollisionShape3D"
	var sphere := SphereShape3D.new()
	sphere.radius = 0.48
	hit_shape.shape = sphere
	hit_shape.position.y = 0.30
	hit_area.add_child(hit_shape)
	hit_area.set_meta("mascot", instance)
	hit_area.input_ray_pickable = true
	instance.add_child(hit_area)

	var entrance := create_tween()
	entrance.tween_property(instance, "scale", Vector3.ONE * model_scale, 0.68).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	mascot_animations.append({
		"player": null,
		"node": instance,
		"base_y": position_3d.y,
		"base_yaw": instance.rotation_degrees.y,
		"elapsed": 0.0,
		"procedural_idle": true
	})

func _play_mascot_action(mascot: Node3D) -> void:
	if not is_instance_valid(mascot):
		return
	var player: AnimationPlayer = _find_animation_player(mascot)
	var action_name: String = _find_animation_name(player, "Special")
	if action_name.is_empty():
		action_name = _find_animation_name(player, "Wave")
	if action_name.is_empty():
		action_name = _find_animation_name(player, "Walk")
	if player != null and not action_name.is_empty():
		player.play(action_name)
	var original_scale: Vector3 = mascot.scale
	var bounce := create_tween()
	bounce.tween_property(mascot, "scale", original_scale * 1.08, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bounce.tween_property(mascot, "scale", original_scale, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _find_animation_name(player: AnimationPlayer, wanted: String) -> String:
	if player == null:
		return ""
	for animation_name in player.get_animation_list():
		if str(animation_name).to_lower() == wanted.to_lower():
			return str(animation_name)
	return ""

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found: AnimationPlayer = _find_animation_player(child)
		if found != null:
			return found
	return null

func _on_mascot_animation_finished(animation_name: StringName, player: AnimationPlayer, idle_name: String, greeting_name: String) -> void:
	if str(animation_name) == greeting_name and is_instance_valid(player) and not idle_name.is_empty():
		player.play(idle_name)

func _update_mascot_animations(delta: float) -> void:
	for entry in mascot_animations:
		entry["elapsed"] = float(entry["elapsed"]) + delta
		var mascot: Node3D = entry["node"] as Node3D
		if is_instance_valid(mascot):
			var phase: float = float(entry["elapsed"])
			mascot.position.y = float(entry["base_y"]) + sin(phase * 1.65) * (0.055 if entry.get("procedural_idle", false) else 0.055)
			if entry.get("procedural_idle", false):
				mascot.rotation_degrees.y = float(entry["base_yaw"]) + sin(phase * 0.82) * 4.0

func _animate_ui_entry(node: Node3D, delay: float = 0.0) -> void:
	node.scale = Vector3.ONE * 0.001
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_property(node, "scale", Vector3.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _press_feedback(node: Node3D) -> void:
	var tween := create_tween()
	tween.tween_property(node, "scale", Vector3.ONE * 0.94, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector3.ONE, 0.17).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	# Use a restrained clear coat so each surface keeps its own material character:
	# glossy paint and plastic stay tactile, while roads, grass and concrete remain crisp.
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = clampf(metallic, 0.0, 0.72)
	material.roughness = clampf(roughness, 0.18, 0.88)
	material.clearcoat_enabled = true
	material.clearcoat = 0.42 if roughness < 0.48 else 0.18
	material.clearcoat_roughness = 0.24
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return material

func _world_sphere(color: Color, scale_value: Vector3) -> MeshInstance3D:
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = 1.0
	sphere_mesh.height = 2.0
	var sphere := MeshInstance3D.new()
	sphere.mesh = sphere_mesh
	sphere.scale = scale_value
	sphere.material_override = _mat(color, 0.0, 0.8)
	add_child(sphere)
	return sphere

func _build_floating_island(x: float, y: float, z: float, scale_factor: float) -> void:
	var island := Node3D.new()
	island.name = "World_Floating_Island"
	island.position = Vector3(x, y, z)
	add_child(island)
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 1.0
	rock_mesh.height = 2.0
	var rock := MeshInstance3D.new()
	rock.mesh = rock_mesh
	rock.scale = Vector3(1.8, 0.46, 1.18) * scale_factor
	rock.position.y = -0.18
	rock.material_override = _mat(Color("#718BA4"), 0.0, 0.9)
	island.add_child(rock)
	var grass_mesh := SphereMesh.new()
	grass_mesh.radius = 1.0
	grass_mesh.height = 2.0
	var grass := MeshInstance3D.new()
	grass.mesh = grass_mesh
	grass.scale = Vector3(1.84, 0.24, 1.22) * scale_factor
	grass.position.y = 0.08
	grass.material_override = _mat(Color("#57C17D"), 0.0, 0.78)
	island.add_child(grass)
	var crystal_mesh := PrismMesh.new()
	crystal_mesh.size = Vector3(0.42, 0.74, 0.42)
	var crystal := MeshInstance3D.new()
	crystal.mesh = crystal_mesh
	crystal.position = Vector3(0.0, 0.52, 0.0)
	crystal.material_override = _mat(Color("#70D9FF"), 0.35, 0.14)
	island.add_child(crystal)
	var sparkle := OmniLight3D.new()
	sparkle.position = Vector3(0.0, 0.7, 0.4)
	sparkle.light_color = Color("#8CE6FF")
	sparkle.light_energy = 0.45
	sparkle.omni_range = 3.5
	island.add_child(sparkle)
