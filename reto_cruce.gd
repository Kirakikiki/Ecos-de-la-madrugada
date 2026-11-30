extends Node2D

const ANCHO_PANTALLA := 344.0
const ALTO_PANTALLA := 192.0
const X_META := 284.0

# Misma avenida de 12 tiles (192 px: x=80..272) y 4 carriles que el final de calle.tscn
const CARRILES := [
	{"x": 104.0, "dir": 1.0,  "vel_min": 125.0, "vel_max": 155.0, "intervalo_min": 0.95, "intervalo_max": 1.55},
	{"x": 152.0, "dir": -1.0, "vel_min": 145.0, "vel_max": 175.0, "intervalo_min": 0.85, "intervalo_max": 1.4},
	{"x": 200.0, "dir": 1.0,  "vel_min": 155.0, "vel_max": 185.0, "intervalo_min": 0.85, "intervalo_max": 1.35},
	{"x": 248.0, "dir": -1.0, "vel_min": 130.0, "vel_max": 160.0, "intervalo_min": 0.95, "intervalo_max": 1.5},
]

const COLORES_AUTOS := [
	Color("5d6b4d"),
	Color("3c4f6b"),
	Color("823838"),
	Color("8c6f32"),
	Color("4f4363"),
]

@onready var jugador: CharacterBody2D = $Aurelio
@onready var autos_contenedor: Node2D = $Autos
@onready var aviso_estado: Label = $Interfaz/Banner/TextoEstado
@onready var mensaje_final: Label = $Interfaz/MensajeFinal
@onready var flash_rojo: ColorRect = $Interfaz/FlashRojo
@onready var luz_semaforo_1: PointLight2D = $Escenario/SemaforoIzq/LuzFalla
@onready var luz_semaforo_2: PointLight2D = $Escenario/SemaforoDer/LuzFalla

var _temporizadores: Array[float] = []
var _terminado: bool = false
var _tiempo_semaforo: float = 0.0
var _estado_semaforo: int = 0
var _tex_luz: Texture2D = null


func _ready() -> void:
	get_tree().paused = false
	_tex_luz = _crear_textura_luz()

	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.enabled = false
	var linterna := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna != null:
		linterna.enabled = true
		linterna.energy = 0.75

	call_deferred("_ajustar_hitbox_jugador")

	luz_semaforo_1.texture = _tex_luz
	luz_semaforo_2.texture = _tex_luz
	mensaje_final.hide()
	flash_rojo.modulate.a = 0.0

	for i in CARRILES.size():
		_temporizadores.append(randf_range(0.25, 0.8))
		_spawnear_auto(i, randf_range(28.0, 165.0))

	Estado.reproducir_efecto("viento", -14.0)
	Estado.reproducir_efecto("farola", -14.0)


func _ajustar_hitbox_jugador() -> void:
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120.0, 180.0)
	col.shape = rect
	col.scale = Vector2(0.2, 0.2)
	col.position = Vector2(0.0, 14.0)


func _process(delta: float) -> void:
	_actualizar_semaforo_danado(delta)
	if _terminado:
		return

	for i in CARRILES.size():
		_temporizadores[i] -= delta
		if _temporizadores[i] <= 0.0:
			_spawnear_auto(i)
			var carril: Dictionary = CARRILES[i]
			_temporizadores[i] = randf_range(carril["intervalo_min"], carril["intervalo_max"])

	for auto in autos_contenedor.get_children():
		var vel: float = float(auto.get_meta("velocidad", 140.0))
		auto.position.y += vel * delta
		if auto.position.y < -60.0 or auto.position.y > ALTO_PANTALLA + 60.0:
			auto.queue_free()

	if jugador.global_position.x >= X_META:
		_terminar(true)


func _unhandled_input(event: InputEvent) -> void:
	if _terminado:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_terminado = true
		Estado.detener_todos_los_efectos()
		Estado.regresando_de_iglesia = true
		Transicion.cambiar_escena("res://calle.tscn", "", 0.5)


