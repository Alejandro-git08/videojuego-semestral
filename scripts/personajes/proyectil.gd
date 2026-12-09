extends Area2D

@export var velocidad: float = 100.0

var direccion: Vector2 = Vector2.ZERO


func _ready() -> void:
	body_entered.connect(_al_impactar)


func configurar_direccion(nueva_direccion: Vector2) -> void:
	direccion = nueva_direccion.normalized()


func _physics_process(delta: float) -> void:
	global_position += direccion * velocidad * delta


func _al_impactar(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		print("¡El proyectil impactó al jugador!")

		if body.has_method("recibir_danio"):
			body.recibir_danio()

		queue_free()
	else:
		# Desaparece al impactar con el mapa u otro cuerpo
		print("El proyectil impactó con: ", body.name)
		queue_free()
