extends Node2D

const ESCENA_ENCAPUCHADO: PackedScene = preload("res://Personajes/Villano1.tscn")
const DIALOGO_NOCHE_2_RUTA: String = "res://dialogos/noche_2.dialogue"
const TITULO_AVISO_ENCAPUCHADO: String = "encapuchado_aviso"
const ESCALA_ENCAPUCHADO: float = 0.10
const OFFSET_PIES_ENCAPUCHADO: float = 22.8

@export_group("Encapuchado Noche 2")
@export var encapuchado_posicion: Vector2 = Vector2(1172.0, 284.0)
@export var encapuchado_colision_pies: Vector2 = Vector2(18.0, 6.0)
@export var encapuchado_offset_pies: Vector2 = Vector2(0.0, 22.0)
@export var encapuchado_radio_aviso: float = 24.0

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
var _encapuchado: CharacterBody2D = null
var _en_zona_encapuchado: bool = false
var _aviso_encapuchado_abierto: bool = false

const NOTAS_CASA_ABANDONADA := [
	"La puerta está entreabierta hacia una oscuridad helada. Huele a madera podrida, humedad vieja y hierro oxidado.",
	"Las ventanas de abajo fueron clavadas con tablones desde afuera... como si quisieran encerrar algo ahí dentro.",
	"En el marco resquebrajado quedan marcas profundas. Mejor no entrar a ciegas sin saber qué me espera abajo.",
]


