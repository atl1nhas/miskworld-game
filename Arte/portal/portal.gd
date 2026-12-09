extends Area2D

## Cena para onde o portal leva (escolha no Inspector)
@export_file("*.tscn") var proxima_cena: String

@onready var animacao: AnimatedSprite2D = $AnimatedSprite2D

var _usado := false


func _ready() -> void:
	# Camadas: 2 = Sky. O portal só enxerga a Sky.
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(2, true)

	animacao.play("default")   # troque pelo nome da sua animação, se for outro
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if _usado or not body.is_in_group("player"):
		return
	if body.get("esta_morto"):
		return
	if proxima_cena == "":
		push_warning("Portal sem cena definida: preencha 'Proxima Cena' no Inspector.")
		return

	_usado = true
	# Troca de cena fora do callback de física, para não dar erro
	get_tree().change_scene_to_file.call_deferred(proxima_cena)
