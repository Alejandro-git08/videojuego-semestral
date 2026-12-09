
extends Control

var jugador_muerto: bool = false
var numeros_cofres: Array[int] = []
var maquinas_completadas: int = 0

@export var total_maquinas: int = 1
@export var numero_nivel: int = 1

var tween_indicador: Tween
var tween_muerte: Tween

@onready var jugador = $Jugador

@onready var contlabel2: TextureRect = $CanvasLayer/contlabel2
@onready var mensaje_muerte: Label = $CanvasLayer/contlabel2/Label

@onready var contlabel: TextureRect = $CanvasLayer/contlabel
@onready var indicador_maquinas: Label = $CanvasLayer/contlabel/LabelMaquinas

@onready var contlabel3: TextureRect = $CanvasLayer/contlabel3
@onready var indicador_numero: Label = $CanvasLayer/contlabel3/LabelNumero

@onready var audio_muerte: AudioStreamPlayer2D = $AudioMuerte
var tween_numero: Tween

func _ready() -> void:
	# Permitir que este nodo siga funcionando cuando el juego esté pausado
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Ocultar mensajes inicialmente
	contlabel.visible = false
	contlabel.modulate.a = 1.0

	contlabel2.visible = false
	contlabel2.modulate.a = 1.0
	
	contlabel3.visible = false
	contlabel3.modulate.a = 1.0

	indicador_maquinas.text = "Máquinas completadas: 0"

	# Conectar la señal de muerte del jugador
	jugador.sin_vidas.connect(_on_jugador_sin_vidas)


func _on_jugador_sin_vidas() -> void:
	if jugador_muerto:
		return

	jugador_muerto = true
	audio_muerte.play()

	# Mostrar mensaje de muerte
	mensaje_muerte.text = "¡Has muerto!"
	contlabel2.visible = true
	contlabel2.modulate.a = 1.0

	# Detener al jugador
	jugador.set_physics_process(false)

	# Pausar todo el juego
	get_tree().paused = true

	print("Jugador muerto. Juego pausado.")

	# Esperar 3 segundos y aplicar Fade Out
	tween_muerte = create_tween()
	tween_muerte.tween_interval(3.0)

	tween_muerte.tween_property(
		contlabel2,
		"modulate:a",
		0.0,
		1.0
	)

	tween_muerte.tween_callback(
		func():
			contlabel2.visible = false
	)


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

	print("--------------------------------")
	print("Máquinas completadas: ", maquinas_completadas)
	print("Total necesario: ", total_maquinas)

	indicador_maquinas.text = "Máquinas completadas: " + str(maquinas_completadas)

	contlabel.visible = true
	contlabel.modulate.a = 1.0

	if tween_indicador != null and tween_indicador.is_running():
		tween_indicador.kill()

	tween_indicador = create_tween()
	tween_indicador.tween_interval(3.0)
	tween_indicador.tween_property(contlabel, "modulate:a", 0.0, 1.0)
	tween_indicador.tween_callback(
		func():
			contlabel.visible = false
	)

	if maquinas_completadas >= total_maquinas:
		print("¡TODAS LAS MÁQUINAS COMPLETADAS!")

		var puerta = get_tree().current_scene.find_child(
			"puerta_verdadera",
			true,
			false
		)

		if puerta != null:
			print("Puerta encontrada. Abriendo...")
			puerta.abrir_puerta()
		else:
			push_error("No se encontró puerta_verdadera.")

	print("--------------------------------")


func completar_nivel() -> void:
	# Solo desbloquear mundos al terminar los niveles 3, 6, 9 y 12
	if numero_nivel not in [3, 6, 9, 12]:
		return

	var mundo_desbloqueado = int(numero_nivel / 3) + 1

	var progreso = {
		"mundo2": false,
		"mundo3": false,
		"mundo4": false,
		"mundo5": false
	}

	# Leer el progreso existente
	if FileAccess.file_exists("user://progreso.txt"):
		var archivo_lectura = FileAccess.open(
			"user://progreso.txt",
			FileAccess.READ
		)

		if archivo_lectura != null:
			while not archivo_lectura.eof_reached():
				var linea = archivo_lectura.get_line()
				var datos = linea.split("=")

				if datos.size() == 2 and progreso.has(datos[0]):
					progreso[datos[0]] = datos[1] == "true"

			archivo_lectura.close()

	# Desbloquear el mundo correspondiente
	var nombre_mundo = "mundo" + str(mundo_desbloqueado)
	progreso[nombre_mundo] = true

	# Guardar el progreso actualizado
	var archivo_escritura = FileAccess.open(
		"user://progreso.txt",
		FileAccess.WRITE
	)

	if archivo_escritura == null:
		push_error("No se pudo guardar el progreso.")
		return

	for mundo in progreso:
		archivo_escritura.store_line(
			mundo + "=" + str(progreso[mundo])
		)

	archivo_escritura.close()

	print("¡Mundo ", mundo_desbloqueado, " desbloqueado!")

func mostrar_numero_cofre(numero: int) -> void:
	indicador_numero.text = "Número obtenido: " + str(numero)

	contlabel3.visible = true
	contlabel3.modulate.a = 1.0

	if tween_numero != null and tween_numero.is_running():
		tween_numero.kill()

	tween_numero = create_tween()
	tween_numero.tween_interval(2.5)
	tween_numero.tween_property(contlabel3, "modulate:a", 0.0, 1.0)

	tween_numero.tween_callback(
		func():
			contlabel3.visible = false
	)
