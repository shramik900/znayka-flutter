extends SceneTree

func _initialize() -> void:
	call_deferred("_run_orientation_checks")

func _run_orientation_checks() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 1280)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var scene := load("res://scenes/main.tscn") as PackedScene
	assert(scene != null, "Main scene failed to load")
	var menu := scene.instantiate()
	viewport.add_child(menu)
	await process_frame
	assert(not menu.is_landscape, "Portrait layout was not selected")
	assert(menu.get_node_or_null("UI3D_Mascot_Corgi") != null, "Corgi GLB was not instantiated")
	assert(menu.get_node_or_null("UI3D_Mascot_Duck") != null, "Duck GLB was not instantiated")
	assert(menu.mascot_animations.size() == 2, "Embedded mascot animations were not found")
	viewport.size = Vector2i(1280, 720)
	await process_frame
	assert(menu.is_landscape, "Landscape layout was not selected")
	assert(menu.get_node_or_null("UI3D_Mascot_Corgi") != null, "Corgi GLB missing in landscape")
	assert(menu.get_node_or_null("UI3D_Mascot_Duck") != null, "Duck GLB missing in landscape")
	print("PASS: Godot menu layout adapts to portrait and landscape viewports")
	quit(0)
