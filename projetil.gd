extends Area2D

@onready var animacao = $AnimatedSprite2D

@export var velocidade = 500.0
@export var dano = 25

var direcao = Vector2.RIGHT


func _ready():
	# Camadas do jogo: 1 = chão, 2 = Sky, 3 = inimigos.
	# O projétil enxerga o chão e os inimigos, mas nunca a própria Sky.
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(1, true)
	set_collision_mask_value(3, true)

	animacao.play("disparo")

	# Inverte o sprite quando o tiro vai para a esquerda
	animacao.flip_h = direcao.x < 0

	body_entered.connect(_on_body_entered)

	# Destrói o projétil após 3 segundos (se ele já foi destruído antes, o timer é ignorado)
	get_tree().create_timer(3.0).timeout.connect(queue_free)


func _physics_process(delta):
	global_position += direcao * velocidade * delta


func _on_body_entered(body):
	if body.is_in_group("player"):
		return

	# Acertou algo que sabe tomar dano (esqueleto, slime...)
	if body.has_method("receber_dano"):
		body.receber_dano(dano)

	# Some ao bater em inimigo ou no chão/parede
	queue_free()
