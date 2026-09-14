extends CharacterBody2D


enum PlayerState { idle, walk, jump, run, hurt, attack, death }

const SPEED = 150.0
const SPEED_RUN = 200.0
const JUMP_VELOCITY = -400.0
const MAX_JUMPS = 2

@export var vida_maxima: int = 5
@export var tempo_hurt: float = 0.4
@export var dano_do_golpe: int = 2
@export var quadro_do_golpe: int = 3

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_golpe: Area2D = $AreaGolpe

var status: PlayerState
var vida: int
var tempo_no_hurt := 0.0
var golpe_aplicado := false
var jump_count := 0


func _ready() -> void:
	vida = vida_maxima
	go_to_idle_state()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0

	match status:
		PlayerState.idle:
			idle_state()
		PlayerState.walk:
			walk_state()
		PlayerState.jump:
			jump_state()
		PlayerState.run:
			run_state()
		PlayerState.hurt:
			hurt_state(delta)
		PlayerState.attack:
			attack_state()
		PlayerState.death:
			return

	move_and_slide()
	if is_on_floor():
		jump_count = 0
		if status == PlayerState.jump:
			go_to_idle_state()
	elif status in [PlayerState.idle, PlayerState.walk, PlayerState.run]:
		go_to_jump_state()


func move(speed: float = SPEED) -> void:
	var direction := Input.get_axis("left", "right")
	olhar_para(direction)
	velocity.x = direction * speed


func olhar_para(lado: float) -> void:
	if lado == 0:
		return
	anim.flip_h = lado < 0
	area_golpe.position.x = absf(area_golpe.position.x) * lado


func idle_state() -> void:
	move()
	if Input.is_action_just_pressed("attack"):
		go_to_attack_state()
		return
	if Input.is_action_just_pressed("jump") and try_to_jump():
		go_to_jump_state()
		return
	if velocity.x != 0:
		go_to_walk_state()


func go_to_idle_state() -> void:
	status = PlayerState.idle
	anim.modulate = Color.WHITE
	anim.play("idle")


func walk_state() -> void:
	move()
	if Input.is_action_just_pressed("attack"):
		go_to_attack_state()
		return
	if Input.is_action_just_pressed("jump") and try_to_jump():
		go_to_jump_state()
		return
	if velocity.x == 0:
		go_to_idle_state()
		return
	if Input.is_action_pressed("run"):
		go_to_run_state()


func go_to_walk_state() -> void:
	status = PlayerState.walk
	anim.play("walk")


func run_state() -> void:
	move(SPEED_RUN)
	if Input.is_action_just_pressed("attack"):
		go_to_attack_state()
		return
	if Input.is_action_just_pressed("jump") and try_to_jump():
		go_to_jump_state()
		return
	if velocity.x == 0:
		go_to_idle_state()
		return
	if not Input.is_action_pressed("run"):
		go_to_walk_state()


func go_to_run_state() -> void:
	status = PlayerState.run
	anim.play("run")


func jump_state() -> void:
	move(SPEED_RUN if Input.is_action_pressed("run") else SPEED)
	if Input.is_action_just_pressed("jump") and try_to_jump():
		anim.stop()
		anim.play("jump")


func try_to_jump() -> bool:
	if jump_count >= MAX_JUMPS:
		return false
	jump_count += 1
	velocity.y = JUMP_VELOCITY
	return true


func go_to_jump_state() -> void:
	status = PlayerState.jump
	anim.play("jump")


func levar_dano(quantidade: int) -> void:
	if quantidade <= 0 or status in [PlayerState.hurt, PlayerState.death]:
		return
	vida = maxi(0, vida - quantidade)
	print("vida: ", vida)
	if vida == 0:
		morrer()
		return
	go_to_hurt_state()


func go_to_hurt_state() -> void:
	status = PlayerState.hurt
	anim.play("hurt")
	anim.modulate = Color(1, 0.4, 0.4)
	tempo_no_hurt = 0.0
	velocity.x = 0
	area_golpe.monitoring = false


func hurt_state(delta: float) -> void:
	tempo_no_hurt += delta
	anim.modulate.a = 0.45 if int(tempo_no_hurt / 0.06) % 2 else 1.0
	if tempo_no_hurt >= tempo_hurt:
		go_to_idle_state()


func morrer() -> void:
	status = PlayerState.death
	anim.modulate = Color.WHITE
	anim.play("death")
	velocity = Vector2.ZERO
	area_golpe.monitoring = false
	set_physics_process(false)


func go_to_attack_state() -> void:
	status = PlayerState.attack
	anim.stop()
	anim.play("attack")
	velocity.x = 0
	golpe_aplicado = false
	area_golpe.monitoring = true


func attack_state() -> void:
	if not golpe_aplicado and anim.frame >= quadro_do_golpe:
		golpe_aplicado = true
		for corpo in area_golpe.get_overlapping_bodies():
			if corpo != self and corpo.has_method("levar_dano"):
				corpo.levar_dano(dano_do_golpe)
	if not anim.is_playing():
		area_golpe.monitoring = false
		go_to_idle_state()
