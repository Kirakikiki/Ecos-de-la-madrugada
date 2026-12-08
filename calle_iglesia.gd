extends Node2D

@onready var jugador: CharacterBody2D = $Aurelio
@onready var area_volver: Area2D = $RegresarCalle
@onready var aviso_volver: Label = $RegresarCalle/Aviso
@onready var area_iglesia: Area2D = $PuertaIglesia
@onready var aviso_iglesia: Label = $PuertaIglesia/Aviso
@onready var area_parque: Area2D = $PuertaParque
@onready var aviso_parque: Label = $PuertaParque/Aviso
@onready var area_casa: Area2D = $ZonaCasaAbandonada
@onready var aviso_casa: Label = $ZonaCasaAbandonada/Aviso
@onready var panel_pensamiento: PanelContainer = $Interfaz/Pensamiento
@onready var texto_pensamiento: Label = $Interfaz/Pensamiento/Texto

var _cerca_volver: bool = false
var _cerca_iglesia: bool = false
var _cerca_parque: bool = false
var _cerca_casa: bool = false
var _saliendo: bool = false
var _tiempo_escena: float = 0.0
var _indice_nota_casa: int = 0
var _tween_pensamiento: Tween = null
var _farolas_orden: Array[Dictionary] = []

const NOTAS_CASA_ABANDONADA := [
	"La puerta está entreabierta hacia una oscuridad helada. Huele a madera podrida, humedad vieja y hierro oxidado.",
	"Las ventanas de abajo fueron clavadas con tablones desde afuera... como si quisieran encerrar algo ahí dentro.",
	"En el marco resquebrajado quedan marcas profundas. Mejor no entrar a ciegas sin saber qué me espera abajo.",
]


func _ready() -> void:
	Estado.calle_actual = "iglesia"
	get_tree().paused = false
	if Estado.regresando_de_interior_iglesia:
		Estado.regresando_de_interior_iglesia = false
		jugador.global_position = Vector2(260.0, 162.0)
	elif Estado.regresando_de_parque:
		Estado.regresando_de_parque = false
		jugador.global_position = Vector2(764.0, 162.0)
	elif Estado.posicion_retorno_reto != Vector2.ZERO:
		jugador.global_position = Estado.posicion_retorno_reto
		Estado.posicion_retorno_reto = Vector2.ZERO

	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 1360
		cam.limit_top = -66
		cam.limit_bottom = 394
		cam.offset = Vector2(0.0, -24.0)
		cam.zoom = Vector2(0.8, 0.8)

	var linterna := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna != null:
		linterna.enabled = true
		linterna.energy = 0.68

	call_deferred("_ajustar_colision_pies_jugador")
	_configurar_farolas_iglesia()

	aviso_volver.hide()
	aviso_iglesia.hide()
	aviso_parque.hide()
	aviso_casa.hide()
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

	area_parque.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_parque = true
			aviso_parque.show()
	)
	area_parque.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_parque = false
			aviso_parque.hide()
	)

	area_casa.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_casa = true
			aviso_casa.show()
	)
	area_casa.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_casa = false
			aviso_casa.hide()
	)

	_iniciar_ambiente()
	_mostrar_nota_pista_guardada()


func _process(delta: float) -> void:
	_tiempo_escena += delta
	_actualizar_profundidad_farolas()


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
		elif _cerca_parque:
			get_viewport().set_input_as_handled()
			_entrar_a_parque()
		elif _cerca_casa:
			get_viewport().set_input_as_handled()
			_examinar_casa_abandonada()


func _ajustar_colision_pies_jugador() -> void:
	jugador.z_index = 4
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44.0, 14.0)
	col.shape = rect
	col.scale = Vector2.ONE
	col.position = Vector2(0.0, 62.0)
	_actualizar_profundidad_farolas()


