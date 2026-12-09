extends CharacterBody2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $anim

const VELOCIDADE = 200.0
const GRAVIDADE = 980.0
const PROJETIL = preload("res://projetil.tscn")

## Força do pulo (quanto maior, mais alto ela pula)
@export var forca_pulo := 800.0
## Altura em que a magia sai, em pixels a partir do centro da Sky (positivo = mais para baixo).
## 45 é aproximadamente a altura da mão dela.
@export var altura_do_tiro := 45.0

var esta_morto = false
var direcao_olhando = 1


func _enter_tree():
	# _enter_tree roda ANTES de qualquer _ready da cena.
	# Assim o esqueleto (que procura o player no _ready dele)
	# sempre encontra a Sky, não importa a ordem dos nós na árvore.
	add_to_group("player")
	_registrar_teclas()


func _registrar_teclas():
	# Cria as ações de movimento sem precisar mexer no Mapa de Entrada:
	# pular = W / seta cima, mover_esquerda = A / seta esquerda, mover_direita = D / seta direita
	_criar_acao("pular", [KEY_W, KEY_UP])
	_criar_acao("mover_esquerda", [KEY_A, KEY_LEFT])
	_criar_acao("mover_direita", [KEY_D, KEY_RIGHT])


func _criar_acao(nome: String, teclas: Array):
	if InputMap.has_action(nome):
		return
	InputMap.add_action(nome)
	for tecla in teclas:
		var evento := InputEventKey.new()
		evento.physical_keycode = tecla
		InputMap.action_add_event(nome, evento)


func _ready():
	anim.play("idle")


func _physics_process(delta):
	if not is_on_floor():
		velocity.y += GRAVIDADE * delta

	if esta_morto:
		velocity.x = 0
		move_and_slide()
		return # não troca a animação: a "die" continua tocando

	var direcao = Input.get_axis("mover_esquerda", "mover_direita")
	velocity.x = direcao * VELOCIDADE

	if direcao != 0:
		direcao_olhando = sign(direcao)
		sprite.flip_h = direcao < 0

	# Pular com W ou seta para cima (só quando está no chão)
	if Input.is_action_just_pressed("pular") and is_on_floor():
		velocity.y = -forca_pulo

	# Disparar com Espaço
	if Input.is_action_just_pressed("ui_accept"):
		atirar()

	move_and_slide()
	atualizar_animacao()


func atualizar_animacao():
	# Chamado DEPOIS do move_and_slide: se a Sky bater numa parede,
	# velocity.x vira 0 e ela volta pro idle em vez de "andar parada".
	if not is_on_floor():
		anim.play("jump" if velocity.y < 0 else "fall")
	elif abs(velocity.x) > 1.0:
		anim.play("move")
	else:
		anim.play("idle")
	# Obs.: play() com a mesma animação que já está tocando NÃO reinicia ela,
	# então dá pra chamar todo frame sem problema.


func atirar():
	var novo_projetil = PROJETIL.instantiate()
	novo_projetil.direcao = Vector2(direcao_olhando, 0)
	get_tree().current_scene.add_child(novo_projetil)
	novo_projetil.global_position = global_position + Vector2(direcao_olhando * 50, altura_do_tiro)


func receber_dano(quantidade: int):
	if esta_morto:
		return

	# A vida é controlada pela barra
	get_tree().call_group("barra_vida", "tomar_dano", quantidade)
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
	# Espera a animação de morte terminar inteira antes de recarregar
	await anim.animation_finished
	get_tree().reload_current_scene()
