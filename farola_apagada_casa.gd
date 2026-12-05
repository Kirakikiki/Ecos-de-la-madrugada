extends Sprite2D


@onready var luces: Array[PointLight2D] = [$Luz, $Luz2]
@export var energia_max = 1.0
@export var energia_min = 0.0
@export var encendido_rango = Vector2(1.0, 4.0)
@export var apagado_rango = Vector2(0.04, 0.15)
@export var prob_doble_parpadeo = 0.4

func _ready() -> void:
	randomize()
	_parpadear()

func _set_energia(valor: float) ->void:
	for luz in luces:
		luz.energy = valor

func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout

func _parpadear() -> void:
	while is_inside_tree():
		_set_energia(energia_max)
		await _esperar(randf_range(encendido_rango.x, encendido_rango.y))
		if not is_inside_tree(): return
		
		_set_energia(energia_min)
		await _esperar(randf_range(apagado_rango.x, apagado_rango.y))
		if not is_inside_tree(): return
		
		if randf() < prob_doble_parpadeo:
			_set_energia(energia_max)
			await _esperar(randf_range(0.05, 0.12))
			if not is_inside_tree(): return
			
			_set_energia(energia_min)
			await _esperar(randf_range(apagado_rango.x, apagado_rango.y))
