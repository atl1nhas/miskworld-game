
extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $anim
@onready var som_dano: AudioStreamPlayer = $SomDano

const VELOCIDADE = 200.0
const GRAVIDADE = 980.0
const PROJETIL = preload("res://projetil.tscn")

## Força do pulo (quanto maior, mais alto ela pula)
@export var forca_pulo := 800.0

## Altura em que a magia sai
@export var altura_do_tiro := 45.0

var esta_morto = false
var direcao_olhando = 1

# SISTEMA DE POÇÕES
signal pocoes_alteradas(quantidade)

var pocoes_vida = 0


func _enter_tree():
	# Adiciona a Sky ao grupo player
	add_to_group("player")
	_registrar_teclas()


func _registrar_teclas():
	# As teclas são carregadas pelo singleton Settings
	Settings.aplicar_teclas()


func _ready():
	anim.play("idle")


func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVIDADE * delta

	if esta_morto:
		velocity.x = 0
		move_and_slide()
		return

	var direcao = Input.get_axis("mover_esquerda", "mover_direita")
	velocity.x = direcao * VELOCIDADE

	if direcao != 0:
		direcao_olhando = sign(direcao)
		sprite.flip_h = direcao < 0

	# Pular com W ou seta para cima
	if Input.is_action_just_pressed("pular") and is_on_floor():
		velocity.y = -forca_pulo

	# Disparar com Espaço
	if Input.is_action_just_pressed("atirar"):
		atirar()

	# Usar poção com H
	if Input.is_action_just_pressed("usar_pocao"):
		usar_pocao()

	move_and_slide()
	atualizar_animacao()


func atualizar_animacao():
	if not is_on_floor():
		anim.play("jump" if velocity.y < 0 else "fall")
	elif abs(velocity.x) > 1.0:
		anim.play("move")
	else:
		anim.play("idle")


func atirar():
	var novo_projetil = PROJETIL.instantiate()
	novo_projetil.direcao = Vector2(direcao_olhando, 0)
	get_tree().current_scene.add_child(novo_projetil)
	novo_projetil.global_position = global_position + Vector2(direcao_olhando * 50, altura_do_tiro)


func receber_dano(quantidade: int):
	if esta_morto:
		return

	# Som de dano da Sky
	som_dano.stop()
	som_dano.play()

	# A vida é controlada pela barra
	get_tree().call_group("barra_vida", "tomar_dano", quantidade)

	if Settings.tremor_ativo:
		get_tree().call_group("camera", "_add_trauma", 0.5)

	modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.15).timeout
	modulate = Color(1, 1, 1)


func morrer():
	if esta_morto:
		return

	esta_morto = true
	print("Player morreu!")

	anim.play("die")

	# Espera a animação de morte terminar
	await anim.animation_finished
	get_tree().reload_current_scene()


# ==================================
# SISTEMA DE POÇÕES DE VIDA
# ==================================

func coletar_pocao():
	pocoes_vida += 1
	pocoes_alteradas.emit(pocoes_vida)

	print("Poções coletadas: ", pocoes_vida)


func usar_pocao():
	if pocoes_vida <= 0:
		return

	var barra = get_tree().get_first_node_in_group("barra_vida")

	if barra == null:
		push_warning("Barra de vida não encontrada!")
		return

	# Recupera 30 pontos de vida
	if barra.curar(30.0):
		pocoes_vida -= 1
		pocoes_alteradas.emit(pocoes_vida)

		print("Poções restantes: ", pocoes_vida)
	else:
		print("Não foi possível usar a poção!")
