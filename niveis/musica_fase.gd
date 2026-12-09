extends Node2D

func _ready() -> void:
	# O MP3 começa quando a fase abre e reinicia ao chegar ao fim.
	$MusicaFase.stream.loop = true
	$MusicaFase.play()
