
extends Control

var progreso = {
	"mundo2": false,
	"mundo3": false,
	"mundo4": false,
	"mundo5": false
}

func _ready():
	cargar_progreso()
	actualizar_botones()
	conectar_botones_niveles()

	# Conectar los botones
	$atras.pressed.connect(_volver_inicio)
	
	$mundo1.pressed.connect(func(): alternar_mundo(1))
	$mundo2.pressed.connect(func(): alternar_mundo(2))
	$mundo3.pressed.connect(func(): alternar_mundo(3))
	$mundo4.pressed.connect(func(): alternar_mundo(4))
	$mundo5.pressed.connect(func(): alternar_mundo(5))

func cargar_progreso():
	if not FileAccess.file_exists("user://progreso.txt"):
		guardar_progreso()

	var archivo = FileAccess.open("user://progreso.txt", FileAccess.READ)

	if archivo == null:
		return

	while not archivo.eof_reached():
		var linea = archivo.get_line()
		var datos = linea.split("=")

		if datos.size() == 2 and progreso.has(datos[0]):
			progreso[datos[0]] = datos[1] == "true"

	archivo.close()

func guardar_progreso():
	var archivo = FileAccess.open("user://progreso.txt", FileAccess.WRITE)

	if archivo == null:
		return

	for mundo in progreso:
		archivo.store_line(mundo + "=" + str(progreso[mundo]))

	archivo.close()

func actualizar_botones():
	# Mundo 1 siempre desbloqueado
	$nivelesmundo1.visible = false

	for i in range(2, 6):
		var nombre = "mundo" + str(i)
		var boton = get_node(nombre)
		var niveles = get_node("niveles" + nombre)

		boton.disabled = not progreso[nombre]
		niveles.visible = false

		if progreso[nombre]:
			boton.texture_normal = load("res://assets/ui/icono_mundo" + str(i) + ".png")
		else:
			boton.texture_normal = load("res://assets/ui/icono_mundo" + str(i) + "_bloqueado.png")
	
func alternar_mundo(numero):
	var nombre = "mundo" + str(numero)
	var niveles = get_node("niveles" + nombre)

	niveles.visible = not niveles.visible

func conectar_botones_niveles():
	for mundo in range(1, 6):
		for nivel in range(1, 4):
			var numero = (mundo - 1) * 3 + nivel
			var boton = get_node_or_null(
				"nivelesmundo" + str(mundo) + "/nivel" + str(numero)
			)
			if boton != null:
				boton.pressed.connect(func(): abrir_nivel(numero))

func abrir_nivel(numero):
	var ruta = "res://escenas/niveles/nivel" + str(numero) + ".tscn"

	if ResourceLoader.exists(ruta):
		get_tree().change_scene_to_file(ruta)
	else:
		print("No existe la escena: ", ruta)
		
func _volver_inicio() -> void:
	get_tree().change_scene_to_file("res://escenas/menus/inicio.tscn")
