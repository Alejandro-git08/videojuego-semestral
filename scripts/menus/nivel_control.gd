
extends Control

var jugador_muerto: bool = false
var numeros_cofres: Array[int] = []
var maquinas_completadas: int = 0
@export var total_maquinas: int = 1
var tween_indicador: Tween

@onready var jugador = $Jugador
@onready var mensaje_muerte: Label = $CanvasLayer/Label
@onready var indicador_maquinas: Label = $CanvasLayer/LabelMaquinas


func _ready() -> void:
	# Permitir que este nodo siga funcionando cuando el juego esté pausado
	process_mode = Node.PROCESS_MODE_ALWAYS

	mensaje_muerte.hide()
	indicador_maquinas.text = "Máquinas completadas: 0"
	indicador_maquinas.visible = false
	indicador_maquinas.modulate.a = 1.0

	# Conectar la señal de muerte del jugador
	jugador.sin_vidas.connect(_on_jugador_sin_vidas)


func _on_jugador_sin_vidas() -> void:
	if jugador_muerto:
		return

	jugador_muerto = true

	# Mostrar mensaje
	mensaje_muerte.text = "¡Has muerto!"
	mensaje_muerte.show()

	# Detener al jugador
	jugador.set_physics_process(false)

	# Pausar todo el juego
	get_tree().paused = true

	print("Jugador muerto. Juego pausado.")


func _input(event: InputEvent) -> void:
	if not jugador_muerto:
		return

	# Cualquier tecla del teclado
	if event is InputEventKey and event.pressed and not event.echo:
		_regresar_menu()

	# Cualquier botón del control
	elif event is InputEventJoypadButton and event.pressed:
		_regresar_menu()


func _regresar_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/menus/mundos.tscn")
	
func agregar_numero_cofre(numero: int) -> void:
	numeros_cofres.append(numero)

	print("Número obtenido: ", numero)
	print("Números guardados: ", numeros_cofres)

func obtener_numeros_cofres() -> Array[int]:
	return numeros_cofres
	
func registrar_maquina_completada() -> void:
	maquinas_completadas += 1

	indicador_maquinas.text = "Máquinas completadas: " + str(maquinas_completadas)
	indicador_maquinas.visible = true
	indicador_maquinas.modulate.a = 1.0

	if tween_indicador != null and tween_indicador.is_running():
		tween_indicador.kill()

	tween_indicador = create_tween()
	tween_indicador.tween_interval(3.0)
	tween_indicador.tween_property(
		indicador_maquinas,
		"modulate:a",
		0.0,
		1.0
	)
	tween_indicador.tween_callback(
		func():
			indicador_maquinas.visible = false
	)

	# Comprobar si todas las máquinas fueron completadas
	if maquinas_completadas >= total_maquinas:
		var puerta = get_tree().current_scene.find_child(
			"puerta_verdadera",
			true,
			false
		)

		if puerta != null:
			puerta.abrir_puerta()
