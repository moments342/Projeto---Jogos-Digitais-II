extends SceneTree


func _init() -> void:
	call_deferred("run_tests")


func run_tests() -> void:
	var player_scene := load("res://entities/player.tscn") as PackedScene
	var player := player_scene.instantiate()
	root.add_child(player)
	player.set_physics_process(false)

	var state_values: Dictionary = player.State
	if player.state != state_values.IDLE:
		fail("o personagem nao inicia no estado parado", player)
		return

	for animation_name in [&"idle", &"walk", &"jump", &"crouch"]:
		if not player.sprite.sprite_frames.has_animation(animation_name):
			fail("a animacao %s nao existe" % animation_name, player)
			return

	var capsule := player.collision_shape.shape as CapsuleShape2D
	var normal_height := capsule.height
	var normal_position: Vector2 = player.collision_shape.position
	var normal_scale: Vector2 = player.sprite.scale

	player.go_to_crouching()
	if player.state != state_values.CROUCHING:
		fail("go_to_crouching nao troca para o estado agachado", player)
		return
	if capsule.height >= normal_height:
		fail("o colisor nao encolhe ao agachar", player)
		return
	if player.sprite.scale.y >= normal_scale.y:
		fail("o quadro de parado nao e reduzido ao agachar", player)
		return

	Input.action_press("ui_down")
	player.process_crouching()
	if player.state != state_values.CROUCHING:
		fail("o personagem nao permanece agachado com a tecla segurada", player)
		return
	Input.action_release("ui_down")
	player.process_crouching()
	if player.state != state_values.IDLE:
		fail("o personagem nao volta ao estado parado ao levantar", player)
		return

	if capsule.height != normal_height:
		fail("o colisor nao recupera a altura original", player)
		return
	if player.collision_shape.position != normal_position:
		fail("o colisor nao recupera a posicao original", player)
		return
	if player.sprite.scale != normal_scale:
		fail("o personagem nao recupera o tamanho original", player)
		return

	if not player.try_to_jump():
		fail("o primeiro pulo foi bloqueado", player)
		return
	player.go_to_jumping()
	if player.state != state_values.JUMPING or player.jump_count != 1:
		fail("o primeiro pulo nao foi registrado", player)
		return

	if not player.try_to_jump() or player.jump_count != 2:
		fail("o segundo pulo nao foi registrado", player)
		return

	if player.try_to_jump() or player.jump_count != 2:
		fail("o personagem ultrapassou o limite de dois pulos", player)
		return

	var floor_body := StaticBody2D.new()
	var floor_collision := CollisionShape2D.new()
	var floor_shape := RectangleShape2D.new()
	floor_shape.size = Vector2(200.0, 20.0)
	floor_collision.shape = floor_shape
	floor_body.position = Vector2(0.0, 40.0)
	floor_body.add_child(floor_collision)
	root.add_child(floor_body)

	player.position = Vector2.ZERO
	player.velocity = Vector2.ZERO
	player.go_to_jumping()
	player.set_physics_process(true)

	for frame in 120:
		await physics_frame
		if player.is_on_floor() and player.jump_count == 0:
			break
		if frame == 119:
			fail("o contador de pulos nao zerou ao tocar o chao", player, floor_body)
			return

	print("PASS: maquina de estados, agachar, colisor e pulo duplo validados")
	player.queue_free()
	floor_body.queue_free()
	await process_frame
	quit(0)


func fail(message: String, player: Node, floor_body: Node = null) -> void:
	printerr("FAIL: ", message)
	Input.action_release("ui_accept")
	Input.action_release("ui_down")
	player.queue_free()
	if floor_body != null:
		floor_body.queue_free()
	quit(1)
