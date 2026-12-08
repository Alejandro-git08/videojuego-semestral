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
	$Area2D.body_entered.connect(_al_entrar)
	$Area2D.body_exited.connect(_al_salir)


func _al_entrar(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		print("Jugador cerca de la máquina")


func _al_salir(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		print("Jugador lejos de la máquina")


func _unhandled_input(event: InputEvent) -> void:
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

	# Crear la ventana
	var ventana = VENTANA_OPERACION.instantiate()
	capa_ui.add_child(ventana)

	# Buscar el Panel que tiene el script de operaciones
	var panel = ventana.find_child("Panel", true, false)

	if panel == null:
		push_error("No se encontró el nodo Panel.")
		ventana_abierta = false
		capa_ui.queue_free()
		capa_ui = null
		return

	# Configurar la operación
	panel.configurar_operacion(
		texto_operacion,
		respuesta_esperada
	)

	# Conectar la señal de respuesta correcta
	panel.operacion_completada.connect(_al_completar_operacion)

	print("Ventana de operación abierta")


func _al_completar_operacion(valor: int) -> void:
	print("¡Máquina resuelta! Dígito obtenido: ", valor)

	maquina_resuelta = true
	ventana_abierta = false

	# Emitir el dígito obtenido
	operacion_resuelta.emit(valor)

	# Cerrar la interfaz
	if is_instance_valid(capa_ui):
		capa_ui.queue_free()

	capa_ui = null
