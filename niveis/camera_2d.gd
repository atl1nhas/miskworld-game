extends Camera2D

# Sinal para adicionar trauma (tremor) na câmera
signal camera_add_trauma(amount: float)

@export var target: Node2D = null
@export var speed: float = 5.0
@export var lock_x: bool = false
@export var lock_y: bool = false

## Liga o limite de baixo da câmera
@export var usar_limite_y: bool = true
## Y máximo do centro da câmera (no Godot, Y maior = mais para baixo)
@export var limite_y_max: float = 300.0

## Tremor máximo em pixels com trauma cheio
@export var max_shake: float = 24.0
## Quão rápido o trauma volta a 0
@export var trauma_decay: float = 2.0

## 0 = parado, 1 = tremor máximo. Cada dano soma trauma e ele decai a cada frame.
var _trauma: float = 0.0

func _ready() -> void:
	add_to_group("camera")
	camera_add_trauma.connect(_add_trauma)

func _add_trauma(amount: float) -> void:
	if amount <= 0.0:
		return
	# Hits seguidos tremem mais forte, mas nunca passam do máximo
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

func _process(delta: float) -> void:
	_seguir_alvo(delta)
	_tremer(delta)

func _seguir_alvo(delta: float) -> void:
	if target == null:
		return
	var new_position: Vector2 = target.global_position
	if lock_x:
		new_position.x = global_position.x
	if lock_y:
		new_position.y = global_position.y
	# Impede a câmera de descer além do limite
	if usar_limite_y:
		new_position.y = minf(new_position.y, limite_y_max)
	global_position = lerp(global_position, new_position, speed * delta)

func _tremer(delta: float) -> void:
	# O tremor some aos poucos
	_trauma = maxf(_trauma - trauma_decay * delta, 0.0)
	# Sem trauma, o offset volta a 0
	if _trauma == 0.0:
		offset = Vector2.ZERO
		return
	var random_offset := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	offset = random_offset * _trauma * max_shake
