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
		_fail("Expected two animated mascot controllers, found %d" % menu.mascot_animations.size())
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
	print("PASS: Schoolboy + robot GLBs, named animations, tap reaction and portrait/landscape layouts verified")
	quit(0)
