
extends CharacterBody2D

@onready var animacao = $AnimatedSprite2D
@onready var area_dano = $AreaDano

@export var velocidade = 100.0
@export var alcance_visao = 300.0
@export var distancia_ataque = 40.0
@export var dano = 10

var gravidade = 980.0
var jogador = null
var jogador_em_contato = null
var tempo_para_dano = 0.0


func _ready():
	jogador = get_tree().get_first_node_in_group("player")
	animacao.play("idle")

	area_dano.body_entered.connect(_on_area_dano_body_entered)
	area_dano.body_exited.connect(_on_area_dano_body_exited)


func _physics_process(delta):

	if not is_on_floor():
		velocity.y += gravidade * delta

	# Causa dano enquanto o Player estiver encostando
	if jogador_em_contato != null:
		tempo_para_dano -= delta

		if tempo_para_dano <= 0:
			jogador_em_contato.receber_dano(dano)
			tempo_para_dano = 1.0

	if jogador == null:
		velocity.x = 0
		animacao.play("idle")
		move_and_slide()
		return

	var diferenca = jogador.global_position.x - global_position.x
	var distancia = global_position.distance_to(jogador.global_position)

	if distancia > alcance_visao:
		velocity.x = 0
		animacao.play("idle")

	elif distancia <= distancia_ataque:
		velocity.x = 0
		animacao.flip_h = diferenca < 0

		if animacao.animation != "attack":
			animacao.play("attack")

	else:
		var direcao = sign(diferenca)
		velocity.x = direcao * velocidade
		animacao.flip_h = direcao < 0
		animacao.play("move")

	move_and_slide()


func _on_area_dano_body_entered(body):
	print("Colisão detectada com: ", body.name)

	if body.is_in_group("player"):
		print("PLAYER ENCONTRADO!")
		body.receber_dano(10)

func _on_area_dano_body_exited(body):
	if body == jogador_em_contato:
		jogador_em_contato = null
