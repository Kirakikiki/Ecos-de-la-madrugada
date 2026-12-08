extends Area2D

signal golpeo #avisa al reto que la piedra toco al jugador

@export var velocidad = 90.0 #pixeles por segundo hacia la izquierda
@export var tiempo_vida_max = 10.0

var _tiempo_vida: float = 0.0

func _ready():
	body_entered.connect(_on_body) # al entrar a un cuerpo, llama a _on_body

func _physics_process(delta):
	position.x -= velocidad * delta # mueve la piedra a la izquierda
	_tiempo_vida += delta
	if position.x < -120.0 or _tiempo_vida >= tiempo_vida_max:
		queue_free()

func _on_body(body):
	if body.is_in_group("jugador"):    #solo reacciona al jugador
		golpeo.emit()  # avisa del golpe
		queue_free()   # elimina la piedra
