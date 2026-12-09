
extends Node2D

var jugador_cerca: bool = false
var puerta_abierta: bool = false
var puede_interactuar: bool = false
@export var siguiente_nivel: String = ""

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D
@onready var area: Area2D = $Area2D


func _ready() -> void:
	print("Puerta preparada")

	print("Area2D detecta cuerpos: ", area.monitoring)
	print("CollisionShape habilitado: ", area.get_child(0).disabled)

	animacion.play("default")

	area.body_entered.connect(_al_entrar)
	area.body_exited.connect(_al_salir)


func _process(_delta: float) -> void:
	if not puerta_abierta:
		return

	if puede_interactuar:
		return

	if animacion.animation == "abrir":
		if animacion.frame == animacion.sprite_frames.get_frame_count("abrir") - 1:
			animacion.pause()
			puede_interactuar = true
			print("Puerta abierta. Ya se puede interactuar.")


func _al_entrar(body: Node2D) -> void:
	print("Algo entró en el área: ", body.name)
	print("Pertenece al grupo jugador: ", body.is_in_group("jugador"))

	if body.is_in_group("jugador"):
		jugador_cerca = true
		print("Jugador cerca de la puerta")


func _al_salir(body: Node2D) -> void:
	print("Algo salió del área: ", body.name)

	if body.is_in_group("jugador"):
		jugador_cerca = false
		print("Jugador lejos de la puerta")


func abrir_puerta() -> void:
	if puerta_abierta:
		return

	puerta_abierta = true
	puede_interactuar = false
	animacion.play("abrir")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interactuar"):
		return

	if not jugador_cerca:
		return

	if not puede_interactuar:
		return

	get_viewport().set_input_as_handled()

	# Actualizar el progreso del nivel
	var nivel = get_tree().current_scene

	if nivel.has_method("completar_nivel"):
		nivel.completar_nivel()

	# Cambiar al siguiente nivel
	if siguiente_nivel != "":
		get_tree().change_scene_to_file(siguiente_nivel)
	else:
		push_error("No se configuró la ruta del siguiente nivel.")