func _actualizar_semaforo_danado(delta: float) -> void:
	_tiempo_semaforo -= delta
	if _tiempo_semaforo <= 0.0:
		_tiempo_semaforo = randf_range(0.07, 0.25)
		_estado_semaforo = randi() % 4
		var chispa := randf() < 0.35
		var color_luz := Color(1.0, 0.2, 0.15)
		var energia := 0.0
		match _estado_semaforo:
			0:
				color_luz = Color(1.0, 0.18, 0.12)
				energia = randf_range(1.2, 1.9)
			1:
				color_luz = Color(1.0, 0.76, 0.15)
				energia = randf_range(1.0, 1.6)
			2:
				color_luz = Color(1.0, 0.45, 0.12)
				energia = randf_range(1.4, 2.1)
			3:
				energia = 0.0
		luz_semaforo_1.color = color_luz
		luz_semaforo_1.energy = energia
		luz_semaforo_2.color = color_luz
		luz_semaforo_2.energy = energia
		$Escenario.set_meta("semaforo_estado", _estado_semaforo)
		$Escenario.set_meta("semaforo_chispa", chispa)
		$Escenario.queue_redraw()


func _spawnear_auto(indice_carril: int, y_inicial: float = -999.0) -> void:
	var carril: Dictionary = CARRILES[indice_carril]
	var dir: float = carril["dir"]
	var vel: float = randf_range(carril["vel_min"], carril["vel_max"]) * dir
	var spawn_y: float = y_inicial
	if spawn_y < -500.0:
		spawn_y = -38.0 if dir > 0.0 else ALTO_PANTALLA + 38.0

	for otro in autos_contenedor.get_children():
		if absf(otro.position.x - carril["x"]) < 8.0 and absf(otro.position.y - spawn_y) < 60.0:
			return

	var auto := Area2D.new()
	auto.position = Vector2(carril["x"], spawn_y)
	auto.set_meta("velocidad", vel)
	auto.collision_layer = 0
	auto.collision_mask = 1

	var ancho: float = 20.0
	var largo: float = 34.0
	var col := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(ancho - 4.0, largo - 5.0)
	col.shape = rect
	auto.add_child(col)

	var cuerpo := _AutoVerticalVisual.new()
	cuerpo.dir = dir
	cuerpo.color_auto = COLORES_AUTOS.pick_random()
	auto.add_child(cuerpo)

	var faro := PointLight2D.new()
	faro.texture = _tex_luz
	faro.color = Color(1.0, 0.94, 0.72)
	faro.energy = 1.2
	faro.texture_scale = 0.9
	faro.position = Vector2(0.0, dir * (largo * 0.5 + 10.0))
	auto.add_child(faro)

	var freno := PointLight2D.new()
	freno.texture = _tex_luz
	freno.color = Color(1.0, 0.16, 0.16)
	freno.energy = 0.65
	freno.texture_scale = 0.35
	freno.position = Vector2(0.0, -dir * (largo * 0.5 + 2.0))
	auto.add_child(freno)

	auto.body_entered.connect(_on_auto_choca)
	autos_contenedor.add_child(auto)


func _on_auto_choca(body: Node2D) -> void:
	if _terminado:
		return
	if body.is_in_group("jugador"):
		_terminar(false)


