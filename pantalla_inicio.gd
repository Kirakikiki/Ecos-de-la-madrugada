extends Control

const VentanaEspaciosScene: PackedScene = preload("res://ventana_espacios.tscn")
const FuenteTituloMenu: Font = preload("res://ui/fuentes/cinzel_titulo.tres")

const COLOR_SELECCION := Color("fff0c8")
const COLOR_NORMAL := Color("a89f8e")
const COLOR_ATENUADO := Color("5e5950")
const COLOR_FONDO_SEL := Color(0.08, 0.10, 0.16, 0.72)
const TITULO_POS_FINAL := Vector2(10.0, 8.0)

@export_group("Transicion normal")
@export var duracion_fundido_fondo: float = 1.2
@export var retraso_titulo: float = 0.6
@export var duracion_titulo: float = 1.5
@export var desplazamiento_titulo_px: int = 4
@export var retraso_opciones_tras_titulo: float = 0.5
@export var escalon_opciones: float = 0.25
@export var duracion_opcion: float = 0.6

@export_group("Transicion al saltar video")
@export var duracion_fundido_fondo_rapido: float = 0.4
@export var retraso_titulo_rapido: float = 0.15
@export var duracion_titulo_rapido: float = 0.45
@export var retraso_opciones_rapido: float = 0.15
@export var escalon_opciones_rapido: float = 0.1
@export var duracion_opcion_rapido: float = 0.25

var _video: VideoStreamPlayer
var _menu_capa: Control
var _fondo_fijo: TextureRect
var _velo_izq: ColorRect
var _titulo: TextureRect
var _musica: AudioStreamPlayer
var _ventana_espacios: Control

var _botones: Array[Button] = []
var _indice: int = 0
var _en_video: bool = true
var _en_entrada: bool = false
var _menu_activo: bool = false
var _transicionando: bool = false
var _hay_guardados: bool = false
var _tween_entrada: Tween = null


func _ready() -> void:
	get_tree().paused = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	Estado.detener_musica()
	Estado.detener_todos_los_efectos()
	if is_instance_valid(HudPa):
		HudPa.hide()
	if is_instance_valid(Diario):
		Diario.hide()

	_hay_guardados = Guardado.existe_algun_guardado()
	_construir_ui()
	_iniciar_musica()

	if Estado.saltar_intro_menu:
		Estado.saltar_intro_menu = false
		_lanzar_animacion_entrada(false, false)
	else:
		_iniciar_video()


func _construir_ui() -> void:
	var fondo_negro := ColorRect.new()
	fondo_negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo_negro.color = Color.BLACK
	fondo_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo_negro)

	_video = VideoStreamPlayer.new()
	_video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_video.expand = true
	_video.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.stream = load("res://video/intro_menu.ogv")
	_video.finished.connect(_mostrar_menu)
	add_child(_video)

	# _menu_capa va por encima de _video para permitir el fundido cruzado sin cortes
	_menu_capa = Control.new()
	_menu_capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_capa.hide()
	add_child(_menu_capa)

	_fondo_fijo = TextureRect.new()
	_fondo_fijo.texture = preload("res://imagenes/menu/fondo_fijo.png")
	_fondo_fijo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_fondo_fijo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fondo_fijo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fondo_fijo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_fondo_fijo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondo_fijo.modulate.a = 0.0
	_menu_capa.add_child(_fondo_fijo)

	_velo_izq = ColorRect.new()
	_velo_izq.offset_left = 0
	_velo_izq.offset_top = 0
	_velo_izq.offset_right = 166
	_velo_izq.offset_bottom = 192
	_velo_izq.color = Color(0.03, 0.04, 0.08, 0.30)
	_velo_izq.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo_izq.modulate.a = 0.0
	_menu_capa.add_child(_velo_izq)

	_titulo = TextureRect.new()
	_titulo.texture = preload("res://imagenes/menu/titulo_juego.png")
	_titulo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_titulo.offset_left = TITULO_POS_FINAL.x
	_titulo.offset_top = TITULO_POS_FINAL.y
	_titulo.offset_right = TITULO_POS_FINAL.x + 138.0
	_titulo.offset_bottom = TITULO_POS_FINAL.y + 77.0
	_titulo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_titulo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_titulo.modulate.a = 0.0
	_menu_capa.add_child(_titulo)

	var opciones := VBoxContainer.new()
	opciones.offset_left = 14
	opciones.offset_top = 94
	opciones.offset_right = 144
	opciones.offset_bottom = 148
	opciones.add_theme_constant_override("separation", 4)
	_menu_capa.add_child(opciones)

	var textos: Array[String] = ["Nueva partida", "Continuar"]
	var callbacks: Array[Callable] = [_on_nueva_partida, _on_continuar]

	for i: int in range(textos.size()):
		var btn := Button.new()
		btn.text = textos[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(126, 18)
		btn.add_theme_font_override("font", FuenteTituloMenu)
		btn.add_theme_font_size_override("font_size", 8)
		btn.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07, 0.9))
		btn.add_theme_constant_override("outline_size", 2)
		btn.modulate.a = 0.0
		btn.pressed.connect(callbacks[i])
		btn.mouse_entered.connect(_on_opcion_hover.bind(i))
		opciones.add_child(btn)
		_botones.append(btn)

	_ventana_espacios = VentanaEspaciosScene.instantiate()
	_ventana_espacios.cerrado.connect(_on_espacios_cerrado)
	_ventana_espacios.partida_cargada.connect(_on_partida_cargada)
	add_child(_ventana_espacios)

	_musica = AudioStreamPlayer.new()
	_musica.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_musica)


