extends Control

@export var tween_intensity: float = 1.1
@export var tween_duration: float = 0.1

@onready var iniciar: TextureButton = $Iniciar
@onready var opcoes: TextureButton = $Opções
@onready var sair: TextureButton = $Sair

func _process(delta: float) -> void:
	btn_hovered(iniciar)
	btn_hovered(opcoes)
	btn_hovered(sair)

func start_tween(object: Object, property: String, final_val: Variant, duration: float):
	var tween = create_tween()
	tween.tween_property(object, property, final_val, duration)

func btn_hovered(button: TextureButton):
	button.pivot_offset = button.size / 2
	if button.is_hovered():
		start_tween(button, "scale", Vector2.ONE * tween_intensity, tween_duration)
	else:
		start_tween(button, "scale", Vector2.ONE, tween_duration)

func _on_iniciar_pressed() -> void:
	get_tree().change_scene_to_file("res://niveis/nivel_1.tscn")

func _on_opções_pressed() -> void:
	get_tree().change_scene_to_file("res://niveis/opções.tscn")

func _on_sair_pressed() -> void:
	get_tree().quit()
