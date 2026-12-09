extends Control

enum Modo { CARGAR, GUARDAR }

signal cerrado
signal partida_cargada(espacio: int)
signal partida_guardada(espacio: int)

const MarcoUIScene: PackedScene = preload("res://ui/marco_ui.tscn")
const FuenteTitulo: Font = preload("res://ui/fuentes/cinzel_titulo.tres")
const FuenteNegrita: Font = preload("res://ui/fuentes/AveriaSerifLibre-Bold.ttf")
const FuenteCursiva: Font = preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf")

var modo: Modo = Modo.CARGAR
var _indice: int = 0
var _bloqueado: bool = false
var _confirmando: bool = false
var _opcion_confirmar: int = 1    # 0 = Sí, 1 = No (seguro por defecto)

var _filas: Array[Dictionary] = []
var _marco_principal: MarcoUI
var _titulo: Label
var _aviso: Label
var _modal_confirmar: Control
var _marco_confirmar: MarcoUI
var _btn_si: Button
var _btn_no: Button
var _estilo_sel: StyleBoxFlat
var _estilo_norm: StyleBoxFlat


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	theme = preload("res://ui/tema_ui.tres")
	_construir_ui()
	hide()


func abrir(nuevo_modo: Modo) -> void:
	modo = nuevo_modo
	_bloqueado = false
	_confirmando = false
	_modal_confirmar.hide()
	_indice = 0
	actualizar()
	_restaurar_aviso_base()
	_marco_principal.ajustar_centro()
	show()


func cerrar() -> void:
	_confirmando = false
	_bloqueado = false
	_modal_confirmar.hide()
	hide()
	cerrado.emit()


func actualizar() -> void:
	if modo == Modo.CARGAR:
		_titulo.text = "¿Qué memoria quieres cargar?"
	else:
		_titulo.text = "¿Dónde quieres guardar?"

	for i: int in range(Guardado.NUM_ESPACIOS):
		var espacio: int = i + 1
		var info: Dictionary = Guardado.info_espacio(espacio)
		var fila: Dictionary = _filas[i]
		var lbl_izq: Label = fila["izq"]
		var lbl_der: Label = fila["der"]
		var ocupado: bool = bool(info.get("ocupado", false))

		fila["ocupado"] = ocupado
		if ocupado:
			lbl_izq.text = "Espacio %d · Noche %d" % [espacio, int(info.get("noche", 1))]
			lbl_izq.add_theme_font_override("font", FuenteNegrita)
			lbl_der.text = str(info.get("fecha_hora", ""))
		else:
			lbl_izq.text = "Espacio %d · Espacio vacío" % espacio
			lbl_izq.add_theme_font_override("font", FuenteCursiva)
			lbl_der.text = ""

	_refrescar_seleccion()


