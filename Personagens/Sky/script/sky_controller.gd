extends CharacterBody2D

signal vida_mudou(nova_vida: float)

@export var move_speed = 200.0
@export var deceleration = 0.1
@export var jump_force = 500.0
@export var vida_maxima = 100

var vida_atual = 0
var esta_morta = false


func _ready() -> void:
	vida_atual = vida_maxima
	add_to_group("player")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("ui_accept") and not esta_morta:
		velocity.y = -jump_force

	horizontal_movement()
	move_and_slide()
	set_animations()

func horizontal_movement():
	var movement = 0.0 if esta_morta else Input.get_axis("ui_left", "ui_right")
	if movement:
		velocity.x = movement * move_speed
		$Sprite2D.flip_h = movement < 0
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * deceleration)

func set_animations():
	if esta_morta:
		if $anim.current_animation != "die":
			$anim.play("die")
		return
	if not is_on_floor():
		$anim.play("jump" if velocity.y < 0 else "fall")
	elif velocity.x != 0:
		$anim.play("move")
	else:
		$anim.play("idle")

func receber_dano(quantidade: int):
	if esta_morta:
		return
	vida_atual = max(vida_atual - quantidade, 0)
	vida_mudou.emit(vida_atual)

	var camera = get_tree().get_first_node_in_group("camera")
	if camera and camera.has_signal("camera_add_trauma"):
		camera.camera_add_trauma.emit(0.5)

	print("Sky tomou ", quantidade, " de dano! Vida: ", vida_atual)

	if vida_atual <= 0:
		esta_morta = true   # marca a morte já, antes de qualquer await
		await get_tree().create_timer(1.5).timeout
		get_tree().reload_current_scene()
		return

	modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.15).timeout
	modulate = Color(1, 1, 1)
