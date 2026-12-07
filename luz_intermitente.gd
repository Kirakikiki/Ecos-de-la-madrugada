extends PointLight2D


@export var energia_max = 1.0
@export var energia_min = 0.0
@export var encendido_rango = Vector2(1.0, 4.0)
@export var apagado_rango = Vector2(0.04, 0.15)
@export var prob_doble_parpadeo = 0.4

func _ready() -> void:
	randomize()
	_parpadear()

func _parpadear() -> void:
	while  is_inside_tree():
		energy = energia_max
		await  get_tree().create_timer(randf_range(encendido_rango.x, encendido_rango.y)).timeout
		if not is_inside_tree(): return
		
		energy = energia_min
		await get_tree().create_timer(randf_range(apagado_rango.x, apagado_rango.y)).timeout
		if not is_inside_tree(): return
		
		if randf() < prob_doble_parpadeo:
			energy = energia_max
			await get_tree().create_timer(randf_range(0.05, 0.12)).timeout
			if not is_inside_tree(): return
			
			energy = energia_min
			await get_tree().create_timer(randf_range(apagado_rango.x, apagado_rango.y)).timeout
