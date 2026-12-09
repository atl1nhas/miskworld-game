
extends Control

var aguardando_tecla := ""
var botoes_teclas := {}
var volume_label: Label
var status_label: Label


func _ready() -> void:
	construir_interface()


func construir_interface() -> void:
	var fundo := TextureRect.new()
	fundo.texture = load("res://Arte/Backgrounds/tela inicial/bg.png")
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(fundo)

	var escurecer := ColorRect.new()
	escurecer.color = Color(0.025, 0.012, 0.025, 0.82)
	escurecer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(escurecer)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var painel := PanelContainer.new()
	painel.custom_minimum_size = Vector2(560, 0)
	centro.add_child(painel)

	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 28)
	margem.add_theme_constant_override("margin_right", 28)
	margem.add_theme_constant_override("margin_top", 22)
	margem.add_theme_constant_override("margin_bottom", 22)
	painel.add_child(margem)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	margem.add_child(coluna)

	var titulo := Label.new()
	titulo.text = "OPÇÕES"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	coluna.add_child(titulo)

	var subtitulo := Label.new()
	subtitulo.text = "CONTROLES"
	subtitulo.add_theme_font_size_override("font_size", 20)
	coluna.add_child(subtitulo)

	_adicionar_tecla(coluna, "Mover para esquerda", "mover_esquerda")
	_adicionar_tecla(coluna, "Mover para direita", "mover_direita")
	_adicionar_tecla(coluna, "Pular", "pular")
	_adicionar_tecla(coluna, "Atirar projétil", "atirar")
	_adicionar_tecla(coluna, "Usar poção de vida", "usar_pocao")

	var audio_titulo := Label.new()
	audio_titulo.text = "ÁUDIO"
	audio_titulo.add_theme_font_size_override("font_size", 20)
	coluna.add_child(audio_titulo)

	volume_label = Label.new()
	coluna.add_child(volume_label)

	var volume := HSlider.new()
	volume.min_value = 0
	volume.max_value = 1
	volume.step = 0.05
	volume.value = Settings.volume_musica
	volume.value_changed.connect(_mudar_volume)
	coluna.add_child(volume)

	var tremor := CheckButton.new()
	tremor.text = "Desativar tremedeira ao tomar dano"
	tremor.button_pressed = not Settings.tremor_ativo
	tremor.toggled.connect(_mudar_tremor)
	coluna.add_child(tremor)

	status_label = Label.new()
	status_label.text = ""
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coluna.add_child(status_label)

	var voltar := Button.new()
	voltar.text = "VOLTAR AO MENU"
	voltar.pressed.connect(func(): get_tree().change_scene_to_file("res://niveis/main_menu.tscn"))
	coluna.add_child(voltar)

	_atualizar_volume(Settings.volume_musica)


func _adicionar_tecla(pai: VBoxContainer, titulo: String, acao: String) -> void:
	var linha := HBoxContainer.new()
	pai.add_child(linha)

	var nome := Label.new()
	nome.text = titulo
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(nome)

	var botao := Button.new()
	botao.custom_minimum_size.x = 130
	botao.text = OS.get_keycode_string(Settings.teclas[acao])
	botao.pressed.connect(func(): _aguardar_tecla(acao))
	linha.add_child(botao)

	botoes_teclas[acao] = botao


func _aguardar_tecla(acao: String) -> void:
	aguardando_tecla = acao
	botoes_teclas[acao].text = "Pressione..."
	status_label.text = "Pressione uma tecla para " + _nome_acao(acao)


func _input(event: InputEvent) -> void:
	if aguardando_tecla == "" or not event is InputEventKey or not event.pressed or event.echo:
		return

	var tecla: int = event.physical_keycode

	if tecla == KEY_ESCAPE:
		aguardando_tecla = ""
		return

	for acao in Settings.teclas:
		if acao != aguardando_tecla and Settings.teclas[acao] == tecla:
			status_label.text = "Essa tecla já está em uso. Escolha outra."
			return

	Settings.teclas[aguardando_tecla] = tecla
	Settings.aplicar_teclas()
	Settings.salvar()

	botoes_teclas[aguardando_tecla].text = OS.get_keycode_string(tecla)
	status_label.text = "Tecla atualizada!"
	aguardando_tecla = ""

	get_viewport().set_input_as_handled()


func _mudar_volume(valor: float) -> void:
	Settings.volume_musica = valor
	Settings.aplicar_volume()
	Settings.salvar()
	_atualizar_volume(valor)


func _atualizar_volume(valor: float) -> void:
	volume_label.text = "Volume da música: %d%%" % roundi(valor * 100)


func _mudar_tremor(desativar: bool) -> void:
	Settings.tremor_ativo = not desativar
	Settings.salvar()


func _nome_acao(acao: String) -> String:
	return {
		"mover_esquerda": "mover para esquerda",
		"mover_direita": "mover para direita",
		"pular": "pular",
		"atirar": "atirar",
		"usar_pocao": "usar poção de vida"
	}.get(acao, acao)
