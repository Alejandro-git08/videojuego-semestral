
extends CharacterBody2D

@export var intervalo_disparo: float = 2.0
@export var escena_proyectil: PackedScene = preload("res://escenas/personajes/proyectil.tscn")

@onready var deteccion: Area2D = $Deteccion
@onready var timer_disparo: Timer = $TimerDisparo

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

var jugador_objetivo: Node2D = null


func _ready() -> void:
	deteccion.body_entered.connect(_al_detectar_jugador)
	deteccion.body_exited.connect(_al_perder_jugador)
	timer_disparo.timeout.connect(_disparar)
	
	animacion.play("flotar")

	timer_disparo.one_shot = false
	timer_disparo.wait_time = intervalo_disparo

	# El temporizador comienza una sola vez
	timer_disparo.start()


func _al_detectar_jugador(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return

	jugador_objetivo = body

	print("Enemigo volador detectó al jugador")


func _al_perder_jugador(body: Node2D) -> void:
	if body == jugador_objetivo:
		jugador_objetivo = null

		print("Jugador salió del rango")


func _disparar() -> void:
	if not is_instance_valid(jugador_objetivo):
		jugador_objetivo = null
		return

	if escena_proyectil == null:
		push_error("No se asignó la escena del proyectil.")
		return

	var proyectil = escena_proyectil.instantiate()

	# Calcular dirección hacia el jugador
	var direccion = (
		jugador_objetivo.global_position - global_position
	).normalized()

	proyectil.configurar_direccion(direccion)

	# Añadirlo al nivel
	var posicion_disparo = global_position

	get_tree().current_scene.add_child.call_deferred(proyectil)
	proyectil.set_deferred("global_position", posicion_disparo)

	print("Enemigo volador disparó")
