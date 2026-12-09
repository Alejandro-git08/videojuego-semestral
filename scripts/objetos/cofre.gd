
extends Area2D

@export var numero_cofre: int = 5

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

var jugador_cerca: bool = false
var cofre_abierto: bool = false
var animacion_terminada: bool = false


func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)

	animacion.play("default")


func _process(_delta: float) -> void:
	if not cofre_abierto or animacion_terminada:
		return

	if animacion.animation == "abrir":
		if animacion.frame == animacion.sprite_frames.get_frame_count("abrir") - 1:
			animacion.pause()
			animacion_terminada = true
			print("Cofre detenido en el último fotograma")


func _al_entrar(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = true
		print("Jugador cerca del cofre")


func _al_salir(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false
		print("Jugador lejos del cofre")


func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca or cofre_abierto:
		return

	if event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_abrir_cofre()


func _abrir_cofre() -> void:
	if cofre_abierto:
		return

	# Marcar el cofre como abierto
	cofre_abierto = true

	# Obtener el nivel actual
	var nivel = get_tree().current_scene

	# Guardar el número obtenido
	if nivel.has_method("agregar_numero_cofre"):
		nivel.agregar_numero_cofre(numero_cofre)

	# Mostrar el mensaje en el TextureRect del nivel
	if nivel.has_method("mostrar_numero_cofre"):
		nivel.mostrar_numero_cofre(numero_cofre)

	# Reproducir la animación de apertura
	animacion.play("abrir")

	print("Cofre abierto. Número obtenido: ", numero_cofre)
