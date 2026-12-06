extends TextureProgressBar

@export var textura_normal: Texture2D   # retrato2 (de óculos)
@export var textura_dano: Texture2D     # retrato1 (olho fechado, fundo vermelho)
@export var duracao_dano: float = 0.4   # quanto tempo fica no retrato de dano

var _vida_atual: float
var _id_dano := 0

func _ready() -> void:
	texture_over = textura_normal
	max_value = 100
	value = max_value
	_vida_atual = max_value
	_aplicar_cor(value)

	await get_tree().process_frame   # espera o Sky terminar de entrar na cena
	var jogador = get_tree().get_first_node_in_group("player")
	if jogador:
		max_value = jogador.vida_maxima
		value = jogador.vida_atual
		_vida_atual = value
		_aplicar_cor(value)
		jogador.vida_mudou.connect(set_vida)

func set_vida(nova_vida: float) -> void:
	var tomou_dano := nova_vida < _vida_atual
	_vida_atual = nova_vida

	var tween := create_tween()
	tween.tween_property(self, "value", nova_vida, 0.25)
	tween.parallel().tween_method(_aplicar_cor, value, nova_vida, 0.25)

	if tomou_dano:
		_mostrar_dano(nova_vida <= 0.0)

func _mostrar_dano(morreu: bool) -> void:
	_id_dano += 1
	var meu_id := _id_dano
	texture_over = textura_dano
	if morreu:
		return  # fica no retrato de dano
	await get_tree().create_timer(duracao_dano).timeout
	if meu_id == _id_dano:   # só volta se não levou outro dano nesse meio tempo
		texture_over = textura_normal

func _aplicar_cor(v: float) -> void:
	var t := clampf(v / max_value, 0.0, 1.0)
	tint_progress = Color.from_hsv(t * 0.33, 0.8, 0.9)
