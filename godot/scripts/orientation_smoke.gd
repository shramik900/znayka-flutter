extends SceneTree

func _initialize() -> void:
	call_deferred("_run_orientation_checks")

func _fail(message: String) -> void:
	push_error(message)
	quit(1)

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
	if menu.get_node_or_null("UI3D_Mascot_Corgi") == null:
		_fail("Corgi GLB was not instantiated")
		return
	if menu.get_node_or_null("UI3D_Mascot_Duck") == null:
		_fail("Duck GLB was not instantiated")
		return
	if menu.mascot_animations.size() != 2:
		_fail("Expected two animated mascot controllers, found %d" % menu.mascot_animations.size())
		return
	viewport.size = Vector2i(1280, 720)
	await process_frame
	if not menu.is_landscape:
		_fail("Landscape layout was not selected")
		return
	if menu.get_node_or_null("UI3D_Mascot_Corgi") == null or menu.get_node_or_null("UI3D_Mascot_Duck") == null:
		_fail("One or more GLB mascots are missing in landscape")
		return
	print("PASS: GLB mascots and adaptive portrait/landscape layouts verified")
	quit(0)
