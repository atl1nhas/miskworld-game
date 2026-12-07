extends Area2D

@onready var animacao = $AnimatedSprite2D

@export var velocidade = 500.0
@export var dano = 25

var direcao = Vector2.RIGHT


func _ready():
	animacao.play("disparo")

	# Inverte o sprite quando o tiro vai para a esquerda
	if direcao.x < 0:
		animacao.flip_h = true
	else:
		animacao.flip_h = false

	body_entered.connect(_on_body_entered)

	# Destrói o projétil após 3 segundos
	await get_tree().create_timer(3.0).timeout
	queue_free()


func _physics_process(delta):
	global_position += direcao * velocidade * delta


func _on_body_entered(body):
	if body.is_in_group("inimigos"):
		if body.has_method("receber_dano"):
			body.receber_dano(dano)

		queue_free()
