extends TextureProgressBar

@export var vida_maxima: float = 100.0
@export var textura_normal: Texture2D
@export var textura_dano: Texture2D
@export var duracao_dano: float = 0.4
## Pixel da textura onde a barra começa e termina
@export var barra_inicio_px: float = 148.0
@export var barra_fim_px: float = 628.0

var _vida_atual: float = 100.0
var _vida_exibida: float = 100.0
var _id_dano: int = 0
var _tween: Tween


func _ready() -> void:
	add_to_group("barra_vida")
	_vida_atual = vida_maxima

	# Se "Textura Normal" ficou vazia no Inspetor, usa a textura que já está
	# na barra. Sem isso, depois do primeiro dano a barra trocava de volta
	# para null e SUMIA (parecendo vida zerada).
	if textura_normal == null:
		textura_normal = texture_progress
	else:
		texture_progress = textura_normal

	if texture_progress == null:
		push_error("Barra de vida: nenhuma textura! Preencha 'Textura Normal' (ou 'Texture Progress') no Inspetor.")
		return

	min_value = 0.0
	max_value = texture_progress.get_width()
	step = 0.1

	if barra_fim_px > max_value or barra_inicio_px >= barra_fim_px:
		push_warning("Barra de vida: barra_inicio_px/barra_fim_px (%s/%s) não batem com a largura da textura (%s)." % [barra_inicio_px, barra_fim_px, max_value])

	_definir_exibicao(_vida_atual)
	print("Barra pronta | vida: ", _vida_atual, "/", vida_maxima, " | value: ", value, "/", max_value)


func tomar_dano(quantidade: float) -> void:
	if _vida_atual <= 0:
		return

	_vida_atual = maxf(_vida_atual - quantidade, 0.0)
	print("Vida restante: ", _vida_atual)

	# Cancela a animação anterior pra duas não brigarem se levar dois golpes seguidos
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_definir_exibicao, _vida_exibida, _vida_atual, 0.25)
	_mostrar_dano()

	if _vida_atual <= 0:
		get_tree().call_group("player", "morrer")


func _definir_exibicao(vida: float) -> void:
	_vida_exibida = vida
	var proporcao := clampf(vida / vida_maxima, 0.0, 1.0)
	value = lerpf(barra_inicio_px, barra_fim_px, proporcao)


func _mostrar_dano() -> void:
	if textura_dano == null or textura_normal == null:
		return
	_id_dano += 1
	var meu_id := _id_dano
	texture_progress = textura_dano
	await get_tree().create_timer(duracao_dano).timeout
	if meu_id == _id_dano:
		texture_progress = textura_normal