func _ready() -> void:
	Estado.calle_actual = "iglesia"
	get_tree().paused = false
	texto_pensamiento.add_theme_font_override("font", preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf"))
	if Estado.regresando_de_interior_iglesia:
		Estado.regresando_de_interior_iglesia = false
		jugador.global_position = Vector2(260.0, 162.0)
	elif Estado.regresando_de_parque:
		Estado.regresando_de_parque = false
		jugador.global_position = Vector2(764.0, 162.0)
	elif Estado.regresando_de_casa_abandonada:
		Estado.regresando_de_casa_abandonada = false
		jugador.global_position = Vector2(1271.0, 168.0)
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
	if Estado.noche == 2:
		_colocar_encapuchado()

	aviso_volver.hide()
	aviso_iglesia.hide()
	aviso_parque.hide()
	aviso_casa.hide()
	aviso_casa.text = "[E] Entrar a la casa abandonada" if Estado.noche == 5 else "[E] Examinar casa abandonada"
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
	if is_instance_valid(HudPa) and HudPa.has_method("refrescar"):
		HudPa.refrescar(false)


func _process(delta: float) -> void:
	_tiempo_escena += delta
	_actualizar_profundidad_farolas()
	_actualizar_profundidad_encapuchado()


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo or _tiempo_escena <= 0.35 or _aviso_encapuchado_abierto:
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


func _colocar_encapuchado() -> void:
	if Estado.noche != 2 or ESCENA_ENCAPUCHADO == null:
		return
	var instancia: Node = ESCENA_ENCAPUCHADO.instantiate()
	var encapuchado: CharacterBody2D = instancia as CharacterBody2D
	if encapuchado == null:
		return

	# Desactiva la lógica de combate/ataque de Villano1 para dejarlo estático junto a la farola 7.
	encapuchado.name = "EncapuchadoFarola7"
	encapuchado.set_script(null)
	encapuchado.set_process(false)
	encapuchado.set_physics_process(false)
	encapuchado.set_process_input(false)
	encapuchado.set_process_unhandled_input(false)
	encapuchado.position = encapuchado_posicion.round()
	encapuchado.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	encapuchado.z_index = 3
	add_child(encapuchado)
	_encapuchado = encapuchado

	var sprite_encapuchado: Sprite2D = encapuchado.get_node_or_null("Sprite2D") as Sprite2D
	if sprite_encapuchado != null:
		sprite_encapuchado.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite_encapuchado.scale = Vector2(ESCALA_ENCAPUCHADO, ESCALA_ENCAPUCHADO)
		sprite_encapuchado.hframes = 8
		sprite_encapuchado.vframes = 4
		sprite_encapuchado.frame = 0

	var anim_encapuchado: AnimationPlayer = encapuchado.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim_encapuchado != null:
		anim_encapuchado.autoplay = ""
		anim_encapuchado.stop()
		if anim_encapuchado.has_animation("RESET"):
			anim_encapuchado.play("RESET")
			anim_encapuchado.advance(0.0)
		if anim_encapuchado.has_animation("idle"):
			anim_encapuchado.play("idle")

	var cuerpo_pies: StaticBody2D = StaticBody2D.new()
	cuerpo_pies.name = "ColisionPies"
	cuerpo_pies.position = encapuchado_offset_pies.round()
	var forma_pies: CollisionShape2D = CollisionShape2D.new()
	var rect_pies: RectangleShape2D = RectangleShape2D.new()
	rect_pies.size = encapuchado_colision_pies
	forma_pies.shape = rect_pies
	cuerpo_pies.add_child(forma_pies)
	encapuchado.add_child(cuerpo_pies)

	var zona_aviso: Area2D = Area2D.new()
	zona_aviso.name = "ZonaAviso"
	zona_aviso.position = encapuchado_offset_pies.round()
	zona_aviso.monitoring = true
	zona_aviso.monitorable = false
	var forma_aviso: CollisionShape2D = CollisionShape2D.new()
	var circulo_aviso: CircleShape2D = CircleShape2D.new()
	circulo_aviso.radius = encapuchado_radio_aviso
	forma_aviso.shape = circulo_aviso
	zona_aviso.add_child(forma_aviso)
	zona_aviso.body_entered.connect(_on_encapuchado_zona_entered)
	zona_aviso.body_exited.connect(_on_encapuchado_zona_exited)
	encapuchado.add_child(zona_aviso)

	_actualizar_profundidad_encapuchado()


func _actualizar_profundidad_encapuchado() -> void:
	if _encapuchado == null or not is_instance_valid(_encapuchado) or jugador == null:
		return
	var y_pies_jugador: float = jugador.global_position.y + 69.0 * jugador.scale.y
	var y_pies_encapuchado: float = _encapuchado.global_position.y + OFFSET_PIES_ENCAPUCHADO
	_encapuchado.z_index = 5 if y_pies_jugador < y_pies_encapuchado else 3


func _on_encapuchado_zona_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	if _en_zona_encapuchado or _aviso_encapuchado_abierto or _saliendo or get_tree().paused:
		return
	_en_zona_encapuchado = true
	_mostrar_aviso_encapuchado()


func _on_encapuchado_zona_exited(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		_en_zona_encapuchado = false


func _mostrar_aviso_encapuchado() -> void:
	if _aviso_encapuchado_abierto or _saliendo or get_tree().paused:
		return
	var recurso: DialogueResource = load(DIALOGO_NOCHE_2_RUTA) as DialogueResource
	if recurso == null:
		push_warning("No se encontró el diálogo del encapuchado: " + DIALOGO_NOCHE_2_RUTA)
		return
	if not recurso.cues.has(TITULO_AVISO_ENCAPUCHADO):
		push_warning("Falta el título '~ %s' en %s (reimporta el .dialogue en Godot)." % [TITULO_AVISO_ENCAPUCHADO, DIALOGO_NOCHE_2_RUTA])
		return

	_aviso_encapuchado_abierto = true
	if jugador != null and is_instance_valid(jugador):
		jugador.velocity = Vector2.ZERO
		jugador.set_physics_process(false)
		var anim_jug: AnimationPlayer = jugador.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if anim_jug != null and anim_jug.has_animation("idle"):
			anim_jug.play("idle")

	DialogueManager.show_dialogue_balloon(recurso, TITULO_AVISO_ENCAPUCHADO)
	while is_inside_tree():
		var recurso_fin: DialogueResource = await DialogueManager.dialogue_ended
		if recurso_fin == recurso:
			break

	if is_instance_valid(jugador):
		jugador.set_physics_process(true)
	_aviso_encapuchado_abierto = false


func _iniciar_ambiente() -> void:
	if Estado.esta_en_lugar_cerrado():
		Estado.salir_a_calle(0.8)

	if get_node_or_null("VientoIglesia") == null and ResourceLoader.exists("res://audio/efectos_dialogos/viento.mp3"):
		var viento: AudioStreamPlayer = AudioStreamPlayer.new()
		viento.name = "VientoIglesia"
		var st: AudioStream = load("res://audio/efectos_dialogos/viento.mp3") as AudioStream
		if st is AudioStreamMP3:
			(st as AudioStreamMP3).loop = true
		viento.stream = st
		viento.volume_db = -10.0
		viento.finished.connect(viento.play)
		add_child(viento)
		viento.play()

	if get_node_or_null("TicTacReloj") == null and ResourceLoader.exists("res://audio/efectos_dialogos/reloj.mp3"):
		var reloj: AudioStreamPlayer = AudioStreamPlayer.new()
		reloj.name = "TicTacReloj"
		var st_r: AudioStream = load("res://audio/efectos_dialogos/reloj.mp3") as AudioStream
		if st_r is AudioStreamMP3:
			(st_r as AudioStreamMP3).loop = true
		reloj.stream = st_r
		reloj.volume_db = -16.0
		reloj.finished.connect(reloj.play)
		add_child(reloj)
		reloj.play()

	Estado.reproducir_efecto("campanas", -14.0)


func _detener_ambiente_calle() -> void:
	for nombre_nodo: String in ["VientoIglesia", "TicTacReloj"]:
		var rep: AudioStreamPlayer = get_node_or_null(nombre_nodo) as AudioStreamPlayer
		if rep != null and rep.playing:
			rep.stop()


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
	if Estado.noche != 5:
		if ResourceLoader.exists("res://audio/efectos_dialogos/tres_golpes.wav") and _indice_nota_casa == 1:
			var sfx: AudioStreamPlayer = AudioStreamPlayer.new()
			sfx.stream = load("res://audio/efectos_dialogos/tres_golpes.wav") as AudioStream
			sfx.volume_db = -14.0
			sfx.finished.connect(sfx.queue_free)
			add_child(sfx)
			sfx.play()
		else:
			Estado.reproducir_efecto("puerta", -12.0)
		_mostrar_pensamiento(NOTAS_CASA_ABANDONADA[_indice_nota_casa])
		_indice_nota_casa = (_indice_nota_casa + 1) % NOTAS_CASA_ABANDONADA.size()
		return

	if _saliendo:
		return
	_saliendo = true
	aviso_casa.hide()
	_detener_ambiente_calle()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -6.0)
	Transicion.cambiar_escena("res://casa_abandonada_interior.tscn", "Interior de la casa abandonada", 0.65)


func _entrar_a_iglesia() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_iglesia.hide()
	_detener_ambiente_calle()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -6.0)
	Transicion.cambiar_escena("res://iglesia_interior.tscn", "Interior de la iglesia", 0.65)


func _entrar_a_parque() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_parque.hide()
	_detener_ambiente_calle()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -7.0)
	Transicion.cambiar_escena("res://parque_interior.tscn", "Parque de la iglesia", 0.65)


func _volver_a_calle() -> void:
	if _saliendo:
		return
	_saliendo = true
	_detener_ambiente_calle()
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
