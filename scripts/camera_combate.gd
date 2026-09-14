extends Camera2D


var jogador: Node2D


func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("player") as Node2D
	if jogador != null:
		global_position = jogador.global_position
		reset_smoothing()


func _physics_process(_delta: float) -> void:
	if is_instance_valid(jogador):
		global_position = jogador.global_position
