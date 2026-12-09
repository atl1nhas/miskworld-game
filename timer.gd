extends Node2D

@onready var label = $Label
@onready var timer = $Timer

func _ready():
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func time_left_to_live():
	var time_left = timer.time_left
	var minute = floor(time_left / 60)
	var second = int(time_left) % 60
	return [minute, second]

func _process(_delta):
	label.text = "%02d:%02d" % time_left_to_live()

func _on_timer_timeout():
	get_tree().call_group("player", "morrer")
