extends SceneTree


func _init() -> void:
	call_deferred("run_tests")


func run_tests() -> void:
	var failures := 0
	for scenario in [["Rapido", -1.0], ["Rapido", 1.0], ["Grande", -1.0], ["Grande", 1.0]]:
		var enemy_name: String = scenario[0]
		var arena := load("res://scenes/combate.tscn").instantiate() as Node2D
		root.add_child(arena)
		var player = arena.get_node("Jogador")
		var enemy = arena.get_node("Zumbis/" + enemy_name)
		for other in arena.get_node("Zumbis").get_children():
			if other != enemy:
				other.set_physics_process(false)
		player.position = enemy.position + Vector2(90 * scenario[1], 0)
		var attacked := false
		for frame in 210:
			await physics_frame
			attacked = attacked or enemy.status == enemy.ZumbiState.attack
			if player.vida < player.vida_maxima:
				break
		if not attacked or player.vida == player.vida_maxima:
			failures += 1
			printerr("FAIL: ", enemy_name, " ataca sem atingir jogador parado; distancia configurada=", enemy.distancia_de_ataque, "; distancia real=", enemy.global_position.distance_to(player.global_position))
		arena.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: rapido e grande perseguem e acertam dos dois lados na cena real")
	quit(1 if failures else 0)
