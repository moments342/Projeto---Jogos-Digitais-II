extends SceneTree


func _init() -> void:
	var game_scene := load("res://scenes/game.tscn") as PackedScene
	var game := game_scene.instantiate()
	var camera := game.get_node("Player/Camera2D") as Camera2D
	var viewport_height := int(ProjectSettings.get_setting("display/window/size/viewport_height"))

	if camera.limit_top >= 0:
		printerr("FAIL: a Camera2D nao consegue acompanhar as subidas acima de y=0")
		game.free()
		quit(1)
		return

	if camera.limit_bottom != viewport_height:
		printerr(
			"FAIL: o limite inferior da Camera2D deve acompanhar o viewport ",
			viewport_height,
			", mas e ",
			camera.limit_bottom,
		)
		game.free()
		quit(1)
		return

	for layer_name in ["5", "4"]:
		var layer := game.get_node("ParallaxBackground/" + layer_name) as ParallaxLayer
		var sprite := layer.get_node("Sprite2D") as Sprite2D
		var repeat_height := sprite.region_rect.size.y

		if layer.motion_mirroring.y != repeat_height:
			printerr(
				"FAIL: a camada ",
				layer_name,
				" nao repete verticalmente; esperado ",
				repeat_height,
				", atual ",
				layer.motion_mirroring.y,
			)
			game.free()
			quit(1)
			return

	print(
		"PASS: a Camera2D acompanha as subidas, para embaixo em y=",
		camera.limit_bottom,
		" e as camadas 5 e 4 repetem verticalmente",
	)
	game.free()
	quit(0)
