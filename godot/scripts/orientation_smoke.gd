extends SceneTree

func _initialize() -> void:
	call_deferred("_run_orientation_checks")

func _fail(message: String) -> void:
	push_error(message)
	quit(1)

func _count_render_meshes(node: Node) -> int:
	var count: int = 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_render_meshes(child)
	return count

func _check_visual_quality(menu: Node) -> bool:
	var anisotropic_level := int(ProjectSettings.get_setting("rendering/textures/default_filters/anisotropic_filtering_level", 0))
	if anisotropic_level != 8:
		_fail("Texture filtering should use 8x anisotropic filtering; found %d" % anisotropic_level)
		return false
	var glossy := menu._mat(Color.WHITE, 0.0, 0.30) as StandardMaterial3D
	var matte := menu._mat(Color.WHITE, 0.0, 0.80) as StandardMaterial3D
	if glossy == null or matte == null:
		_fail("3D material factory did not return StandardMaterial3D")
		return false
	if not is_equal_approx(glossy.clearcoat, 0.42) or not is_equal_approx(matte.clearcoat, 0.18):
		_fail("3D material clearcoat is not balanced for glossy and matte surfaces")
		return false
	if glossy.roughness < 0.18 or matte.roughness > 0.88:
		_fail("3D material roughness is outside the supported visual range")
		return false
	return true

func _check_mascots(menu: Node) -> bool:
	for mascot_name in ["Schoolboy", "TinToyRobot"]:
		var mascot := menu.get_node_or_null("UI3D_Mascot_" + mascot_name) as Node3D
		if mascot == null:
			_fail(mascot_name + " GLB was not instantiated")
			return false
	var expected_count: int = 3 if menu.is_landscape else 2
	if menu.mascot_animations.size() != expected_count:
		_fail("Expected %d mascot controllers, found %d" % [expected_count, menu.mascot_animations.size()])
		return false
	for entry in menu.mascot_animations:
		if entry.get("procedural_idle", false):
			var kitten := entry["node"] as Node3D
			if not menu.is_landscape or kitten.name != "UI3D_Mascot_Kitten":
				_fail("Procedural kitten mascot is in the wrong layout")
				return false
			if _count_render_meshes(kitten) == 0:
				_fail("Kitten GLB was instantiated but contains no visible 3D mesh")
				return false
			var tap_area := kitten.get_node_or_null("Mascot_Tap_Area") as Area3D
			if tap_area == null:
				_fail("Kitten mascot has no interactive tap area")
				return false
			var tap_collision := tap_area.get_node_or_null("CollisionShape3D") as CollisionShape3D
			if tap_collision == null:
				_fail("Kitten tap area has no collision shape")
				return false
			var tap_sphere := tap_collision.shape as SphereShape3D
			if tap_sphere == null or tap_sphere.radius <= 0.0:
				_fail("Kitten tap area has no valid sphere hit target")
				return false
			continue
		var player := entry["player"] as AnimationPlayer
		if player == null:
			_fail("A rigged mascot has no AnimationPlayer")
			return false
		for clip in ["Idle", "Walk", "Special"]:
			if menu._find_animation_name(player, clip).is_empty():
				_fail("Mascot animation clip is missing: " + clip)
				return false
	if menu.is_landscape and menu.get_node_or_null("UI3D_Mascot_Kitten") == null:
		_fail("Profile panel is missing the 3D kitten")
	return true

