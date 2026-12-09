extends CharacterBody2D

@onready var animacao = $AnimatedSprite2D
@onready var area_dano = $AreaDano

@export var velocidade = 100.0
@export var alcance_visao = 300.0
@export var distancia_ataque = 40.0

@export var dano = 10
@export var intervalo_dano = 1.0
@export var vida = 100

var gravidade = 980.0
var jogador = null
var tempo_dano = 0.0


func _ready():
	add_to_group("inimigos")   # a magia da Sky procura por esse grupo
	animacao.play("idle")


func _physics_process(delta):
	# Gravidade
	if not is_on_floor():
		velocity.y += gravidade * delta

	# Procura o Player caso ainda não tenha encontrado
	if jogador == null:
		jogador = get_tree().get_first_node_in_group("player")

	# Sky morta: para de perseguir e de causar dano
	if jogador != null and jogador.esta_morto:
		velocity.x = 0
		tempo_dano = 0.0
		animacao.play("idle")
		move_and_slide()
		return

	# Perseguição do Player
	if jogador == null:
		velocity.x = 0
		animacao.play("idle")
	else:
		var diferenca = jogador.global_position.x - global_position.x
		var distancia = abs(diferenca) # só a distância horizontal, igual ao esqueleto

		if distancia > alcance_visao:
			velocity.x = 0
			animacao.play("idle")

		elif distancia <= distancia_ataque:
			velocity.x = 0
			animacao.flip_h = diferenca < 0
			animacao.play("attack")

		else:
			var direcao = sign(diferenca)
			velocity.x = direcao * velocidade
			animacao.flip_h = direcao < 0
			animacao.play("move")

	move_and_slide()
	verificar_dano(delta)


func verificar_dano(delta):
	for corpo in area_dano.get_overlapping_bodies():
		if corpo.is_in_group("player"):
			tempo_dano -= delta

			if tempo_dano <= 0:
				corpo.receber_dano(dano)
				tempo_dano = intervalo_dano

			return

	# Player fora da hitbox: reinicia o contador
	tempo_dano = 0.0


func receber_dano(quantidade: int):
	vida -= quantidade
	print(name, " recebeu ", quantidade, " de dano. Vida: ", vida)

	if vida <= 0:
		queue_free()
