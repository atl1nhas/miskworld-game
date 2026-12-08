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

	if direcao != 0 and animacao.animation != "attack":
		animacao.flip_h = direcao < 0
		area_espada.scale.x = direcao

	if distancia > alcance_visao:
		velocity.x = 0
		animacao.play("idle")
	elif distancia <= distancia_ataque:
		velocity.x = 0
		if animacao.animation != "attack" or not animacao.is_playing():
			ja_acertou_neste_ataque = false
			animacao.play("attack")
	else:
		if animacao.animation != "attack" or not animacao.is_playing():
			velocity.x = direcao * velocidade
			animacao.play("walk")

	if animacao.animation == "attack" and (animacao.frame == 3 or animacao.frame == 4) and not ja_acertou_neste_ataque:
		colisao_espada.disabled = false
	else:
		colisao_espada.disabled = true

	move_and_slide()

func _on_area_espada_body_entered(body):
	if body.is_in_group("player") and not ja_acertou_neste_ataque:
		if body.get("esta_morta"):
			return
		ja_acertou_neste_ataque = true
		if body.has_method("receber_dano"):
			body.receber_dano(dano)
