
extends Node

var reproductor: AudioStreamPlayer

func _ready() -> void:
	reproductor = AudioStreamPlayer.new()
	reproductor.name = "ReproductorMusica"
	add_child(reproductor)

	reproductor.stream = preload("res://audio/Background_music.mp3")
	reproductor.volume_db = -10.0
	reproductor.play()