func _construir_ui() -> void:
	_estilo_sel = StyleBoxFlat.new()
	_estilo_sel.bg_color = MarcoUI.COLOR_FONDO_SEL
	_estilo_sel.border_color = MarcoUI.COLOR_BORDE_SEL
	_estilo_sel.set_border_width_all(1)

	_estilo_norm = StyleBoxFlat.new()
	_estilo_norm.bg_color = MarcoUI.COLOR_FONDO_NORM
	_estilo_norm.border_color = MarcoUI.COLOR_BORDE_NORM
	_estilo_norm.set_border_width_all(1)

	var velo := ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.0, 0.0, 0.0, 0.72)
	add_child(velo)

	_marco_principal = MarcoUIScene.instantiate() as MarcoUI
	_marco_principal.custom_minimum_size = Vector2(304, 144)
	add_child(_marco_principal)

	var contenido := VBoxContainer.new()
	contenido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenido.add_theme_constant_override("separation", 5)
	_marco_principal.obtener_contenedor().add_child(contenido)

	_titulo = Label.new()
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_override("font", FuenteTitulo)
	_titulo.add_theme_font_size_override("font_size", 8)
	_titulo.add_theme_color_override("font_color", MarcoUI.COLOR_TITULO)
	contenido.add_child(_titulo)

	var lista := VBoxContainer.new()
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 3)
	contenido.add_child(lista)

	for i: int in range(Guardado.NUM_ESPACIOS):
		var fila_panel := PanelContainer.new()
		fila_panel.custom_minimum_size = Vector2(0, 22)
		fila_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		fila_panel.add_theme_stylebox_override("panel", _estilo_norm)
		lista.add_child(fila_panel)

		var margen := MarginContainer.new()
		margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margen.add_theme_constant_override("margin_left", 6)
		margen.add_theme_constant_override("margin_right", 6)
		margen.add_theme_constant_override("margin_top", 2)
		margen.add_theme_constant_override("margin_bottom", 2)
		fila_panel.add_child(margen)

		var hbox := HBoxContainer.new()
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 6)
		margen.add_child(hbox)

		var lbl_izq := Label.new()
		lbl_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_izq.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_izq.clip_text = true
		lbl_izq.add_theme_font_size_override("font_size", 8)
		hbox.add_child(lbl_izq)

		var lbl_der := Label.new()
		lbl_der.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl_der.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_der.add_theme_font_size_override("font_size", 7)
		hbox.add_child(lbl_der)

		fila_panel.mouse_entered.connect(_on_fila_hover.bind(i))
		fila_panel.gui_input.connect(_on_fila_gui_input.bind(i))

		_filas.append({
			"panel": fila_panel,
			"izq": lbl_izq,
			"der": lbl_der,
			"ocupado": false,
		})

	_aviso = Label.new()
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.add_theme_font_size_override("font_size", 7)
	_aviso.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_VACIO)
	contenido.add_child(_aviso)

	_marco_principal.ajustar_centro()
	_construir_modal_confirmacion()


func _construir_modal_confirmacion() -> void:
	_modal_confirmar = Control.new()
	_modal_confirmar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_confirmar.hide()
	add_child(_modal_confirmar)

	var velo := ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.0, 0.0, 0.0, 0.65)
	_modal_confirmar.add_child(velo)

	_marco_confirmar = MarcoUIScene.instantiate() as MarcoUI
	_marco_confirmar.custom_minimum_size = Vector2(158, 0)
	_modal_confirmar.add_child(_marco_confirmar)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 8)
	_marco_confirmar.obtener_contenedor().add_child(vbox)

	var lbl := Label.new()
	lbl.text = "¿Sobrescribir?"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_NORM)
	vbox.add_child(lbl)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(hbox)

	_btn_si = _crear_boton_modal("Sí")
	_btn_si.pressed.connect(_on_confirmar_sobrescritura)
	_btn_si.mouse_entered.connect(func(): _seleccionar_confirmar(0))
	hbox.add_child(_btn_si)

	_btn_no = _crear_boton_modal("No")
	_btn_no.pressed.connect(_cerrar_confirmacion)
	_btn_no.mouse_entered.connect(func(): _seleccionar_confirmar(1))
	hbox.add_child(_btn_no)

	_marco_confirmar.ajustar_centro()


func _crear_boton_modal(texto: String) -> Button:
	var btn := Button.new()
	btn.text = texto
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(42, 16)
	btn.add_theme_font_size_override("font_size", 8)
	return btn


func _refrescar_seleccion() -> void:
	for i: int in range(_filas.size()):
		var fila: Dictionary = _filas[i]
		var panel: PanelContainer = fila["panel"]
		var lbl_izq: Label = fila["izq"]
		var lbl_der: Label = fila["der"]
		var ocupado: bool = bool(fila["ocupado"])

		if i == _indice:
			panel.add_theme_stylebox_override("panel", _estilo_sel)
			lbl_izq.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_SEL)
			lbl_der.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_SEL)
		else:
			panel.add_theme_stylebox_override("panel", _estilo_norm)
			lbl_izq.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_NORM if ocupado else MarcoUI.COLOR_TEXTO_VACIO)
			lbl_der.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_VACIO)


