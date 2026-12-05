extends CharacterBody2D

@onready var animacao = $AnimatedSprite2D
@onready var area_espada = $AreaEspada
@onready var colisao_espada = $AreaEspada/CollisionShape2D

@export var velocidade = 100.0
@export var alcance_visao = 700.0
@export var distancia_ataque = 120.0
@export var dano = 20

var gravidade = 980.0
var jogador = null
var ja_acertou_neste_ataque = false

func _ready():
	jogador = get_tree().get_first_node_in_group("player")
	animacao.play("idle")
	area_espada.body_entered.connect(_on_area_espada_body_entered)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravidade * delta

	if jogador == null:
		velocity.x = 0
		animacao.play("idle")
		move_and_slide()
		return

	var diferenca = jogador.global_position.x - global_position.x
	var distancia = abs(diferenca)
	var direcao = sign(diferenca)

	# Só permite virar de lado se NÃO estiver no meio de uma espadada
	if direcao != 0 and animacao.animation != "attack":
		animacao.flip_h = direcao < 0
		area_espada.scale.x = direcao

	if distancia > alcance_visao:
		velocity.x = 0
		animacao.play("idle")

	elif distancia <= distancia_ataque:
		velocity.x = 0
		if animacao.animation != "attack" or not animacao.is_playing():
			ja_acertou_neste_ataque = false # Reseta a trava para o novo golpe
			animacao.play("attack")
	else:
		# Só volta a andar se terminou o ataque atual
		if animacao.animation != "attack" or not animacao.is_playing():
			velocity.x = direcao * velocidade
			animacao.play("walk")

	# Liga a hitbox apenas nos frames do golpe e se ainda não acertou
	if animacao.animation == "attack" and (animacao.frame == 3 or animacao.frame == 4) and not ja_acertou_neste_ataque:
		colisao_espada.disabled = false
	else:
		colisao_espada.disabled = true

	move_and_slide()

func _on_area_espada_body_entered(body):
	if body.is_in_group("player") and not ja_acertou_neste_ataque:
		ja_acertou_neste_ataque = true
		if body.has_method("receber_dano"):
			body.receber_dano(dano)