func _check_city_world(menu: Node) -> bool:
	for required_name in [
		"World_City_Ground", "World_City_Road",
		"World_City_Bench_Left", "World_City_Bench_Right",
		"World_City_Light_Left", "World_City_Light_Right",
		"World_City_Car_Sedan", "World_City_Car_Taxi"
	]:
		if menu.get_node_or_null(required_name) == null:
			_fail("3D city is missing required object: " + required_name)
			return false

	var sidewalk_count := 0
	var marking_count := 0
	var building_count := 0
	var tree_count := 0
	var bush_count := 0
	for child in menu.get_children():
		var child_name := str(child.name)
		if child_name.begins_with("World_City_Sidewalk"):
			sidewalk_count += 1
		elif child_name.begins_with("World_City_Road_Marking_"):
			marking_count += 1
		elif child_name.begins_with("World_City_Building_"):
			building_count += 1
		elif child_name.begins_with("World_City_Tree_"):
			tree_count += 1
		elif child_name.begins_with("World_City_Bush_"):
			bush_count += 1
	if sidewalk_count != 2 or marking_count != 9:
		_fail("City road layout incomplete: %d sidewalks, %d markings" % [sidewalk_count, marking_count])
		return false
	if building_count != 7 or tree_count != 4 or bush_count != 4:
		_fail("City scenery incomplete: %d buildings, %d trees, %d bushes" % [building_count, tree_count, bush_count])
		return false

	# Presence-only checks missed the original bug: the city existed behind the
	# lower UI cards. Verify that road, cars and skyline occupy the visible hero band.
	var road := menu.get_node("World_City_Road") as MeshInstance3D
	var sedan := menu.get_node("World_City_Car_Sedan") as Node3D
	var taxi := menu.get_node("World_City_Car_Taxi") as Node3D
	var skyline := menu.get_node("World_City_Building_03") as Node3D
	var half_width: float = menu.camera.size * menu.last_size.x / menu.last_size.y * 0.5
	if road.position.y < 2.0 or road.position.y > 4.0:
		_fail("City road is outside the visible hero band: y=%s" % road.position.y)
		return false
	if absf(sedan.position.x) < half_width * 0.48 or absf(taxi.position.x) < half_width * 0.65:
		_fail("City vehicles are too close to the center and can be covered by the learning CTA")
		return false
	if absf(sedan.position.x) > half_width or absf(taxi.position.x) > half_width:
		_fail("City vehicles are outside the visible viewport")
		return false
	if skyline.position.y < 5.0:
		_fail("City skyline is hidden below the hero area")
		return false
	return true

func _check_schoolyard(menu: Node) -> bool:
	for required_name in [
		"World_Schoolyard_Ground", "World_Schoolyard_Court",
		"World_Schoolyard_Hoop_Pole", "World_Schoolyard_Hoop_Backboard",
		"World_Schoolyard_Hoop_Rim", "World_Schoolyard_Bench"
	]:
		if menu.get_node_or_null(required_name) == null:
			_fail("Schoolyard is missing required 3D object: " + required_name)
			return false
	var line_count := 0
	for child in menu.get_children():
		if str(child.name).begins_with("World_Schoolyard_Line_"):
			line_count += 1
	if line_count != 4:
		_fail("Schoolyard court markings are incomplete: %d of 4" % line_count)
		return false
	return true

