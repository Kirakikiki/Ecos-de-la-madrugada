extends Area2D

var jugador_cerca: bool = false
var cruzando: bool = false
var _tiempo_escena: float = 0.0

@onready var aviso: Label = $Aviso


func _ready() -> void:
	body_entered.connect(_on_entra)
	body_exited.connect(_on_sale)
	aviso.hide()


func _physics_process(delta: float) -> void:
	_tiempo_escena += delta


func _unhandled_input(event: InputEvent) -> void:
	if cruzando or not jugador_cerca or _tiempo_escena <= 0.35:
		return
	if event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_iniciar_cruce()


func _on_entra(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = true
		aviso.text = "[E] Cruzar la calle"
		aviso.global_position = Vector2(886.0, clampf(body.global_position.y - 26.0, 126.0, 356.0))
		aviso.show()


func _on_sale(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false
		aviso.hide()


func _iniciar_cruce() -> void:
	if cruzando:
		return
	cruzando = true
	aviso.hide()
	Estado.interactuo_en_calle = true
	Estado.detener_todos_los_efectos()
	Transicion.cambiar_escena("res://reto_cruce.tscn", "Cruce peligroso", 0.5)
