
extends Node2D

var jugador_muerto: bool = false

@onready var jugador = $Jugador
@onready var mensaje_muerte: Label = $CanvasLayer/Label


func _ready() -> void:
	mensaje_muerte.hide()

	jugador.sin_vidas.connect(_on_jugador_sin_vidas)
	


func _on_jugador_sin_vidas() -> void:
	jugador_muerto = true

	mensaje_muerte.show()

	jugador.set_physics_process(false)


func _input(event: InputEvent) -> void:

	if not jugador_muerto:
		return

	if event is InputEventKey:
		if event.pressed and not event.echo:
			get_tree().change_scene_to_file(
                "res://escenas/menus/mundos.tscn"
			)

	elif event is InputEventJoypadButton:
		if event.pressed:
			get_tree().change_scene_to_file(
                "res://escenas/menus/mundos.tscn"
			)
