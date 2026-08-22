extends Node2D

@onready var jogador: CharacterBody2D = $Jogador
@onready var status: Label = $Interface/Status
@onready var painel_vitoria: PanelContainer = $Interface/PainelVitoria

var inicio := Vector2(80, 410)
var modo_sem_colisao := false


func _ready() -> void:
	$Chegada.body_entered.connect(_on_chegada)
	$AreaSecreta.body_entered.connect(_on_area_secreta)
	$ZonaDeQueda.body_entered.connect(_on_zona_de_queda)
	if "--sem-colisao" in OS.get_cmdline_user_args():
		modo_sem_colisao = true
		$Terreno.collision_enabled = false
		status.text = "Etapa sem colisão: o personagem atravessa o cenário."
	if "--foto-final" in OS.get_cmdline_user_args():
		jogador.position = Vector2(1100, 335)
		status.text = "Dois pontos do caminho exigem subir por plataformas de sentido único."


func _process(_delta: float) -> void:
	if modo_sem_colisao and jogador.position.y > 485:
		jogador.position.y = 485
		jogador.velocity = Vector2.ZERO
		return
	if jogador.position.y > 650:
		_reiniciar_jogador()


func _on_chegada(body: Node2D) -> void:
	if body != jogador:
		return
	status.text = "Chegada alcançada depois de 11 pulos obrigatórios!"
	painel_vitoria.visible = true
	jogador.velocity = Vector2.ZERO


func _on_area_secreta(body: Node2D) -> void:
	if body == jogador:
		status.text = "Segredo encontrado: a passagem baixa se mistura ao fundo escuro."


func _on_zona_de_queda(body: Node2D) -> void:
	if body == jogador:
		_reiniciar_jogador()


func _reiniciar_jogador() -> void:
	jogador.position = inicio
	jogador.velocity = Vector2.ZERO
	status.text = "Tente novamente: observe os vãos antes de pular."
