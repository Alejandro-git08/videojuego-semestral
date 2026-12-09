
extends NinePatchRect

signal operacion_completada(valor: int)
signal ventana_cerrada

@export var texto_operacion: String = "3 + 2 = ?"
@export var respuesta_esperada: int = 5

@onready var operacion_label: Label = $Margen/Contenido/Operacion

@onready var casillas: Array[TextureRect] = [
	$Margen/Contenido/Respuesta/Casilla1,
	$Margen/Contenido/Respuesta/Casilla2,
	$Margen/Contenido/Respuesta/Casilla3
]

@onready var teclado: GridContainer = $Margen/Contenido/CenterContainer/Teclado

@onready var boton_borrar: TextureButton = $Margen/Contenido/Acciones/Borrar
@onready var boton_aceptar: TextureButton = $Margen/Contenido/Acciones/Aceptar
@onready var boton_cerrar: TextureButton = $Margen/Contenido/Acciones/BotonCerrar

var respuesta_actual: String = ""
var numeros_disponibles: Array[int] = []


func _ready() -> void:
	operacion_label.text = texto_operacion

	for numero in range(10):
		var boton = teclado.get_node_or_null("Numero" + str(numero))

		if boton != null:
			boton.pressed.connect(_agregar_digito.bind(numero))

	boton_borrar.pressed.connect(_borrar_digito)
	boton_aceptar.pressed.connect(_comprobar_respuesta)
	boton_cerrar.pressed.connect(_cerrar_ventana)

	_actualizar_teclado()
	_actualizar_casillas()


func _actualizar_teclado() -> void:
	for numero in range(10):
		var boton = teclado.get_node_or_null("Numero" + str(numero))

		if boton != null:
			boton.visible = numeros_disponibles.has(numero)


func _agregar_digito(numero: int) -> void:
	if respuesta_actual.length() >= 3:
		return

	if not numeros_disponibles.has(numero):
		return

	respuesta_actual += str(numero)
	_actualizar_casillas()


func _borrar_digito() -> void:
	if respuesta_actual.length() > 0:
		respuesta_actual = respuesta_actual.substr(
			0, respuesta_actual.length() - 1
		)

	_actualizar_casillas()


func _actualizar_casillas() -> void:
	for i in range(casillas.size()):
		if i < respuesta_actual.length():
			var digito = respuesta_actual.substr(i, 1)
			casillas[i].texture = load(
				"res://assets/ui/slot_" + digito + ".png"
			)
		else:
			casillas[i].texture = load(
				"res://assets/ui/slot_empty.png"
			)


func _comprobar_respuesta() -> void:
	if respuesta_actual.is_empty():
		return

	if int(respuesta_actual) == respuesta_esperada:
		print("¡Respuesta correcta!")
		operacion_completada.emit(int(respuesta_actual))
	else:
		print("Respuesta incorrecta")
		respuesta_actual = ""
		_actualizar_casillas()


func _cerrar_ventana() -> void:
	ventana_cerrada.emit()


func configurar_operacion(
	enunciado: String,
	resultado: int,
	numeros: Array[int]
) -> void:
	texto_operacion = enunciado
	respuesta_esperada = resultado
	numeros_disponibles = numeros.duplicate()

	operacion_label.text = texto_operacion
	respuesta_actual = ""

	_actualizar_teclado()
	_actualizar_casillas()