func _terminar(superado: bool) -> void:
	if _terminado:
		return
	_terminado = true
	jugador.velocity = Vector2.ZERO
	jugador.set_physics_process(false)
	Estado.detener_todos_los_efectos()

	if superado:
		Estado.cruce_superado = true
		aviso_estado.text = "¡Cruce completado!"
		mensaje_final.text = "¡Cruzaste al otro lado!"
		mensaje_final.add_theme_color_override("font_color", Color("e8d8b0"))
		mensaje_final.show()
		Estado.reproducir_efecto("campanas", -14.0)
		await get_tree().create_timer(0.95).timeout
		Transicion.cambiar_escena("res://calle_iglesia.tscn", "", 0.8)
	else:
		Estado.reproducir_efecto("golpe", -4.0)
		Estado.reproducir_efecto("sirenas", -15.0)
		aviso_estado.text = "¡Atropellado! (0 golpes permitidos)"
		mensaje_final.text = "¡Te atropellaron!\nDebes cruzar sin ser golpeado"
		mensaje_final.add_theme_color_override("font_color", Color("ff8080"))
		mensaje_final.show()
		var t := create_tween()
		t.tween_property(flash_rojo, "modulate:a", 0.55, 0.12)
		t.tween_property(flash_rojo, "modulate:a", 0.0, 0.45)
		await get_tree().create_timer(1.45).timeout
		Estado.regresando_de_iglesia = true
		Transicion.cambiar_escena("res://calle.tscn", "", 0.6)


func _crear_textura_luz() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	return tex


class _AutoVerticalVisual extends Node2D:
	var dir: float = 1.0
	var color_auto: Color = Color("5d6b4d")

	func _draw() -> void:
		var ancho := 20.0
		var largo := 34.0
		var hw := ancho * 0.5
		var hl := largo * 0.5
		draw_rect(Rect2(-hw + 2.0, -hl + 2.0, ancho, largo), Color(0, 0, 0, 0.42))
		draw_rect(Rect2(-hw - 1.5, -hl + 5.0, 2.0, 6.0), Color("0d0f14"))
		draw_rect(Rect2(-hw - 1.5, hl - 11.0, 2.0, 6.0), Color("0d0f14"))
		draw_rect(Rect2(hw - 0.5, -hl + 5.0, 2.0, 6.0), Color("0d0f14"))
		draw_rect(Rect2(hw - 0.5, hl - 11.0, 2.0, 6.0), Color("0d0f14"))
		var esp_y := (hl - 12.0) if dir > 0 else (-hl + 10.0)
		draw_rect(Rect2(-hw - 2.0, esp_y, 2.0, 2.5), Color("161820"))
		draw_rect(Rect2(hw, esp_y, 2.0, 2.5), Color("161820"))
		draw_rect(Rect2(-hw - 1.0, -hl - 1.0, ancho + 2.0, largo + 2.0), Color("111318"))
		draw_rect(Rect2(-hw, -hl, ancho, largo), color_auto)
		draw_rect(Rect2(-hw + 1.0, -hl + 1.0, ancho - 2.0, largo - 2.0), color_auto.darkened(0.08))
		var techo_y := -hl + (6.0 if dir > 0 else 9.0)
		draw_rect(Rect2(-hw + 2.0, techo_y - 1.0, ancho - 4.0, 19.0), Color("14171f"))
		draw_rect(Rect2(-hw + 3.0, techo_y + (0.0 if dir > 0 else 4.0), ancho - 6.0, 13.0), color_auto.lightened(0.18))
		var parabrisas_y := (techo_y + 13.0) if dir > 0 else techo_y
		var medallon_y := techo_y if dir > 0 else (techo_y + 15.0)
		draw_rect(Rect2(-hw + 3.0, parabrisas_y, ancho - 6.0, 4.5), Color("263547"))
		draw_rect(Rect2(-hw + 3.5, medallon_y, ancho - 7.0, 2.5), Color("1e2a38"))
		var frente_y := (hl - 2.5) if dir > 0 else (-hl + 0.5)
		var atras_y := (-hl + 0.5) if dir > 0 else (hl - 2.5)
		draw_rect(Rect2(-hw + 1.5, frente_y, 4.0, 2.0), Color("fff2a6"))
		draw_rect(Rect2(hw - 5.5, frente_y, 4.0, 2.0), Color("fff2a6"))
		draw_rect(Rect2(-hw + 2.0, atras_y, 3.5, 2.0), Color("e03228"))
		draw_rect(Rect2(hw - 5.5, atras_y, 3.5, 2.0), Color("e03228"))