func _configurar_farolas_iglesia() -> void:
	var cont := get_node_or_null("Farolas") as Node2D
	if cont == null:
		return
	cont.z_index = 0
	_farolas_orden.clear()
	for hijo in cont.get_children():
		if hijo is Sprite2D:
			var farola := hijo as Sprite2D
			var y_base: float = farola.global_position.y + 86.5 * farola.scale.y
			farola.z_index = 5
			var cuerpo := StaticBody2D.new()
			cuerpo.position = Vector2(farola.global_position.x, y_base - 4.0)
			var col := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = Vector2(24.0 * farola.scale.x, 6.0)
			col.shape = rect
			cuerpo.add_child(col)
			add_child(cuerpo)
			_farolas_orden.append({"nodo": farola, "y_corte": y_base - 0.5})
	_actualizar_profundidad_farolas()


func _actualizar_profundidad_farolas() -> void:
	if jugador == null:
		return
	var y_pies: float = jugador.global_position.y + 69.0 * jugador.scale.y
	for item in _farolas_orden:
		var farola := item["nodo"] as Sprite2D
		if farola != null and is_instance_valid(farola):
			var y_corte: float = float(item["y_corte"])
			farola.z_index = 5 if y_pies < y_corte else 3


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
	_tween_pensamiento.tween_interval(3.6)
	_tween_pensamiento.tween_property(panel_pensamiento, "modulate:a", 0.0, 0.5)
	_tween_pensamiento.tween_callback(panel_pensamiento.hide)


func _examinar_casa_abandonada() -> void:
	if ResourceLoader.exists("res://audio/efectos_dialogos/tres_golpes.wav") and _indice_nota_casa == 1:
		var sfx := AudioStreamPlayer.new()
		sfx.stream = load("res://audio/efectos_dialogos/tres_golpes.wav")
		sfx.volume_db = -14.0
		sfx.finished.connect(sfx.queue_free)
		add_child(sfx)
		sfx.play()
	else:
		Estado.reproducir_efecto("puerta", -12.0)
	_mostrar_pensamiento(NOTAS_CASA_ABANDONADA[_indice_nota_casa])
	_indice_nota_casa = (_indice_nota_casa + 1) % NOTAS_CASA_ABANDONADA.size()


func _entrar_a_iglesia() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_iglesia.hide()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -6.0)
	Transicion.cambiar_escena("res://iglesia_interior.tscn", "Interior de la iglesia", 0.65)


func _entrar_a_parque() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_parque.hide()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -7.0)
	Transicion.cambiar_escena("res://parque_interior.tscn", "Parque de la iglesia", 0.65)


func _volver_a_calle() -> void:
	if _saliendo:
		return
	_saliendo = true
	Estado.detener_todos_los_efectos()
	Estado.regresando_de_iglesia = true
	Transicion.cambiar_escena("res://calle.tscn", "", 0.6)


func _mostrar_nota_pista_guardada() -> void:
	if Estado.pista_recien_guardada == "":
		return

	var id_pista: String = Estado.pista_recien_guardada
	Estado.pista_recien_guardada = ""
	var titulo: String = Catalogo.PISTAS.get(id_pista, {}).get("titulo", "Nueva Pista")

	var capa := CanvasLayer.new()
	capa.layer = 20
	add_child(capa)

	var margen := MarginContainer.new()
	margen.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margen.add_theme_constant_override("margin_top", 6)
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(margen)

	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_child(centro)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.modulate.a = 0.0

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.11, 0.09, 0.08, 0.94)
	estilo.border_color = Color(0.76, 0.65, 0.44, 0.9)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(3)
	estilo.content_margin_left = 8
	estilo.content_margin_right = 8
	estilo.content_margin_top = 4
	estilo.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel)

	var texto := Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size.x = minf(210.0, get_viewport().get_visible_rect().size.x * 0.75)
	texto.text = "Nota del diario \nLa pista \"%s\" fue guardada en el diario." % titulo
	texto.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	texto.add_theme_font_size_override("font_size", 8)
	texto.add_theme_constant_override("line_spacing", 2)
	panel.add_child(texto)

	var tween := create_tween()
	tween.tween_interval(0.5)
	tween.tween_property(panel, "modulate:a", 1.0, 0.35)
	tween.tween_interval(3.2)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback(capa.queue_free)
