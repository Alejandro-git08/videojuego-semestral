extends CharacterBody2D

signal sin_vidas

@export var velocidad: float = 200.0
@export var fuerza_salto: float = -400.0

@export var vida_maxima: int = 3
@export var tiempo_invulnerable: float = 2.0

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D
@onready var detector_danio: Area2D = $DetectorDanio

@export var limite_caida: float = 800.0

@onready var audio_dano: AudioStreamPlayer2D = $AudioDaño
@onready var audio_salto: AudioStreamPlayer2D = $AudioSalto

var posicion_inicial: Vector2
var cayendo_al_vacio: bool = false

var vida: int = 3
var invulnerable: bool = false

var gravedad: float = ProjectSettings.get_setting(
    "physics/2d/default_gravity"
)


func _ready() -> void:
	vida = vida_maxima
	posicion_inicial = global_position
	detector_danio.body_entered.connect(_on_detector_danio_body_entered)


	print("Jugador preparado")
	print("Detector de daño activo: ", detector_danio.monitoring)

func _physics_process(delta: float) -> void:

	# Gravedad
	if not is_on_floor():
		velocity.y += gravedad * delta

	# Movimiento
	var direccion = Input.get_axis("ui_left", "ui_right")
	velocity.x = direccion * velocidad

	# Salto
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = fuerza_salto
		audio_salto.play()
		animacion.play("saltar")

	# Animaciones
	if not is_on_floor():

		if animacion.animation != "saltar":
			animacion.play("saltar")

		if animacion.frame == animacion.sprite_frames.get_frame_count("saltar") - 1:
			animacion.pause()

	elif direccion != 0:
		animacion.play("caminar")

	else:
		animacion.play("idle")

	# Dirección del personaje
	if direccion != 0:
		animacion.flip_h = direccion < 0

	move_and_slide()
	
	if global_position.y > limite_caida and not cayendo_al_vacio:
		caer_al_vacio()


func recibir_danio() -> void:
	if invulnerable or vida <= 0:
		return

	vida -= 1
	audio_dano.play()

	var interfaz = get_tree().get_first_node_in_group("interfaz")
	if interfaz:
		interfaz.actualizar_vida(vida)

	print("Vida restante: ", vida)

	if vida <= 0:
		sin_vidas.emit()
		return

	invulnerable = true
	await get_tree().create_timer(tiempo_invulnerable).timeout
	invulnerable = false
	
func _on_detector_danio_body_entered(cuerpo: Node2D) -> void:
	print("Algo entró en el detector: ", cuerpo.name)

	if cuerpo.is_in_group("enemigos"):
		print("¡Enemigo detectado!")
		recibir_danio()
	else:
		print("El objeto no pertenece al grupo enemigos")
		

func caer_al_vacio() -> void:
	if cayendo_al_vacio or vida <= 0:
		return

	cayendo_al_vacio = true

	# Pierde una vida y actualiza los corazones
	recibir_danio()

	# Si todavía tiene vidas, regresa al inicio
	if vida > 0:
		global_position = posicion_inicial
		velocity = Vector2.ZERO

	cayendo_al_vacio = false