func _check_main_menu(menu: Node) -> bool:
	var expected_subjects := [
		"Математика", "Русский язык", "Физика", "Химия", "География",
		"История", "Информатика", "Татарский язык", "Татарская литература", "Биология"
	]
	for subject_name in expected_subjects:
		var tile := menu.get_node_or_null("UI3D_Category_" + subject_name) as Area3D
		if tile == null:
			_fail("Required subject tile is missing or not clickable: " + subject_name)
			return false
		if not tile.has_meta("action") or str(tile.get_meta("action")) != "category:" + subject_name:
			_fail("Subject tile has no working navigation action: " + subject_name)
			return false
		if tile.get_node_or_null("Tile_Art") == null:
			_fail("Subject tile is missing its PNG artwork: " + subject_name)
			return false

	var expected_features := [
		"UI3D_Feature_Олимпиады",
		"UI3D_Feature_Игровые_задания",
		"UI3D_Feature_Развивающие_игры"
	]
	var expected_feature_actions := ["Олимпиады", "Игровые задания", "Развивающие игры"]
	for index in range(expected_features.size()):
		var feature := menu.get_node_or_null(expected_features[index]) as Area3D
		if feature == null or str(feature.get_meta("action", "")) != expected_feature_actions[index]:
			_fail("Bottom quick-access card is missing or has a broken route: " + expected_features[index])
			return false

	var start_button := menu.get_node_or_null("UI3D_start_learning") as Area3D
	if start_button == null or str(start_button.get_meta("action", "")) != "nav:Школа":
		_fail("Start learning CTA is missing or has no school navigation action")
		return false

	menu._activate("category:Математика")
	if menu.active_panel != "Математика":
		_fail("Subject tap did not open the expected subject section")
		return false
	if menu.get_node_or_null("UI3D_Overlay_Section") == null or menu.get_node_or_null("UI3D_Overlay_Section_Item_0") == null:
		_fail("Subject overlay did not create its 3D panel and actionable items")
		return false

	menu._activate("back")
	menu._show_drawer()
	if menu.get_node_or_null("UI3D_Overlay_Drawer") == null:
		_fail("Side drawer did not open")
		return false
	for index in range(9):
		if menu.get_node_or_null("UI3D_Overlay_Drawer_Item_%d" % index) == null:
			_fail("One of the nine navigation items is missing: %d" % index)
			return false
	menu._activate("close")
	if menu.get_node_or_null("UI3D_Overlay_Drawer") != null:
		_fail("Drawer close action did not clear the overlay")
		return false

	var profile_button := menu.get_node_or_null("UI3D_profile") as Area3D
	if profile_button == null or str(profile_button.get_meta("action", "")) != "nav:Профиль":
		_fail("Profile shortcut must open the profile, not achievements")
		return false
	menu._activate("nav:Профиль")
	if menu.active_panel != "Профиль ученика" or menu.get_node_or_null("UI3D_Overlay_Section") == null:
		_fail("Profile navigation did not open its dedicated section")
		return false
	menu._activate("back")
	menu._activate("nav:Достижения")
	if menu.active_panel != "Достижения" or menu.get_node_or_null("UI3D_Overlay_Achievements") == null:
		_fail("Achievements did not open its dedicated 3D screen")
		return false
	for achievement_id in ["stars", "xp", "lessons", "level"]:
		var achievement := menu.get_node_or_null("UI3D_Overlay_Achievement_" + achievement_id) as Area3D
		if achievement == null or str(achievement.get_meta("action", "")) != "achievement:" + achievement_id:
			_fail("Achievement card is missing or not clickable: " + achievement_id)
			return false
	menu._activate("back")

	menu._activate("class:7")
	if int(menu.selected_class) != 7:
		_fail("Class selection did not update the selected class")
		return false
	if not FileAccess.file_exists("user://znayka_menu.cfg"):
		_fail("Menu progress/profile was not saved to user://")
		return false
	return true

