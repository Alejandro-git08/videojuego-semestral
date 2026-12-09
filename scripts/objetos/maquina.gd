
extends Node2D

signal operacion_resuelta(valor: int)

const VENTANA_OPERACION = preload("res://escenas/ui/ventana_operacion.tscn")

@export var texto_operacion: String = "3 + 2 = ?"
@export var respuesta_esperada: int = 5

var jugador_cerca: bool = false
var ventana_abierta: bool = false
var maquina_resuelta: bool = false

var capa_ui: CanvasLayer



func _ready() -> void:
	print("Máquina preparada: ", name)

	print("Area2D encontrado: ", $Area2D != null)
	print("Monitoring: ", $Area2D.monitoring)
	print("Collision Layer: ", $Area2D.collision_layer)
	print("Collision Mask: ", $Area2D.collision_mask)

	$Area2D.body_entered.connect(_al_entrar)
	$Area2D.body_exited.connect(_al_salir)


func _al_entrar(body: Node2D) -> void:
	print("ALGO ENTRÓ EN LA MÁQUINA: ", body.name)
	print("¿Es CharacterBody2D?: ", body is CharacterBody2D)
	print("¿Pertenece al grupo jugador?: ", body.is_in_group("jugador"))

	if body.is_in_group("jugador"):
		jugador_cerca = true
		print("¡JUGADOR DETECTADO! Puedes interactuar.")


func _al_salir(body: Node2D) -> void:
	print("ALGO SALIÓ DE LA MÁQUINA: ", body.name)

	if body.is_in_group("jugador"):
		jugador_cerca = false
		print("Jugador lejos de la máquina")



func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar"):
		print("Se presionó la tecla de interactuar")

	if not jugador_cerca:
		return

	if maquina_resuelta or ventana_abierta:
		return

	if event.is_action_pressed("interactuar"):
		_abrir_ventana()
	
	
	if not jugador_cerca:
		return

	if maquina_resuelta or ventana_abierta:
		return

	if event.is_action_pressed("interactuar"):
		_abrir_ventana()



func _abrir_ventana() -> void:
	ventana_abierta = true

	# Crear la capa de interfaz
	capa_ui = CanvasLayer.new()
	get_tree().current_scene.add_child(capa_ui)

	# Instanciar la ventana
	var ventana: Control = VENTANA_OPERACION.instantiate()
	capa_ui.add_child(ventana)

	# Buscar el NinePatchRect que contiene el script
	var panel = ventana.find_child("Panel", true, false)

	if panel == null:
		push_error("No se encontró el nodo NinePatchRect.")
		ventana_abierta = false
		capa_ui.queue_free()
		capa_ui = null
		return

	# Configurar la operación
	panel.configurar_operacion(
		texto_operacion,
		respuesta_esperada
	)

	# Conectar la señal
	panel.operacion_completada.connect(_al_completar_operacion)

	print("Ventana de operación abierta")



func _al_completar_operacion(valor: int) -> void:
	print("¡Máquina resuelta! Dígito obtenido: ", valor)

	maquina_resuelta = true
	ventana_abierta = false

	operacion_resuelta.emit(valor)

	if is_instance_valid(capa_ui):
		capa_ui.queue_free()

	capa_ui = null
