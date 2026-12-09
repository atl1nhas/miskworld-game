extends Area2D

@export_range(1.0, 100.0, 1.0) var quantidade_cura: float = 30.0
var coletada := false

func _ready() -> void:
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
    if coletada or not body.is_in_group("player"):
        return

    var barra = get_tree().get_first_node_in_group("barra_vida")
    if barra == null:
        push_warning("Poção: não encontrei a barra de vida no grupo 'barra_vida'.")
        return

    # Só consome a poção se realmente recuperar vida.
    if barra.curar(quantidade_cura):
        coletada = true
        queue_free()
