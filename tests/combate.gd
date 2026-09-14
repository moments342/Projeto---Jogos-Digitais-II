extends SceneTree


var failures := 0


func _init() -> void:
	call_deferred("run_tests")


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", message)


func tick(count: int = 3) -> void:
	for frame in count:
		await physics_frame
	await process_frame


func run_tests() -> void:
	var arena := load("res://scenes/combate.tscn").instantiate() as Node2D
	root.add_child(arena)
	current_scene = arena
	var player = arena.get_node("Jogador")
	var zombies := arena.get_node("Zumbis").get_children()
	check(get_nodes_in_group("player").size() == 1, "apenas o sobrevivente deve ser alvo")
	check(arena.get_node("Camera2D").jogador == player, "camera deve encontrar o jogador pelo grupo")
	for zombie in zombies:
		check(zombie.get_script() == zombies[0].get_script(), "os tres zumbis devem compartilhar o script")
		check(zombie.status == zombie.ZumbiState.idle, "zumbi deve iniciar parado")
		for name in [&"attack", &"hurt", &"death"]:
			check(not zombie.anim.sprite_frames.get_animation_loop(name), "animacao do zumbi nao pode repetir: " + name)
	await tick(15)
	check(player.is_on_floor(), "sobrevivente deve pousar no TileMapLayer")
	for zombie in zombies:
		check(zombie.is_on_floor(), "zumbi deve pousar na arena")
		zombie.set_physics_process(false)
	player.set_physics_process(false)
	for name in [&"attack", &"hurt", &"death", &"jump"]:
		check(not player.anim.sprite_frames.get_animation_loop(name), "animacao do jogador nao pode repetir: " + name)
	check(player.anim.sprite_frames.get_animation_speed("jump") == 17.0, "pulo deve tocar a 17 fps")
	check(InputMap.action_has_event("run", key_event(KEY_SHIFT)), "Shift deve estar mapeado para correr")
	check(InputMap.action_has_event("attack", key_event(KEY_J)), "J deve estar mapeado para atacar")
	check(InputMap.action_has_event("left", key_event(KEY_LEFT)), "seta esquerda deve andar")
	check(InputMap.action_has_event("right", key_event(KEY_RIGHT)), "seta direita deve andar")

	var expected := [[4, 35.0, 1, 32.0, 130.0, 1.2], [2, 110.0, 1, 38.0, 140.0, 0.6], [8, 25.0, 2, 40.0, 120.0, 2.0]]
	for i in zombies.size():
		var z = zombies[i]
		check([z.vida_maxima, z.velocidade, z.dano, z.distancia_de_ataque, z.distancia_de_visao, z.tempo_entre_ataques] == expected[i], "balanceamento corpo a corpo: " + z.name)
		player.position = z.position + Vector2(z.distancia_de_visao + 10, 0)
		z.idle_state()
		check(z.status == z.ZumbiState.idle, "fora da visao deve continuar parado")
		player.position.x = z.position.x + z.distancia_de_visao - 5
		z.idle_state()
		check(z.status == z.ZumbiState.chase, "entrar na visao deve iniciar perseguicao")
		z.chase_state()
		check(z.velocity.x == z.velocidade, "perseguicao deve usar velocidade exportada")
		player.position.x = z.position.x + z.distancia_de_visao + 10
		z.chase_state()
		check(z.status == z.ZumbiState.idle and z.velocity.x == 0, "fora da visao deve desistir e parar")

		for side in [-1.0, 1.0]:
			player.vida = player.vida_maxima
			player.go_to_idle_state()
			player.position = z.position + Vector2(side * (z.distancia_de_ataque - 0.5), 0)
			z.go_to_chase_state()
			z.chase_state()
			z.anim.pause()
			await tick()
			check(z.status == z.ZumbiState.attack and z.velocity.x == 0, "perto deve parar e atacar")
			check(signf(z.area_ataque.position.x) == side, "area do zumbi deve acompanhar direcao")
			z.anim.frame = z.quadro_do_golpe - 1
			z.attack_state(0.01)
			check(player.vida == 5, "preparo do ataque nao pode causar dano")
			z.anim.frame = z.quadro_do_golpe
			z.attack_state(0.01)
			check(player.vida == 5 - z.dano, "golpe deve acertar no alcance configurado dos dois lados: " + z.name)
			player.levar_dano(1)
			check(player.vida == 5 - z.dano, "hurt deve recusar dano repetido")
			player.hurt_state(player.tempo_hurt)
			check(player.status == player.PlayerState.idle and player.anim.modulate == Color.WHITE, "hurt deve sair pelo tempo e restaurar cor")
			z.attack_state(0.01)
			check(player.vida == 5 - z.dano, "um ataque nao pode causar dano duas vezes")
			z.attack_state(z.tempo_entre_ataques)
			check(z.anim.frame == 0 and not z.golpe_aplicado, "novo ataque deve reiniciar animacao e marcador")
			z.anim.pause()
			player.position.x = z.position.x - side * 65
			await tick()
			z.anim.frame = z.quadro_do_golpe
			z.attack_state(0.01)
			check(player.vida == 5 - z.dano, "golpe nao pode virar ou acertar pelas costas")
			player.go_to_idle_state()
			player.vida = 5
			player.position = z.position + Vector2(side * 65, 0)
			z.go_to_attack_state()
			z.anim.pause()
			await tick()
			z.anim.frame = z.quadro_do_golpe
			z.attack_state(0.01)
			check(player.vida == 5, "golpe do zumbi deve errar a 65 px em ambos os lados")
		z.go_to_idle_state()

	# Every variant recoils away from the player, then recovers its normal color.
	for z in zombies:
		for side in [-1.0, 1.0]:
			z.vida = z.vida_maxima
			z.go_to_idle_state()
			player.vida = 5
			player.position = z.position - Vector2(side * 75, 0)
			var before_hit: Vector2 = z.position
			z.levar_dano(1)
			check(signf(z.velocity.x) == side, "knockback deve afastar do jogador: " + z.name)
			check(z.anim.modulate == Color(1, 0.4, 0.4), "hit deve deixar zumbi vermelho")
			z.set_physics_process(true)
			await tick(4)
			check((z.position.x - before_hit.x) * side > 0, "knockback deve deslocar o corpo na fisica")
			var recoil_speed: float = z.velocity.x
			z.levar_dano(1)
			check(z.vida == z.vida_maxima - 1 and z.velocity.x == recoil_speed, "invulnerabilidade nao deve reiniciar impacto")
			await tick(18)
			check(z.anim.modulate == z.cor_normal, "fim do hurt deve restaurar a cor")
			z.set_physics_process(false)
		z.go_to_idle_state()

	var slow = zombies[0]
	for side in [-1.0, 1.0]:
		slow.vida = 4
		slow.go_to_idle_state()
		player.vida = 5
		player.position = slow.position - Vector2(side * 44, 0)
		player.olhar_para(side)
		player.go_to_attack_state()
		player.anim.pause()
		await tick()
		check(signf(player.area_golpe.position.x) == side, "area do jogador deve virar")
		# Keep the animation playing while selecting its impact frame.
		player.anim.play("attack")
		player.anim.frame = player.quadro_do_golpe - 1
		player.attack_state()
		check(slow.vida == 4, "preparo do jogador nao pode causar dano")
		player.anim.frame = player.quadro_do_golpe
		player.attack_state()
		check(slow.vida == 2 and player.vida == 5, "golpe deve acertar de ambos os lados sem autodano")
		slow.hurt_state(slow.tempo_hurt)
		player.attack_state()
		check(slow.vida == 2, "jogador deve causar dano uma vez por ataque")
		player.levar_dano(1)
		check(not player.area_golpe.monitoring and player.status == player.PlayerState.hurt, "dano deve interromper e desligar golpe")
		player.hurt_state(player.tempo_hurt)

	# Exercise a complete real-time attack, including animation-driven exit.
	player.position = slow.position - Vector2(44, 0)
	player.olhar_para(1)
	slow.vida = 4
	slow.go_to_idle_state()
	player.go_to_attack_state()
	player.set_physics_process(true)
	await tick(50)
	check(slow.vida == 2, "ataque completo deve causar dano no motor")
	check(player.status == player.PlayerState.idle and not player.area_golpe.monitoring, "fim da animacao deve encerrar ataque")
	player.set_physics_process(false)

	Input.action_press("right")
	Input.action_press("run")
	player.go_to_walk_state()
	player.walk_state()
	check(player.status == player.PlayerState.run, "Shift deve entrar em corrida a partir de walk")
	player.run_state()
	check(player.velocity.x == player.SPEED_RUN, "corrida deve usar velocidade maior")
	Input.action_release("run")
	player.run_state()
	check(player.status == player.PlayerState.walk, "soltar Shift deve voltar a andar")
	Input.action_release("right")
	player.walk_state()
	check(player.status == player.PlayerState.idle, "soltar direcao deve parar")
	player.jump_count = 0
	check(player.try_to_jump() and player.try_to_jump() and not player.try_to_jump(), "pulo duplo deve manter limite")
	player.go_to_jump_state()
	player.set_physics_process(true)
	await tick(70)
	check(player.is_on_floor() and player.jump_count == 0, "pouso deve reiniciar pulos")
	player.set_physics_process(false)

	# Run into both arena walls with actual physics and directional input.
	for boundary in [[32.0, "left"], [928.0, "right"]]:
		player.position = Vector2(boundary[0], 146)
		player.velocity = Vector2.ZERO
		player.go_to_idle_state()
		Input.action_press(boundary[1])
		player.set_physics_process(true)
		await tick(20)
		check(player.position.x >= 25.0 and player.position.x <= 935.0, "paredes devem conter jogador")
		Input.action_release(boundary[1])
		player.set_physics_process(false)

	# Lethal hits also recoil; the corpse then freezes before being freed.
	for z in zombies:
		z.go_to_idle_state()
		player.position = z.position - Vector2(75, 0)
		z.set_physics_process(true)
		z.levar_dano(100)
		var hit_position: Vector2 = z.position
		check(z.anim.modulate == Color(1, 0.4, 0.4), "hit letal tambem deve ficar vermelho")
		await tick(3)
		check(is_instance_valid(z), "morte deve aguardar animacao")
		check(z.position.x > hit_position.x, "hit letal tambem deve causar knockback")
		await tick(17)
		var death_position: Vector2 = z.position
		await tick(3)
		check(z.position == death_position and not z.is_physics_processing(), "cadaver nao deve afundar")
		check(z.anim.modulate == z.cor_normal, "vermelho da morte deve ser temporario")
		check(z.get_node("CollisionShape2D").disabled and not z.area_ataque.monitoring, "morte deve desligar corpo e ataque")
		await tick(45)
		check(not is_instance_valid(z), "zumbi deve sumir depois de death")

	player.go_to_idle_state()
	player.go_to_attack_state()
	player.levar_dano(100)
	check(player.vida == 0 and player.status == player.PlayerState.death, "dano letal deve matar jogador")
	check(not player.is_physics_processing() and not player.area_golpe.monitoring, "morte deve parar fisica e hitbox")
	player.levar_dano(1)
	check(player.vida == 0, "jogador morto nao pode perder mais vida")
	await tick(50)
	check(player.anim.animation == &"death" and not player.anim.is_playing(), "morte deve permanecer no ultimo quadro")
	var restart_event := key_event(KEY_R)
	restart_event.pressed = true
	Input.parse_input_event(restart_event)
	await tick(5)
	check(current_scene != null and current_scene.get_node("Jogador").vida == 5, "R deve reiniciar com vida cheia")
	check(current_scene != null and current_scene.get_node("Zumbis").get_child_count() == 3, "R deve restaurar os tres zumbis")
	restart_event.pressed = false
	Input.parse_input_event(restart_event)
	current_scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: arena, IA, combate, knockback bilateral e letal, vermelho temporario, corrida, pulo e morte")
	quit(1 if failures else 0)


func key_event(key: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = key
	return event
