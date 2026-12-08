extends NinePatchRect

signal operacion_completada(valor: int)

@export var texto_operacion: String = "3 + 2 = ?"
@export var respuesta_esperada: int = 5

@onready var operacion_label: Label = $Margen/Contenido/Operacion

@onready var casillas: Array[TextureRect] = [
	$Margen/Contenido/Respuesta/Casilla1,
	$Margen/Contenido/Respuesta/Casilla2,
	$Margen/Contenido/Respuesta/Casilla3
]

@onready var teclado: GridContainer = $Margen/Contenido/CenterContainer/Teclado

@onready var boton_borrar: Button = $Margen/Contenido/Acciones/Borrar
@onready var boton_aceptar: Button = $Margen/Contenido/Acciones/Aceptar

var respuesta_actual: String = ""

func _ready() -> void:
	operacion_label.text = texto_operacion

	# Conectar los botones numéricos
	for numero in range(10):
		var boton = teclado.get_node_or_null("Numero" + str(numero))

		if boton != null:
			boton.pressed.connect(_agregar_digito.bind(numero))
		else:
			print("No se encontró el botón Numero", numero)

	# Conectar los botones de acción
	boton_borrar.pressed.connect(_borrar_digito)
	boton_aceptar.pressed.connect(_comprobar_respuesta)

	_actualizar_casillas()


func _agregar_digito(numero: int) -> void:
	# Máximo tres dígitos
	if respuesta_actual.length() >= 3:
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


func configurar_operacion(enunciado: String, resultado: int) -> void:
	texto_operacion = enunciado
	respuesta_esperada = resultado
	operacion_label.text = texto_operacion
	respuesta_actual = ""
	_actualizar_casillas()