func _iniciar_musica() -> void:
	var ruta := "res://audio/musica/menu_bucle.ogg"
	if not ResourceLoader.exists(ruta):
		return
	var audio: Resource = load(ruta)
	if audio == null:
		return
	var ogg := audio as AudioStreamOggVorbis
	if ogg != null:
		ogg.loop = true
	_musica.stream = audio as AudioStream
	_musica.volume_db = -6.0
	_musica.finished.connect(func():
		if is_inside_tree() and not _transicionando:
			_musica.play()
	)
	_musica.play()


func _iniciar_video() -> void:
	if _video.stream == null:
		_lanzar_animacion_entrada(false, false)
		return
	_en_video = true
	_en_entrada = false
	_menu_activo = false
	_video.paused = false
	_video.show()
	_video.play()


func _mostrar_menu(rapido: bool = false) -> void:
	if not _en_video:
		return
	if rapido and _video.is_playing():
		_video.paused = true
	_lanzar_animacion_entrada(true, rapido)


func _lanzar_animacion_entrada(con_fondo: bool, rapido: bool) -> void:
	if _tween_entrada != null and _tween_entrada.is_valid():
		_tween_entrada.kill()

	_en_video = false
	_en_entrada = true
	_menu_activo = false
	_hay_guardados = Guardado.existe_algun_guardado()

	var dur_fondo: float = duracion_fundido_fondo_rapido if rapido else duracion_fundido_fondo
	var delay_titulo: float = retraso_titulo_rapido if rapido else retraso_titulo
	var dur_titulo: float = duracion_titulo_rapido if rapido else duracion_titulo
	var delay_op_tras: float = retraso_opciones_rapido if rapido else retraso_opciones_tras_titulo
	var escalon: float = escalon_opciones_rapido if rapido else escalon_opciones
	var dur_op: float = duracion_opcion_rapido if rapido else duracion_opcion

	_menu_capa.show()
	if con_fondo:
		_fondo_fijo.modulate.a = 0.0
		_velo_izq.modulate.a = 0.0
	else:
		_detener_y_ocultar_video()
		_fondo_fijo.modulate.a = 1.0
		_velo_izq.modulate.a = 1.0
		delay_titulo = 0.15

	_titulo.modulate.a = 0.0
	_titulo.position = Vector2(TITULO_POS_FINAL.x, TITULO_POS_FINAL.y + float(desplazamiento_titulo_px))

	for btn: Button in _botones:
		btn.modulate.a = 0.0
		btn.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_refrescar_opciones()

	_tween_entrada = create_tween().set_parallel(true)

	if con_fondo:
		_tween_entrada.tween_property(_fondo_fijo, "modulate:a", 1.0, dur_fondo).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween_entrada.tween_property(_velo_izq, "modulate:a", 1.0, dur_fondo).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween_entrada.tween_callback(_detener_y_ocultar_video).set_delay(dur_fondo)

	_tween_entrada.tween_property(_titulo, "modulate:a", 1.0, dur_titulo).set_delay(delay_titulo).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if desplazamiento_titulo_px != 0:
		_tween_entrada.tween_method(
			func(y: float) -> void: _titulo.position.y = roundf(y),
			TITULO_POS_FINAL.y + float(desplazamiento_titulo_px),
			TITULO_POS_FINAL.y,
			dur_titulo
		).set_delay(delay_titulo).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var base_op: float = delay_titulo + delay_op_tras
	for i: int in range(_botones.size()):
		var btn: Button = _botones[i]
		var retraso_btn: float = base_op + float(i) * escalon
		_tween_entrada.tween_property(btn, "modulate:a", 1.0, dur_op).set_delay(retraso_btn).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_tween_entrada.chain().tween_callback(_completar_entrada_al_instante)


