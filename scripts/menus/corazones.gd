
extends CanvasLayer

@export var corazon_lleno: Texture2D
@export var corazon_vacio: Texture2D

@onready var corazones: Array[TextureRect] = [
	$Corazones/Corazon1,
	$Corazones/Corazon2,
	$Corazones/Corazon3
]


func _ready() -> void:
	add_to_group("interfaz")
	actualizar_vida(3)


func actualizar_vida(vida: int) -> void:
	for i in range(corazones.size()):
		if i < vida:
			corazones[i].texture = corazon_lleno
		else:
			corazones[i].texture = corazon_vacio
