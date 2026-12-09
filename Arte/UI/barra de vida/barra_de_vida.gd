extends TextureProgressBar

# Barra de vida da Sky.
# A Sky chama: get_tree().call_group("barra_vida", "tomar_dano", quantidade)
# Quando a vida chega a 0, esta barra chama morrer() na Sky.

@export var textura_normal: Texture2D   # retrato2 (de óculos)
@export var textura_dano: Texture2D     # retrato1 (olho fechado, fundo vermelho)
@export var duracao_dano: float = 0.4   # quanto tempo fica no retrato de dano
@export var vida_maxima: float = 100.0

# Parte visível da barra dentro do PNG (em pixels). O resto da imagem é transparente.
@export var barra_inicio_px: float = 148.0
@export var barra_fim_px: float = 628.0

var vida_atual: float
var _vida_exibida: float
var _id_dano := 0
var _morreu := false
var _tween: Tween


func _ready() -> void:
	add_to_group("barra_vida")
	max_value = 100
	texture_over = textura_normal

	# Começa SEMPRE cheia
	vida_atual = vida_maxima
	_definir_exibicao(vida_maxima)


func tomar_dano(quantidade: float) -> void:
	if _morreu:
		return

	vida_atual = maxf(vida_atual - quantidade, 0.0)

	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_definir_exibicao, _vida_exibida, vida_atual, 0.25)

	_mostrar_dano(vida_atual <= 0.0)

	if vida_atual <= 0.0:
		_morreu = true
		get_tree().call_group("player", "morrer")


func _mostrar_dano(morreu: bool) -> void:
	_id_dano += 1
	var meu_id := _id_dano
	texture_over = textura_dano
	if morreu:
		return  # fica no retrato de dano
	await get_tree().create_timer(duracao_dano).timeout
	if meu_id == _id_dano:   # só volta se não levou outro dano nesse meio tempo
		texture_over = textura_normal


# Converte a vida (0..vida_maxima) no "value" que preenche só a parte visível da imagem.
func _definir_exibicao(vida: float) -> void:
	_vida_exibida = vida
	var t := clampf(vida / vida_maxima, 0.0, 1.0)
	var largura := float(texture_progress.get_width()) if texture_progress else 640.0
	var px := barra_inicio_px + t * (barra_fim_px - barra_inicio_px)
	value = px / largura * max_value
	tint_progress = Color.from_hsv(t * 0.33, 0.8, 0.9)

func curar(quantidade: float) -> bool:
	if _morreu or quantidade <= 0.0 or vida_atual >= vida_maxima:
		return false

	vida_atual = minf(vida_atual + quantidade, vida_maxima)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_definir_exibicao, _vida_exibida, vida_atual, 0.25)
	# Ao curar, volta ao retrato normal imediatamente.
	_id_dano += 1
	texture_over = textura_normal
	return true
