extends Node2D


@onready var jogador: CharacterBody2D = $Jogador
@onready var status: Label = $Interface/Status
@onready var mensagem: Label = $Interface/Mensagem


func _process(_delta: float) -> void:
	var restantes := 0
	for zumbi in $Zumbis.get_children():
		if zumbi.vida > 0:
			restantes += 1
	status.text = "VIDA %d/%d     ZUMBIS %d/3" % [jogador.vida, jogador.vida_maxima, restantes]
	if jogador.vida == 0:
		mensagem.text = "Voce morreu. R: tentar novamente"
	elif restantes == 0:
		mensagem.text = "Arena concluida! R: jogar novamente"
	else:
		mensagem.text = "A/D: andar  Espaco: pular  J: atacar\nShift: correr  R: reiniciar"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
