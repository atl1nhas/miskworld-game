extends TextureProgressBar

@export var textura_normal: Texture2D   # retrato2 (de óculos)
@export var textura_dano: Texture2D     # retrato1 (olho fechado, fundo vermelho)
@export var duracao_dano: float = 0.4

# Parte visível da barra dentro do PNG (em pixels). Ajuste se precisar.
@export var barra_inicio_px: float = 148.0
@export var barra_fim_px: float = 628.0

var _vida_maxima: float = 100.0
var _vida_atual: float = 100.0
var _vida_exibida: float = 100.0
var _id_dano := 0

func _ready() -> void:
	texture_over = textura_normal
	max_value = 100
	_definir_exibicao(_vida_maxima)

	await get_tree().process_frame
	var jogador = get_tree().get_first_node_in_group("player")
	if jogador:
		_vida_maxima = jogador.vida_maxima
		_vida_atual = jogador.vida_atual
		_definir_exibicao(_vida_atual)
		jogador.vida_mudou.connect(set_vida)

func set_vida(nova_vida: float) -> void:
	var tomou_dano := nova_vida < _vida_atual
	_vida_atual = nova_vida

	var tween := create_tween()
	tween.tween_method(_definir_exibicao, _vida_exibida, nova_vida, 0.25)

	if tomou_dano:
		_mostrar_dano(nova_vida <= 0.0)

# Converte vida real (0..vida_maxima) para o value que preenche só a área visível.
func _definir_exibicao(vida: float) -> void:
	_vida_exibida = vida
	var t := clampf(vida / _vida_maxima, 0.0, 1.0)
	var largura := float(texture_progress.get_width())
	var px := barra_inicio_px + t * (barra_fim_px - barra_inicio_px)
	value = px / largura * max_value
	tint_progress = Color.from_hsv(t * 0.33, 0.8, 0.9)

func _mostrar_dano(morreu: bool) -> void:
	_id_dano += 1
	var meu_id := _id_dano
	texture_over = textura_dano
	if morreu:
		return
	await get_tree().create_timer(duracao_dano).timeout
	if meu_id == _id_dano:
		texture_over = textura_normal