func _run_orientation_checks() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 1280)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var scene := load("res://scenes/main.tscn") as PackedScene
	if scene == null:
		_fail("Main scene failed to load")
		return
	var theme_path := str(ProjectSettings.get_setting("gui/theme/custom", ""))
	if theme_path != "res://resources/default_theme.tres":
		_fail("Global theme is not configured")
		return
	var project_theme := load(theme_path) as Theme
	if project_theme == null or project_theme.default_font == null:
		_fail("Global Noto Sans font could not be loaded")
		return
	for codepoint in [0x04D8, 0x04D9, 0x04E8, 0x04E9, 0x04AE, 0x04AF, 0x0496, 0x0497, 0x04A2, 0x04A3, 0x04BA, 0x04BB]:
		if not project_theme.default_font.has_char(codepoint):
			_fail("Global font is missing Tatar glyph U+%04X" % codepoint)
			return
	var menu := scene.instantiate()
	viewport.add_child(menu)
	await process_frame
	if menu.is_landscape:
		_fail("Portrait layout was not selected")
		return
	if not _check_visual_quality(menu):
		return
	if not _check_city_world(menu):
		return
	if not _check_schoolyard(menu):
		return
	if not _check_mascots(menu):
		return
	if not _check_main_menu(menu):
		return

	var first_entry: Dictionary = menu.mascot_animations[0]
	var first_mascot := first_entry["node"] as Node3D
	menu._play_mascot_action(first_mascot)
	var first_player := first_entry["player"] as AnimationPlayer
	if first_player.current_animation != first_entry["greeting"]:
		_fail("Mascot tap reaction did not start its greeting clip")
		return

	viewport.size = Vector2i(1280, 720)
	await process_frame
	if not menu.is_landscape:
		_fail("Landscape layout was not selected")
		return
	if not _check_mascots(menu):
		return
	if menu.get_node_or_null("UI3D_Category_Математика") == null:
		_fail("Landscape main category layout is missing")
		return
	var bonus_card := menu.get_node_or_null("UI3D_sidebar_bonus") as Area3D
	if bonus_card == null or str(bonus_card.get_meta("action", "")) != "Бонусы и награды":
		_fail("Sidebar bonus card is missing or has no working action")
		return
	var geography := menu.get_node_or_null("UI3D_Category_География") as Area3D
	var history := menu.get_node_or_null("UI3D_Category_История") as Area3D
	if geography == null or history == null or geography.position.y <= history.position.y:
		_fail("Subject cards do not follow the approved 5-by-2 reading order")
		return
	if menu.get_node_or_null("UI3D_side_6") == null or str(menu.get_node("UI3D_side_6").get_meta("action", "")) != "nav:Мир открытий":
		_fail("The seventh sidebar entry must be Мир открытий")
		return
	var kitten := menu.get_node_or_null("UI3D_Mascot_Kitten") as Node3D
	if kitten == null:
		_fail("3D kitten is missing from the right profile panel")
		return
	menu._play_mascot_action(kitten)
	var profile_hit := menu.get_node_or_null("UI3D_Profile_HitArea") as Area3D
	if profile_hit == null or str(profile_hit.get_meta("action", "")) != "nav:Профиль":
		_fail("Landscape profile panel must have a clickable profile hit area")
		return
	var achievements_button := menu.get_node_or_null("UI3D_profile_achievements") as Area3D
	if achievements_button == null or str(achievements_button.get_meta("action", "")) != "nav:Достижения":
		_fail("Profile panel must expose a separate clickable achievements shortcut")
		return

	menu._activate("age:preschool")
	if menu.selected_class != 0 or menu.selected_age != "preschool":
		_fail("Preschool mode did not persist its age/class state")
		return
	for activity_id in ["sound_safari", "word_builder", "shapes_colors"]:
		var activity := menu.get_node_or_null("UI3D_Preschool_Activity_" + activity_id) as Area3D
		if activity == null or str(activity.get_meta("action", "")) != "preschool:" + activity_id:
			_fail("Preschool 3D activity is missing or not clickable: " + activity_id)
			return
		if activity.get_node_or_null("Activity_Art") == null:
			_fail("Preschool activity is missing its PNG artwork: " + activity_id)
			return

	menu._activate("age:primary")
	menu._activate("nav:Мир открытий")
	if menu.active_panel != "3D-мир" or menu.get_node_or_null("UI3D_Overlay_DiscoveryWorld") == null:
		_fail("Мир открытий did not open its dedicated 3D world screen")
		return
	for island_id in ["logic", "nature", "languages", "space"]:
		var island := menu.get_node_or_null("UI3D_Overlay_Discovery_Island_" + island_id) as Area3D
		if island == null or str(island.get_meta("action", "")) != "world:" + island_id:
			_fail("Discovery world island is missing or not clickable: " + island_id)
			return
		if island.get_node_or_null("Island_Art") == null:
			_fail("Discovery island is missing its PNG artwork: " + island_id)
			return
	menu._activate("back")
	print("PASS: 3D preschool activities, 3D discovery islands, profile shortcuts, 10 PNG subject tiles, navigation, saved progress, animated mascots, Tatar glyphs, materials, and both orientations")
	quit(0)
