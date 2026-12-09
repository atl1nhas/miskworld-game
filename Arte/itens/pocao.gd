
extends Area2D

var coletada := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if coletada or not body.is_in_group("player"):
		return

	body.coletar_pocao()

	coletada = true
	queue_free()