func _refrescar_confirmacion() -> void:
	var botones: Array[Button] = [_btn_si, _btn_no]
	for i: int in range(botones.size()):
		MarcoUI.aplicar_estilo_boton(botones[i], i == _opcion_confirmar)


func _seleccionar_confirmar(idx: int) -> void:
	_opcion_confirmar = clampi(idx, 0, 1)
	_refrescar_confirmacion()


func _abrir_confirmacion() -> void:
	_confirmando = true
	_opcion_confirmar = 1
	_refrescar_confirmacion()
	_marco_confirmar.ajustar_centro()
	_modal_confirmar.show()


func _cerrar_confirmacion() -> void:
	_confirmando = false
	_modal_confirmar.hide()


func _restaurar_aviso_base() -> void:
	_aviso.text = "[Enter] Seleccionar   [Esc] Volver"
	_aviso.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_VACIO)


func _input(event: InputEvent) -> void:
	if not visible or _bloqueado:
		return

	if _confirmando:
		_manejar_input_confirmacion(event)
		return

	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		get_viewport().set_input_as_handled()
		_indice = (_indice - 1 + Guardado.NUM_ESPACIOS) % Guardado.NUM_ESPACIOS
		_refrescar_seleccion()
		_restaurar_aviso_base()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		get_viewport().set_input_as_handled()
		_indice = (_indice + 1) % Guardado.NUM_ESPACIOS
		_refrescar_seleccion()
		_restaurar_aviso_base()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_activar_espacio(_indice + 1)
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrar()


func _manejar_input_confirmacion(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left") or event.is_action_pressed("ui_up"):
		get_viewport().set_input_as_handled()
		_seleccionar_confirmar(0)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right") or event.is_action_pressed("ui_down"):
		get_viewport().set_input_as_handled()
		_seleccionar_confirmar(1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		if _opcion_confirmar == 0:
			_on_confirmar_sobrescritura()
		else:
			_cerrar_confirmacion()
	elif event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cerrar_confirmacion()


func _on_fila_hover(i: int) -> void:
	if _confirmando or _bloqueado:
		return
	_indice = i
	_refrescar_seleccion()


func _on_fila_gui_input(event: InputEvent, i: int) -> void:
	if _confirmando or _bloqueado:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_indice = i
		_refrescar_seleccion()
		_activar_espacio(i + 1)


func _activar_espacio(espacio: int) -> void:
	if modo == Modo.CARGAR:
		if not Guardado.existe_espacio(espacio):
			_aviso.text = "Ese espacio está vacío"
			_aviso.add_theme_color_override("font_color", MarcoUI.COLOR_AVISO_ALERTA)
			return
		_bloqueado = true
		partida_cargada.emit(espacio)
	else:
		if Guardado.existe_espacio(espacio):
			_abrir_confirmacion()
		else:
			_ejecutar_guardado(espacio)


func _on_confirmar_sobrescritura() -> void:
	_cerrar_confirmacion()
	_ejecutar_guardado(_indice + 1)


func _ejecutar_guardado(espacio: int) -> void:
	_bloqueado = true
	var ok: bool = Guardado.guardar_en_espacio(espacio)
	actualizar()
	if ok:
		_aviso.text = "¡Partida guardada!"
		_aviso.add_theme_color_override("font_color", MarcoUI.COLOR_AVISO_OK)
		await get_tree().create_timer(0.85).timeout
		if not is_inside_tree():
			return
		_bloqueado = false
		partida_guardada.emit(espacio)
		cerrar()
	else:
		_bloqueado = false
		_aviso.text = "No se pudo guardar"
		_aviso.add_theme_color_override("font_color", MarcoUI.COLOR_AVISO_ALERTA)
