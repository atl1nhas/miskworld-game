extends CharacterBody2D

@onready var animacao = $AnimatedSprite2D
@onready var area_espada = $AreaEspada
@onready var colisao_espada = $AreaEspada/CollisionShape2D

@export var velocidade = 100.0
@export var alcance_visao = 700.0
@export var distancia_ataque = 120.0
@export var dano = 20
@export var vida = 100

var gravidade = 980.0
var jogador = null
var ja_acertou_neste_ataque = false
var morto = false

func _ready():
	add_to_group("inimigos")   # a magia da Sky procura por esse grupo
	jogador = get_tree().get_first_node_in_group("player")
	animacao.play("idle")
	area_espada.body_entered.connect(_on_area_espada_body_entered)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravidade * delta

	# Esqueleto morto: só cai no chão, sem andar nem atacar
	if morto:
		velocity.x = 0
		move_and_slide()
		return

	# Sky morta (ou inexistente): para tudo e não ataca mais
	if jogador == null or jogador.esta_morto:
		velocity.x = 0
		colisao_espada.set_deferred("disabled", true)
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
		if body.get("esta_morto"):
			return
		ja_acertou_neste_ataque = true
		if body.has_method("receber_dano"):
			body.receber_dano(dano)

# Chamado pela magia da Sky
func receber_dano(quantidade: int):
	if morto:
		return
	vida -= quantidade
	print(name, " recebeu ", quantidade, " de dano. Vida: ", vida)

	if vida <= 0:
		morrer()
		return

	modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1)

func morrer():
	morto = true
	modulate = Color(1, 1, 1)
	colisao_espada.set_deferred("disabled", true)
	set_collision_layer_value(3, false)   # a magia não acerta mais o corpo
	animacao.play("death")
	await animacao.animation_finished
	queue_free()
