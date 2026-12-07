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
	viewport.size = Vector2i(1280, 720)
	await process_frame
	assert(menu.is_landscape, "Landscape layout was not selected")
	print("PASS: Godot menu layout adapts to portrait and landscape viewports")
	quit(0)
