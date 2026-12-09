
extends Area2D

@export var numero_cofre: int = 5
@export var tiempo_mensaje: float = 2.5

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
	if not jugador_cerca:
		return

	if cofre_abierto:
		return

	if event.is_action_pressed("interactuar"):
		cofre_abierto = true
		get_viewport().set_input_as_handled()
		_abrir_cofre()


func _abrir_cofre() -> void:
	print("Abriendo cofre. Número: ", numero_cofre)

	# Guardar el número
	get_tree().current_scene.agregar_numero_cofre(numero_cofre)

	# Mostrar el número en pantalla
	_mostrar_numero()

	# Reproducir animación de apertura
	animacion.play("abrir")

	print("Cofre abierto")


func _mostrar_numero() -> void:
	var capa = CanvasLayer.new()
	get_tree().current_scene.add_child(capa)

	var etiqueta = Label.new()
	capa.add_child(etiqueta)

	etiqueta.text = "¡Número obtenido: " + str(numero_cofre) + "!"
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

	etiqueta.offset_left = -180
	etiqueta.offset_top = -35
	etiqueta.offset_right = 180
	etiqueta.offset_bottom = 35
	etiqueta.add_theme_font_size_override("font_size", 28)

	etiqueta.modulate.a = 1.0

	await get_tree().create_timer(tiempo_mensaje).timeout

	if not is_instance_valid(etiqueta):
		return

	var tween = create_tween()
	tween.tween_property(etiqueta, "modulate:a", 0.0, 1.0)

	await tween.finished

	if is_instance_valid(capa):
		capa.queue_free()
