
extends CanvasLayer

@export var icone_pocao: Texture2D

@onready var barra_vida: TextureProgressBar = $BarraDeVida

var jogador: Node = null
var contador: Label
var icone: TextureRect


func _ready() -> void:
	criar_contador()
	call_deferred("conectar_jogador")


func criar_contador() -> void:
	var linha := HBoxContainer.new()
	linha.position = barra_vida.position + Vector2(0, barra_vida.size.y + 8)
	linha.add_theme_constant_override("separation", 8)
	add_child(linha)

	icone = TextureRect.new()
	icone.custom_minimum_size = Vector2(32, 32)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture = icone_pocao
	linha.add_child(icone)

	contador = Label.new()
	contador.text = "x 0"
	contador.add_theme_font_size_override("font_size", 22)
	linha.add_child(contador)


func conectar_jogador() -> void:
	jogador = get_tree().get_first_node_in_group("player")

	if jogador == null:
		push_warning("Jogador não encontrado!")
		return

	jogador.pocoes_alteradas.connect(atualizar_contador)
	atualizar_contador(jogador.pocoes_vida)


func atualizar_contador(quantidade: int) -> void:
	contador.text = "x " + str(quantidade)
