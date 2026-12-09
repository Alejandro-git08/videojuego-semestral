extends StaticBody2D

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animacion.play("idle")
