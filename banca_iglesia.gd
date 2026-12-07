@tool
extends Node2D

@export var offset_camara_sentado: Vector2 = Vector2(0.0, -205.0)
@export var zoom_sentado: float = 1.0

var _jugador: CharacterBody2D = null
var _cerca: bool = false
var _sentado: bool = false
var _pos_antes: Vector2 = Vector2.ZERO
var _cam_offset_antes: Vector2 = Vector2(0.0, -34.0)
var _tween_cam: Tween = null

@onready var area: Area2D = $AreaInteraccion
@onready var aviso: Label = $Aviso
@onready var colision_fisica: CollisionShape2D = $Cuerpo/Colision


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	aviso.hide()
	area.body_entered.connect(_on_entra)
	area.body_exited.connect(_on_sale)


func _draw() -> void:
	# Sombra suave bajo la banca
	draw_rect(Rect2(-19, 4, 38, 6), Color(0, 0, 0, 0.38))
	# Patas y estructura de hierro forjado
	draw_rect(Rect2(-17, -6, 3, 13), Color("161820"))
	draw_rect(Rect2(14, -6, 3, 13), Color("161820"))
	# Tablones del asiento (madera envejecida)
	draw_rect(Rect2(-15, -5, 30, 4), Color("4a3222"))
	draw_rect(Rect2(-15, -1, 30, 4), Color("3c271a"))
	draw_line(Vector2(-15, -1), Vector2(15, -1), Color("24170f"), 1.0)
	# Respaldo en la parte inferior (banca mirando hacia la iglesia)
	draw_rect(Rect2(-16, 3, 32, 3), Color("2e1d13"))
	draw_rect(Rect2(-15, 3, 30, 1.5), Color("593d2b"))
	# Apoyabrazos de hierro
	draw_rect(Rect2(-18, -5, 4, 2), Color("2b2f3d"))
	draw_rect(Rect2(14, -5, 4, 2), Color("2b2f3d"))


func _on_entra(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		_jugador = body as CharacterBody2D
		_cerca = true
		if not _sentado:
			aviso.text = "[E] Sentarse"
			aviso.show()


func _on_sale(body: Node2D) -> void:
	if body.is_in_group("jugador") and not _sentado:
		_cerca = false
		aviso.hide()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if not _cerca and not _sentado:
		return
	if _jugador == null:
		return
	if event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		if _sentado:
			_levantarse()
		else:
			_sentarse()


func _sentarse() -> void:
	_sentado = true
	_pos_antes = _jugador.global_position
	_jugador.velocity = Vector2.ZERO
	_jugador.set_physics_process(false)
	colision_fisica.set_deferred("disabled", true)

	# Coloca a Aurelio sentado en el centro de la banca mirando hacia la iglesia
	var pos_asiento := global_position + Vector2(0.0, -8.0)
	var t := create_tween()
	t.tween_property(_jugador, "global_position", pos_asiento, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var anim := _jugador.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim != null and anim.has_animation("arriba"):
		anim.play("arriba")

	# Eleva suavemente la cámara para contemplar la iglesia y el reloj 3:12 desde la banca
	var cam := _jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		_cam_offset_antes = cam.offset
		if _tween_cam != null and _tween_cam.is_running():
			_tween_cam.kill()
		_tween_cam = create_tween()
		_tween_cam.set_parallel(true)
		_tween_cam.tween_property(cam, "offset", offset_camara_sentado, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween_cam.tween_property(cam, "zoom", Vector2(zoom_sentado, zoom_sentado), 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	aviso.text = "[E] Levantarse"
	aviso.show()


func _levantarse() -> void:
	_sentado = false
	var pos_salida := _pos_antes
	if pos_salida.distance_to(global_position) < 14.0:
		pos_salida = global_position + Vector2(0.0, -18.0)

	var t := create_tween()
	t.tween_property(_jugador, "global_position", pos_salida, 0.15)
	await t.finished

	colision_fisica.set_deferred("disabled", false)
	var col_jug := _jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col_jug != null:
		col_jug.position = Vector2(0.0, 56.0)
	_jugador.set_physics_process(true)

	var cam := _jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		if _tween_cam != null and _tween_cam.is_running():
			_tween_cam.kill()
		_tween_cam = create_tween()
		_tween_cam.tween_property(cam, "offset", _cam_offset_antes, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if _cerca:
		aviso.text = "[E] Sentarse"
		aviso.show()
	else:
		aviso.hide()
