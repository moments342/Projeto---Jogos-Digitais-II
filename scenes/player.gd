extends CharacterBody2D


enum State {
	IDLE,
	WALKING,
	JUMPING,
	CROUCHING,
}

const SPEED = 200.0
const JUMP_VELOCITY = -375.0
const MAX_JUMPS = 2
const CROUCH_COLLIDER_HEIGHT = 10.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var state: State
var jump_count := 0
var normal_collider_height: float
var normal_collider_position: Vector2
var normal_sprite_scale: Vector2
var normal_sprite_position: Vector2


func _ready() -> void:
	collision_shape.shape = collision_shape.shape.duplicate()
	var capsule := collision_shape.shape as CapsuleShape2D
	normal_collider_height = capsule.height
	normal_collider_position = collision_shape.position
	normal_sprite_scale = sprite.scale
	normal_sprite_position = sprite.position
	go_to_idle()
	return


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0

	var direction := Input.get_axis("ui_left", "ui_right")
	update_facing_direction(direction)

	match state:
		State.IDLE:
			process_idle(direction)
		State.WALKING:
			process_walking(direction)
		State.JUMPING:
			process_jumping(direction)
		State.CROUCHING:
			process_crouching()

	move_and_slide()

	if is_on_floor():
		jump_count = 0
		if state == State.JUMPING:
			go_to_idle()
			return
	elif state != State.JUMPING:
		go_to_jumping()
		return


func process_idle(direction: float) -> void:
	velocity.x = move_toward(velocity.x, 0, SPEED)

	if Input.is_action_just_pressed("ui_accept") and try_to_jump():
		go_to_jumping()
		return

	if Input.is_action_pressed("ui_down"):
		go_to_crouching()
		return

	if direction != 0:
		velocity.x = direction * SPEED
		go_to_walking()
		return


func go_to_idle() -> void:
	restore_normal_size()
	sprite.play("idle")
	state = State.IDLE
	return


func process_walking(direction: float) -> void:
	velocity.x = direction * SPEED

	if Input.is_action_just_pressed("ui_accept") and try_to_jump():
		go_to_jumping()
		return

	if direction == 0:
		go_to_idle()
		return


func go_to_walking() -> void:
	restore_normal_size()
	sprite.play("walk")
	state = State.WALKING
	return


func process_jumping(direction: float) -> void:
	velocity.x = direction * SPEED

	if Input.is_action_just_pressed("ui_accept"):
		try_to_jump()
		return


func go_to_jumping() -> void:
	restore_normal_size()
	sprite.play("jump")
	state = State.JUMPING
	return


func process_crouching() -> void:
	velocity.x = move_toward(velocity.x, 0, SPEED)

	if not Input.is_action_pressed("ui_down"):
		go_to_idle()
		return


func go_to_crouching() -> void:
	var capsule := collision_shape.shape as CapsuleShape2D
	capsule.height = CROUCH_COLLIDER_HEIGHT
	collision_shape.position.y = (
		normal_collider_position.y
		+ (normal_collider_height - CROUCH_COLLIDER_HEIGHT) / 2.0
	)
	sprite.scale.y = normal_sprite_scale.y * 0.5
	sprite.position.y = normal_sprite_position.y + normal_collider_height * 0.25
	sprite.play("crouch")
	state = State.CROUCHING
	return


func try_to_jump() -> bool:
	if jump_count >= MAX_JUMPS:
		return false

	velocity.y = JUMP_VELOCITY
	jump_count += 1
	return true


func restore_normal_size() -> void:
	var capsule := collision_shape.shape as CapsuleShape2D
	capsule.height = normal_collider_height
	collision_shape.position = normal_collider_position
	sprite.scale = normal_sprite_scale
	sprite.position = normal_sprite_position


func update_facing_direction(direction: float) -> void:
	if direction > 0:
		sprite.flip_h = false
	elif direction < 0:
		sprite.flip_h = true
