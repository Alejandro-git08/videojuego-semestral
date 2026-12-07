extends Control

@onready var boton_jugar: TextureButton = $VBoxContainer/jugar
@onready var boton_opciones: TextureButton = $VBoxContainer/opciones
@onready var boton_salir: TextureButton = $VBoxContainer/salir


func _ready() -> void:
	boton_jugar.pressed.connect(_on_jugar_pressed)
	boton_opciones.pressed.connect(_on_opciones_pressed)
	boton_salir.pressed.connect(_on_salir_pressed)


func _on_jugar_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menus/mundos.tscn")


func _on_opciones_pressed() -> void:
	get_tree().change_scene_to_file("res://escenas/menus/opciones.tscn")


func _on_salir_pressed() -> void:
	get_tree().quit()
