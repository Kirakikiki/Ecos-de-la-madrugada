extends Node2D

@onready var jugador: CharacterBody2D = $Aurelio
@onready var area_volver: Area2D = $RegresarCalle
@onready var aviso_volver: Label = $RegresarCalle/Aviso
@onready var area_iglesia: Area2D = $PuertaIglesia
@onready var aviso_iglesia: Label = $PuertaIglesia/Aviso
@onready var panel_pensamiento: PanelContainer = $Interfaz/Pensamiento
@onready var texto_pensamiento: Label = $Interfaz/Pensamiento/Texto

var _cerca_volver: bool = false
var _cerca_iglesia: bool = false
var _saliendo: bool = false
var _tiempo_escena: float = 0.0
var _tween_pensamiento: Tween = null


func _ready() -> void:
	get_tree().paused = false
	if Estado.regresando_de_interior_iglesia:
		Estado.regresando_de_interior_iglesia = false
		jugador.global_position = Vector2(450.0, 158.0)
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 720
		cam.limit_top = -10
		cam.limit_bottom = 358
		cam.offset = Vector2(0.0, -34.0)

	var linterna := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna != null:
		linterna.enabled = true
		linterna.energy = 0.65

	call_deferred("_ajustar_colision_pies_jugador")

	aviso_volver.hide()
	aviso_iglesia.hide()
	panel_pensamiento.hide()

	area_volver.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_volver = true
			aviso_volver.show()
	)
	area_volver.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_volver = false
			aviso_volver.hide()
	)

	area_iglesia.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_iglesia = true
			aviso_iglesia.show()
	)
	area_iglesia.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_iglesia = false
			aviso_iglesia.hide()
	)

	_iniciar_ambiente()


func _process(delta: float) -> void:
	_tiempo_escena += delta


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo or _tiempo_escena <= 0.35:
		return
	if event.is_action_pressed("interactuar"):
		if _cerca_volver:
			get_viewport().set_input_as_handled()
			_volver_a_calle()
		elif _cerca_iglesia:
			get_viewport().set_input_as_handled()
			_entrar_a_iglesia()


func _ajustar_colision_pies_jugador() -> void:
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120.0, 85.0)
	col.shape = rect
	col.scale = Vector2(0.2, 0.2)
	col.position = Vector2(0.0, 36.0)


func _iniciar_ambiente() -> void:
	if ResourceLoader.exists("res://audio/efectos_dialogos/viento.mp3"):
		var viento := AudioStreamPlayer.new()
		viento.name = "VientoIglesia"
		var st = load("res://audio/efectos_dialogos/viento.mp3")
		if st is AudioStreamMP3:
			st.loop = true
		viento.stream = st
		viento.volume_db = -10.0
		viento.finished.connect(viento.play)
		add_child(viento)
		viento.play()

	if ResourceLoader.exists("res://audio/efectos_dialogos/reloj.mp3"):
		var reloj := AudioStreamPlayer.new()
		reloj.name = "TicTacReloj"
		var st_r = load("res://audio/efectos_dialogos/reloj.mp3")
		if st_r is AudioStreamMP3:
			st_r.loop = true
		reloj.stream = st_r
		reloj.volume_db = -16.0
		reloj.finished.connect(reloj.play)
		add_child(reloj)
		reloj.play()

	Estado.reproducir_efecto("campanas", -14.0)


func _mostrar_pensamiento(texto: String) -> void:
	if _tween_pensamiento != null and _tween_pensamiento.is_running():
		_tween_pensamiento.kill()
	texto_pensamiento.text = texto
	panel_pensamiento.modulate.a = 1.0
	panel_pensamiento.show()
	_tween_pensamiento = create_tween()
	_tween_pensamiento.tween_interval(3.2)
	_tween_pensamiento.tween_property(panel_pensamiento, "modulate:a", 0.0, 0.5)
	_tween_pensamiento.tween_callback(panel_pensamiento.hide)


func _entrar_a_iglesia() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_iglesia.hide()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -6.0)
	Transicion.cambiar_escena("res://iglesia_interior.tscn", "Interior de la iglesia", 0.65)


func _volver_a_calle() -> void:
	if _saliendo:
		return
	_saliendo = true
	Estado.detener_todos_los_efectos()
	Estado.regresando_de_iglesia = true
	Transicion.cambiar_escena("res://calle.tscn", "", 0.6)
