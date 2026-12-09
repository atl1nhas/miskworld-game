extends Node

const SAVE_PATH := "user://configuracoes.cfg"
var volume_musica: float = 0.8
var tremor_ativo: bool = true
var teclas := {
	"mover_esquerda": KEY_A,
	"mover_direita": KEY_D,
	"pular": KEY_W,
	"atirar": KEY_SPACE,
	"usar_pocao": KEY_H
}
func _ready() -> void:
	carregar()
	aplicar_teclas()
	aplicar_volume()

func carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK: return
	volume_musica = float(cfg.get_value("audio", "volume", 0.8))
	tremor_ativo = bool(cfg.get_value("jogo", "tremor", true))
	for acao in teclas:
		teclas[acao] = int(cfg.get_value("teclas", acao, teclas[acao]))

func salvar() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", volume_musica)
	cfg.set_value("jogo", "tremor", tremor_ativo)
	for acao in teclas: cfg.set_value("teclas", acao, teclas[acao])
	cfg.save(SAVE_PATH)

func aplicar_teclas() -> void:
	for acao in teclas:
		if not InputMap.has_action(acao): InputMap.add_action(acao)
		InputMap.action_erase_events(acao)
		var evento := InputEventKey.new()
		evento.physical_keycode = teclas[acao]
		InputMap.action_add_event(acao, evento)

func aplicar_volume() -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_mute(bus, volume_musica <= 0.001)
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume_musica, 0.001)))