func _completar_entrada_al_instante() -> void:
	if _tween_entrada != null and _tween_entrada.is_valid():
		_tween_entrada.kill()
	_tween_entrada = null

	_detener_y_ocultar_video()
	_en_video = false
	_en_entrada = false
	_menu_activo = true
	_hay_guardados = Guardado.existe_algun_guardado()

	_menu_capa.show()
	_fondo_fijo.modulate.a = 1.0
	_velo_izq.modulate.a = 1.0
	_titulo.modulate.a = 1.0
	_titulo.position = TITULO_POS_FINAL

	for btn: Button in _botones:
		btn.modulate.a = 1.0
		btn.mouse_filter = Control.MOUSE_FILTER_STOP

	_refrescar_opciones()


func _detener_y_ocultar_video() -> void:
	if _video.is_playing():
		_video.stop()
	_video.paused = false
	_video.hide()


func _refrescar_opciones() -> void:
	var etiquetas: Array[String] = ["Nueva partida", "Continuar"]
	for i: int in range(_botones.size()):
		var btn: Button = _botones[i]
		var seleccionado: bool = _menu_activo and (i == _indice)
		btn.text = ("» " + etiquetas[i]) if seleccionado else ("  " + etiquetas[i])

		var sb_sel := StyleBoxFlat.new()
		sb_sel.bg_color = COLOR_FONDO_SEL if seleccionado else Color(0, 0, 0, 0)
		sb_sel.content_margin_left = 4
		sb_sel.content_margin_right = 6
		sb_sel.content_margin_top = 2
		sb_sel.content_margin_bottom = 2
		if seleccionado:
			sb_sel.border_color = Color("c8933a")
			sb_sel.border_width_left = 2

		btn.add_theme_stylebox_override("normal", sb_sel)
		btn.add_theme_stylebox_override("hover", sb_sel)
		btn.add_theme_stylebox_override("pressed", sb_sel)

		var color_texto: Color = COLOR_SELECCION
		if not seleccionado:
			if i == 1 and not _hay_guardados:
				color_texto = COLOR_ATENUADO
			else:
				color_texto = COLOR_NORMAL
		elif i == 1 and not _hay_guardados:
			color_texto = COLOR_NORMAL
		btn.add_theme_color_override("font_color", color_texto)
		btn.add_theme_color_override("font_hover_color", color_texto)
		btn.add_theme_color_override("font_pressed_color", color_texto)


func _on_opcion_hover(i: int) -> void:
	if not _menu_activo or _transicionando or _ventana_espacios.visible:
		return
	_indice = i
	_refrescar_opciones()


func _input(event: InputEvent) -> void:
	if _transicionando:
		return

	if _en_video:
		var es_tecla: bool = event is InputEventKey and event.pressed and not event.echo
		var es_clic: bool = event is InputEventMouseButton and event.pressed
		if es_tecla or es_clic:
			get_viewport().set_input_as_handled()
			_mostrar_menu(true)
		return

	if _en_entrada:
		var es_tecla: bool = event is InputEventKey and event.pressed and not event.echo
		var es_clic: bool = event is InputEventMouseButton and event.pressed
		if es_tecla or es_clic:
			get_viewport().set_input_as_handled()
			_completar_entrada_al_instante()
		return

	if not _menu_activo or _ventana_espacios.visible:
		return

	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		get_viewport().set_input_as_handled()
		_indice = (_indice - 1 + _botones.size()) % _botones.size()
		_refrescar_opciones()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		get_viewport().set_input_as_handled()
		_indice = (_indice + 1) % _botones.size()
		_refrescar_opciones()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_botones[_indice].pressed.emit()


func _desvanecer_musica() -> void:
	if _musica.playing:
		var t := create_tween()
		t.tween_property(_musica, "volume_db", -60.0, 0.4)
		t.tween_callback(_musica.stop)


func _on_nueva_partida() -> void:
	if not _menu_activo or _transicionando:
		return
	_transicionando = true
	_desvanecer_musica()
	Guardado.reiniciar_partida()
	Estado.ir_a_cabina()


func _on_continuar() -> void:
	if not _menu_activo or _transicionando:
		return
	_ventana_espacios.abrir(_ventana_espacios.Modo.CARGAR)


func _on_espacios_cerrado() -> void:
	_hay_guardados = Guardado.existe_algun_guardado()
	_refrescar_opciones()


func _on_partida_cargada(espacio: int) -> void:
	if _transicionando:
		return
	_transicionando = true
	_desvanecer_musica()
	if not Guardado.cargar_de_espacio(espacio):
		_transicionando = false
		_ventana_espacios.actualizar()
