extends SceneTree

func _initialize() -> void:
	call_deferred("_run_orientation_checks")

func _fail(message: String) -> void:
	push_error(message)
	quit(1)

func _check_mascots(menu: Node) -> bool:
	for mascot_name in ["Schoolboy", "TinToyRobot"]:
		var mascot := menu.get_node_or_null("UI3D_Mascot_" + mascot_name) as Node3D
		if mascot == null:
			_fail(mascot_name + " GLB was not instantiated")
			return false
	if menu.mascot_animations.size() != 2:
		_fail("Expected two mascot animation controllers, found %d" % menu.mascot_animations.size())
		return false
	for entry in menu.mascot_animations:
		var player := entry["player"] as AnimationPlayer
		if player == null:
			_fail("A mascot has no AnimationPlayer")
			return false
		for clip in ["Idle", "Walk", "Special"]:
			if menu._find_animation_name(player, clip).is_empty():
				_fail("Mascot animation clip is missing: " + clip)
				return false
	return true

func _check_main_menu(menu: Node) -> bool:
	var expected_tiles := [
		"UI3D_Category_Обучающие игры",
		"UI3D_Category_Школа материалов",
		"UI3D_Category_Мини-игры",
		"UI3D_Category_3D-мир",
		"UI3D_Category_Дополнительно"
	]
	for node_name in expected_tiles:
		var tile := menu.get_node_or_null(node_name) as Area3D
		if tile == null:
			_fail("Main category tile is missing or not clickable: " + node_name)
			return false
		if not tile.has_meta("action"):
			_fail("Main category tile has no action: " + node_name)
			return false
		if tile.get_node_or_null("Tile_Art") == null:
			_fail("Main category tile is missing its PNG artwork: " + node_name)
			return false

	for index in range(3):
		if menu.get_node_or_null("UI3D_age_%d" % index) == null:
			_fail("Age selector is missing: %d" % index)
			return false

	menu._activate("category:Обучающие игры")
	if menu.active_panel != "Обучающие игры":
		_fail("Category tap did not open the expected section")
		return false
	if menu.get_node_or_null("UI3D_Overlay_Section") == null or menu.get_node_or_null("UI3D_Overlay_Section_Item_0") == null:
		_fail("Section overlay did not create its 3D panel and actionable items")
		return false

	menu._activate("back")
	if menu.get_node_or_null("UI3D_Category_Обучающие игры") == null:
		_fail("Back action did not restore the main menu")

	menu._show_drawer()
	if menu.get_node_or_null("UI3D_Overlay_Drawer") == null or menu.get_node_or_null("UI3D_Overlay_Drawer_Item_0") == null:
		_fail("Side drawer did not create its panel and navigation items")
		return false
	menu._activate("close")
	if menu.get_node_or_null("UI3D_Overlay_Drawer") != null:
		_fail("Drawer close action did not clear the overlay")
		return false

	menu._activate("age:senior")
	if int(menu.selected_class) != 7:
		_fail("Senior age selector did not update the selected class")
		return false
	menu._activate("age:primary")
	if int(menu.selected_class) != 3:
		_fail("Primary age selector did not update the selected class")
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
	var menu := scene.instantiate()
	viewport.add_child(menu)
	await process_frame
	if menu.is_landscape:
		_fail("Portrait layout was not selected")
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
	if menu.get_node_or_null("UI3D_Category_Обучающие игры") == null:
		_fail("Landscape main category layout is missing")
		return
	print("PASS: 5 PNG category tiles, age selectors, drawer, section navigation, saved progress, animated GLBs and both orientations")
	quit(0)
