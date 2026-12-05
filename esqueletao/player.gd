extends CharacterBody2D

@onready var animacao = $Sprite2D

const VELOCIDADE = 200.0
const GRAVIDADE = 980.0

@export var vida_maxima = 100
var vida_atual = 100
var esta_morto = false

func _ready():
	vida_atual = vida_maxima
	add_to_group("player")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVIDADE * delta

	# Se o player morreu, ele para de se mover
	if esta_morto:
		velocity.x = 0
		move_and_slide()
		return

	var direcao = Input.get_axis("ui_left", "ui_right")
	velocity.x = direcao * VELOCIDADE

	# Vira o sprite do player para a esquerda ou direita quando anda
	if direcao != 0:
		animacao.flip_h = direcao < 0

	move_and_slide()

func receber_dano(quantidade: int):
	if esta_morto:
		return

	vida_atual -= quantidade
	print("Player tomou ", quantidade, " de dano! Vida restante: ", vida_atual)

	# Efeito visual rápido: pisca o player em vermelho ao tomar dano
	modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.15).timeout
	modulate = Color(1, 1, 1)

	if vida_atual <= 0:
		morrer()

func morrer():
	esta_morto = true
	print("Player morreu!")
	# Reinicia a fase após 1 segundo
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
