extends SceneTree


func _init() -> void:
	var ice_land_scene := load("res://scenes/ice_land.tscn") as PackedScene
	var ice_land := ice_land_scene.instantiate()
	var camera := ice_land.find_child("Camera2D", true, false) as Camera2D
	var terrain := ice_land.get_node("tile/terrain") as TileMapLayer
	var viewport_height := int(ProjectSettings.get_setting("display/window/size/viewport_height"))
	var terrain_bottom := (
		int(terrain.position.y)
		+ terrain.get_used_rect().end.y * terrain.tile_set.tile_size.y
	)

	if camera == null:
		printerr("FAIL: a cena ice_land nao possui uma Camera2D")
		ice_land.free()
		quit(1)
		return

	if camera.limit_bottom <= viewport_height:
		printerr(
			"FAIL: a Camera2D da ice_land para em y=",
			camera.limit_bottom,
			" e nao acompanha as descidas",
		)
		ice_land.free()
		quit(1)
		return

	if camera.limit_bottom != terrain_bottom:
		printerr(
			"FAIL: o limite inferior deve terminar junto ao terreno em y=",
			terrain_bottom,
			", mas esta em y=",
			camera.limit_bottom,
		)
		ice_land.free()
		quit(1)
		return

	print("PASS: a Camera2D da ice_land acompanha as descidas")
	ice_land.free()
	quit(0)
