extends CanvasLayer

signal dialogo_cerrado

const RUTA_ESTE_SCRIPT := "res://Personajes/dialogo_calle_ui.gd"
const FuenteNombre: Font = preload("res://ui/fuentes/cinzel_titulo.tres")
const FuenteTexto: Font = preload("res://ui/fuentes/AveriaSerifLibre-Regular.ttf")
const FuenteCursiva: Font = preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf")
const C_FONDO := Color(0.05, 0.06, 0.09, 0.95)
const C_BORDE := Color(0.78, 0.58, 0.24, 0.92)
const C_NOMBRE := Color(0.93, 0.76, 0.44, 1.0)
const C_ROL := Color(0.64, 0.59, 0.49, 1.0)
const C_TEXTO := Color(0.93, 0.90, 0.82, 1.0)
const C_HINT := Color(0.82, 0.68, 0.40, 0.9)

static var _instancia: CanvasLayer = null

var activo: bool = false
var _lineas: Array[String] = []
var _indice: int = 0
var _escribiendo: bool = false
var _chars_visibles: float = 0.0
var _vel_texto: float = 46.0
var _jugador_bloqueado: CharacterBody2D = null
var _tiempo_apertura: float = 0.0

var _panel: PanelContainer
var _lbl_nombre: Label
var _lbl_rol: Label
var _lbl_texto: Label
var _lbl_hint: Label


static func obtener(arbol: SceneTree) -> CanvasLayer:
	if _instancia != null and is_instance_valid(_instancia) and _instancia.is_inside_tree():
		return _instancia
	var scr := load(RUTA_ESTE_SCRIPT) as GDScript
	var ui := scr.new() as CanvasLayer
	ui.name = "DialogoCalleUI"
	arbol.current_scene.add_child(ui)
	_instancia = ui
	return ui


static func esta_abierto() -> bool:
	return _instancia != null and is_instance_valid(_instancia) and bool(_instancia.get("activo"))


func _ready() -> void:
	layer = 38
	visible = false
	_construir_interfaz()


func _exit_tree() -> void:
	if activo:
		_liberar_jugador()
	if _instancia == self:
		_instancia = null


func _construir_interfaz() -> void:
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.offset_left = -160.0
	_panel.offset_right = 160.0
	_panel.offset_top = -56.0
	_panel.offset_bottom = -5.0

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = C_FONDO
	estilo.border_color = C_BORDE
	estilo.set_border_width_all(1)
	estilo.border_width_top = 2
	estilo.set_corner_radius_all(2)
	estilo.content_margin_left = 7.0
	estilo.content_margin_right = 7.0
	estilo.content_margin_top = 4.0
	estilo.content_margin_bottom = 4.0
	_panel.add_theme_stylebox_override("panel", estilo)
	raiz.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	_panel.add_child(vbox)

	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 6)
	vbox.add_child(barra)

	_lbl_nombre = Label.new()
	_lbl_nombre.add_theme_font_override("font", FuenteNombre)
	_lbl_nombre.add_theme_color_override("font_color", C_NOMBRE)
	_lbl_nombre.add_theme_font_size_override("font_size", 8)
	barra.add_child(_lbl_nombre)

	_lbl_rol = Label.new()
	_lbl_rol.add_theme_font_override("font", FuenteCursiva)
	_lbl_rol.add_theme_color_override("font_color", C_ROL)
	_lbl_rol.add_theme_font_size_override("font_size", 6)
	_lbl_rol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_rol.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	barra.add_child(_lbl_rol)

	_lbl_hint = Label.new()
	_lbl_hint.text = "[E] Seguir"
	_lbl_hint.add_theme_font_override("font", FuenteCursiva)
	_lbl_hint.add_theme_color_override("font_color", C_HINT)
	_lbl_hint.add_theme_font_size_override("font_size", 6)
	_lbl_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	barra.add_child(_lbl_hint)

	var sep := ColorRect.new()
	sep.color = Color(0.55, 0.42, 0.20, 0.45)
	sep.custom_minimum_size = Vector2(0.0, 1.0)
	vbox.add_child(sep)

	_lbl_texto = Label.new()
	_lbl_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_texto.custom_minimum_size = Vector2(302.0, 26.0)
	_lbl_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lbl_texto.add_theme_font_override("font", FuenteTexto)
	_lbl_texto.add_theme_color_override("font_color", C_TEXTO)
	_lbl_texto.add_theme_font_size_override("font_size", 7)
	_lbl_texto.add_theme_constant_override("line_spacing", 1)
	vbox.add_child(_lbl_texto)


func mostrar_dialogo(nombre: String, rol: String, lineas: Array[String], jugador: CharacterBody2D = null) -> void:
	if lineas.is_empty():
		return
	activo = true
	_tiempo_apertura = 0.0
	_lineas = lineas.duplicate()
	_indice = 0
	_lbl_nombre.text = nombre
	_lbl_rol.text = ("· " + rol) if rol != "" else ""

	if jugador != null and is_instance_valid(jugador):
		_jugador_bloqueado = jugador
		_jugador_bloqueado.velocity = Vector2.ZERO
		_jugador_bloqueado.set_physics_process(false)
		var anim := _jugador_bloqueado.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if anim != null and anim.has_animation("idle"):
			anim.play("idle")

	visible = true
	_mostrar_linea_actual()


func _mostrar_linea_actual() -> void:
	_lbl_texto.text = _lineas[_indice]
	_lbl_texto.visible_characters = 0
	_chars_visibles = 0.0
	_escribiendo = true
	_lbl_hint.text = "[E] Saltar" if _lineas[_indice].length() > 12 else (_texto_hint_fin())


func _texto_hint_fin() -> String:
	return "[E] Seguir" if (_indice + 1 < _lineas.size()) else "[E] Cerrar"


func _process(delta: float) -> void:
	if not activo:
		return
	_tiempo_apertura += delta
	if _escribiendo:
		_chars_visibles += _vel_texto * delta
		var total := _lbl_texto.get_total_character_count()
		var n := int(_chars_visibles)
		if n >= total:
			_lbl_texto.visible_characters = -1
			_escribiendo = false
			_lbl_hint.text = _texto_hint_fin()
		else:
			_lbl_texto.visible_characters = n


func _input(event: InputEvent) -> void:
	if not activo or get_tree().paused:
		return
	if _tiempo_apertura < 0.12:
		if event.is_action_pressed("interactuar"):
			get_viewport().set_input_as_handled()
		return

	var clic_izq := false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		clic_izq = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT

	var avanzar: bool = (
		event.is_action_pressed("interactuar")
		or event.is_action_pressed("ui_accept")
		or clic_izq
	)
	var cancelar: bool = event.is_action_pressed("ui_cancel")

	if cancelar:
		get_viewport().set_input_as_handled()
		cerrar()
	elif avanzar:
		get_viewport().set_input_as_handled()
		if _escribiendo:
			_lbl_texto.visible_characters = -1
			_escribiendo = false
			_lbl_hint.text = _texto_hint_fin()
		else:
			_indice += 1
			if _indice < _lineas.size():
				_mostrar_linea_actual()
			else:
				cerrar()

func cerrar() -> void:
	if not activo:
		return
	activo = false
	visible = false
	_liberar_jugador()
	dialogo_cerrado.emit()


func _liberar_jugador() -> void:
	if _jugador_bloqueado != null and is_instance_valid(_jugador_bloqueado):
		_jugador_bloqueado.set_physics_process(true)
	_jugador_bloqueado = null
