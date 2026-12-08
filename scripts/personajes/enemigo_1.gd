
extends CharacterBody2D

@export var velocidad: float = 80.0

# Distancias desde la posición inicial
@export var distancia_izquierda: float = 100.0
@export var distancia_derecha: float = 100.0

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

var direccion: int = 1
var posicion_inicial: float

var gravedad: float = ProjectSettings.get_setting(
    "physics/2d/default_gravity"
)


func _ready() -> void:
	posicion_inicial = global_position.x


func _physics_process(delta: float) -> void:

	# Gravedad
	if not is_on_floor():
		velocity.y += gravedad * delta

	# Movimiento
	velocity.x = direccion * velocidad

	# Calcular límites
	var limite_izquierdo = posicion_inicial - distancia_izquierda
	var limite_derecho = posicion_inicial + distancia_derecha

	# Cambiar dirección
	if global_position.x <= limite_izquierdo:
		direccion = 1

	elif global_position.x >= limite_derecho:
		direccion = -1

	# Animación
	animacion.play("caminar")

	# Voltear personaje
	animacion.flip_h = direccion < 0

	move_and_slide()
