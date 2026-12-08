extends CharacterBody2D

@export var velocidad: float = 220.0
@export var fuerza_salto: float = -450.0

var gravedad: float = ProjectSettings.get_setting(
	"physics/2d/default_gravity"
)


func _physics_process(delta: float) -> void:
	# Aplicar gravedad
	if not is_on_floor():
		velocity.y += gravedad * delta

	# Movimiento horizontal
	var direccion := Input.get_axis("ui_left", "ui_right")
	velocity.x = direccion * velocidad

	# Saltar
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = fuerza_salto

	# Aplicar movimiento
	move_and_slide()
