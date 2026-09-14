extends CharacterBody2D


enum ZumbiState { idle, chase, attack, hurt, death }

@export var vida_maxima: int = 4
@export var velocidade: float = 35.0
@export var dano: int = 1
@export var distancia_de_ataque: float = 32.0
@export var distancia_de_visao: float = 130.0
@export var animacao_de_andar: String = "walk"
@export var tempo_entre_ataques: float = 1.2
@export var tempo_hurt: float = 0.25
@export var quadro_do_golpe: int = 3
@export_range(0.0, 600.0) var forca_knockback: float = 180.0
@export_range(1.0, 2400.0) var desaceleracao_knockback: float = 720.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_ataque: Area2D = $AreaAtaque
@onready var cor_normal: Color = anim.modulate

var vida: int
var status: ZumbiState
var tempo_no_hurt := 0.0
var tempo_do_ataque := 0.0
var golpe_aplicado := false


func _ready() -> void:
	vida = vida_maxima
	go_to_idle_state()


func alvo() -> Node2D:
	var jogador := get_tree().get_first_node_in_group("player") as Node2D
	if jogador == null or jogador.get("vida") == 0:
		return null
	return jogador


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	match status:
		ZumbiState.idle:
			idle_state()
		ZumbiState.chase:
			chase_state()
		ZumbiState.attack:
			attack_state(delta)
		ZumbiState.hurt:
			hurt_state(delta)
		ZumbiState.death:
			death_state(delta)
	move_and_slide()


func go_to_idle_state() -> void:
	status = ZumbiState.idle
	anim.modulate = cor_normal
	anim.play("idle")
	velocity.x = 0
	area_ataque.monitoring = false


func idle_state() -> void:
	var p := alvo()
	if p != null and global_position.distance_to(p.global_position) <= distancia_de_visao:
		go_to_chase_state()


func go_to_chase_state() -> void:
	status = ZumbiState.chase
	anim.modulate = cor_normal
	velocity.x = 0
	anim.play(animacao_de_andar)
	area_ataque.monitoring = false


func chase_state() -> void:
	var p := alvo()
	if p == null:
		go_to_idle_state()
		return
	var distancia := global_position.distance_to(p.global_position)
	if distancia > distancia_de_visao:
		go_to_idle_state()
		return
	if distancia <= distancia_de_ataque:
		go_to_attack_state()
		return
	var lado := signf(p.global_position.x - global_position.x)
	velocity.x = lado * velocidade
	olhar_para(lado)


func olhar_para(lado: float) -> void:
	if lado == 0:
		return
	anim.flip_h = lado < 0
	area_ataque.position.x = absf(area_ataque.position.x) * lado


func go_to_attack_state() -> void:
	status = ZumbiState.attack
	anim.stop()
	anim.play("attack")
	velocity.x = 0
	tempo_do_ataque = 0.0
	golpe_aplicado = false
	var p := alvo()
	if p != null:
		olhar_para(signf(p.global_position.x - global_position.x))
	area_ataque.monitoring = true


func attack_state(delta: float) -> void:
	tempo_do_ataque += delta
	if not golpe_aplicado and anim.frame >= quadro_do_golpe:
		golpe_aplicado = true
		for corpo in area_ataque.get_overlapping_bodies():
			if corpo != self and corpo.is_in_group("player") and corpo.has_method("levar_dano"):
				corpo.levar_dano(dano)
	if tempo_do_ataque >= tempo_entre_ataques:
		area_ataque.monitoring = false
		var p := alvo()
		if p == null:
			go_to_idle_state()
		elif global_position.distance_to(p.global_position) <= distancia_de_ataque:
			go_to_attack_state()
		else:
			go_to_chase_state()


func levar_dano(quantidade: int) -> void:
	if quantidade <= 0 or status in [ZumbiState.death, ZumbiState.hurt]:
		return
	vida = maxi(0, vida - quantidade)
	aplicar_impacto()
	if vida == 0:
		go_to_death_state()
		return
	go_to_hurt_state()


func aplicar_impacto() -> void:
	var p := alvo()
	var lado := signf(global_position.x - p.global_position.x) if p != null else 0.0
	if lado == 0:
		lado = 1.0 if anim.flip_h else -1.0
	velocity.x = lado * forca_knockback
	anim.modulate = Color(1, 0.4, 0.4)


func go_to_hurt_state() -> void:
	status = ZumbiState.hurt
	anim.play("hurt")
	tempo_no_hurt = 0.0
	area_ataque.monitoring = false


func hurt_state(delta: float) -> void:
	tempo_no_hurt += delta
	velocity.x = move_toward(velocity.x, 0, desaceleracao_knockback * delta)
	if tempo_no_hurt >= tempo_hurt:
		go_to_chase_state()


func go_to_death_state() -> void:
	status = ZumbiState.death
	anim.play("death")
	tempo_no_hurt = 0.0
	area_ataque.monitoring = false
	await anim.animation_finished
	queue_free()


func death_state(delta: float) -> void:
	tempo_no_hurt += delta
	velocity.x = move_toward(velocity.x, 0, desaceleracao_knockback * delta)
	if tempo_no_hurt >= tempo_hurt:
		anim.modulate = cor_normal
		velocity = Vector2.ZERO
		$CollisionShape2D.set_deferred("disabled", true)
		set_physics_process(false)
