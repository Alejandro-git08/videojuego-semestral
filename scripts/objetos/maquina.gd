
extends Node2D

signal operacion_resuelta(valor: int)

const VENTANA_OPERACION = preload("res://escenas/ui/ventana_operacion.tscn")

@export var texto_operacion: String = "3 + 2 = ?"
@export var respuesta_esperada: int = 5

var jugador_cerca: bool = false
var ventana_abierta: bool = false
var maquina_resuelta: bool = false
@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

var capa_ui: CanvasLayer


func _ready() -> void:
	$Area2D.body_entered.connect(_al_entrar)
	$Area2D.body_exited.connect(_al_salir)
	animacion.play("por_resolver")


func _al_entrar(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = true


func _al_salir(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interactuar"):
		return

	if not jugador_cerca:
		return

	if maquina_resuelta or ventana_abierta:
		return

	_abrir_ventana()


func _abrir_ventana() -> void:
	ventana_abierta = true

	# Crear la interfaz antes de pausar el juego
	capa_ui = CanvasLayer.new()
	capa_ui.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	get_tree().current_scene.add_child(capa_ui)

	var ventana: Control = VENTANA_OPERACION.instantiate()
	ventana.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	capa_ui.add_child(ventana)

	# Encontrar el nodo que tiene ventana_operacion.gd
	var panel = buscar_panel(ventana) as NinePatchRect

	if panel == null:
		push_error("No se encontró el panel de operaciones.")
		_cerrar_interfaz()
		return

	var numeros: Array[int] = get_tree().current_scene.obtener_numeros_cofres()

	panel.configurar_operacion(
		texto_operacion,
		respuesta_esperada,
		numeros
	)

	panel.ventana_cerrada.connect(_cerrar_interfaz)
	panel.operacion_completada.connect(_al_completar_operacion)

	# Pausar todo el juego
	get_tree().paused = true

	print("Juego pausado. Ventana de operación abierta.")


func _al_completar_operacion(_valor: int) -> void:
	if maquina_resuelta:
		return

	maquina_resuelta = true

	print("¡Máquina resuelta!: ", name)

	animacion.play("default")

	var nivel = get_tree().current_scene

	if nivel.has_method("registrar_maquina_completada"):
		print("Enviando registro al nivel...")
		nivel.registrar_maquina_completada()
	else:
		push_error("El nivel no tiene registrar_maquina_completada().")

	_cerrar_interfaz()


func _cerrar_interfaz() -> void:
	# Liberar la ventana
	if is_instance_valid(capa_ui):
		capa_ui.queue_free()

	capa_ui = null
	ventana_abierta = false

	# Reanudar el juego
	get_tree().paused = false

	print("Juego reanudado. Interfaz cerrada.")
	
func buscar_panel(nodo: Node) -> Node:
	if nodo.has_method("configurar_operacion"):
		return nodo

	for hijo in nodo.get_children():
		var resultado = buscar_panel(hijo)

		if resultado != null:
			return resultado

	return null
