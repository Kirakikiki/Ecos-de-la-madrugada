extends CanvasLayer

const ESCENA_INICIO := "res://pantalla_inicio.tscn"
const VentanaEspaciosScene: PackedScene = preload("res://ventana_espacios.tscn")
const MarcoUIScene: PackedScene = preload("res://ui/marco_ui.tscn")
const DialogoCalleUI = preload("res://Personajes/dialogo_calle_ui.gd")
const FuenteTitulo: Font = preload("res://ui/fuentes/cinzel_titulo.tres")

var _raiz: Control
var _panel_principal: MarcoUI
var _botones: Array[Button] = []
var _indice: int = 0

var _modal_salir: Control
var _marco_salir: MarcoUI
var _btn_salir_si: Button
var _btn_salir_no: Button
var _confirmando_salir: bool = false
var _opcion_salir: int = 1

var _ventana_espacios: Control
var _foco_previo: Control = null


func _ready() -> void:
	layer = 130
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construir_ui()
	hide()
	_raiz.hide()


func _construir_ui() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_raiz.theme = preload("res://ui/tema_ui.tres")
	add_child(_raiz)

	var velo := ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.0, 0.0, 0.0, 0.65)
	_raiz.add_child(velo)

	_panel_principal = MarcoUIScene.instantiate() as MarcoUI
	_panel_principal.custom_minimum_size = Vector2(126, 0)
	_raiz.add_child(_panel_principal)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 5)
	_panel_principal.obtener_contenedor().add_child(vbox)

	var titulo := Label.new()
	titulo.text = "PAUSA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_override("font", FuenteTitulo)
	titulo.add_theme_font_size_override("font_size", 10)
	titulo.add_theme_color_override("font_color", MarcoUI.COLOR_TITULO)
	vbox.add_child(titulo)

	var textos: Array[String] = ["Continuar", "Guardar", "Salir"]
	var callbacks: Array[Callable] = [_cerrar_pausa, _abrir_guardar, _abrir_confirmacion_salir]

	for i: int in range(textos.size()):
		var btn := Button.new()
		btn.text = textos[i]
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(88, 18)
		btn.add_theme_font_size_override("font_size", 8)
		btn.pressed.connect(callbacks[i])
		btn.mouse_entered.connect(_on_boton_hover.bind(i))
		vbox.add_child(btn)
		_botones.append(btn)

	_panel_principal.ajustar_centro()

	_construir_modal_salir()

	_ventana_espacios = VentanaEspaciosScene.instantiate()
	_ventana_espacios.cerrado.connect(_on_espacios_cerrado)
	_raiz.add_child(_ventana_espacios)


func _construir_modal_salir() -> void:
	_modal_salir = Control.new()
	_modal_salir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_salir.hide()
	_raiz.add_child(_modal_salir)

	var velo := ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.0, 0.0, 0.0, 0.65)
	_modal_salir.add_child(velo)

	_marco_salir = MarcoUIScene.instantiate() as MarcoUI
	_marco_salir.custom_minimum_size = Vector2(198, 0)
	_modal_salir.add_child(_marco_salir)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 8)
	_marco_salir.obtener_contenedor().add_child(vbox)

	var lbl := Label.new()
	lbl.text = "¿Seguro? Se perderá el progreso no guardado"
	lbl.custom_minimum_size = Vector2(160, 0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", MarcoUI.COLOR_TEXTO_NORM)
	vbox.add_child(lbl)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(hbox)

	_btn_salir_si = Button.new()
	_btn_salir_si.text = "Sí"
	_btn_salir_si.focus_mode = Control.FOCUS_NONE
	_btn_salir_si.custom_minimum_size = Vector2(44, 17)
	_btn_salir_si.add_theme_font_size_override("font_size", 8)
	_btn_salir_si.pressed.connect(_confirmar_salir)
	_btn_salir_si.mouse_entered.connect(func(): _seleccionar_salir(0))
	hbox.add_child(_btn_salir_si)

	_btn_salir_no = Button.new()
	_btn_salir_no.text = "No"
	_btn_salir_no.focus_mode = Control.FOCUS_NONE
	_btn_salir_no.custom_minimum_size = Vector2(44, 17)
	_btn_salir_no.add_theme_font_size_override("font_size", 8)
	_btn_salir_no.pressed.connect(_cerrar_confirmacion_salir)
	_btn_salir_no.mouse_entered.connect(func(): _seleccionar_salir(1))
	hbox.add_child(_btn_salir_no)

	_marco_salir.ajustar_centro()


func _puede_abrir_pausa() -> bool:
	if Transicion.esta_ocupado():
		return false
	if get_tree().paused:
		return false
	if DialogoCalleUI.esta_abierto():
		return false
	var escena: Node = get_tree().current_scene
	if escena == null:
		return false
	if escena.scene_file_path == ESCENA_INICIO:
		return false
	return true


func _abrir_pausa() -> void:
	_foco_previo = get_viewport().gui_get_focus_owner()
	if is_instance_valid(_foco_previo):
		_foco_previo.release_focus()

	get_tree().paused = true
	_indice = 0
	_confirmando_salir = false
	_modal_salir.hide()
	_ventana_espacios.hide()
	_panel_principal.ajustar_centro()
	_panel_principal.show()
	_refrescar_botones()
	_raiz.show()
	show()


func _cerrar_pausa() -> void:
	_confirmando_salir = false
	_modal_salir.hide()
	_ventana_espacios.hide()
	_raiz.hide()
	hide()
	get_tree().paused = false

	if is_instance_valid(_foco_previo) and _foco_previo.is_visible_in_tree():
		_foco_previo.grab_focus()
	_foco_previo = null


func _abrir_guardar() -> void:
	_panel_principal.hide()
	_ventana_espacios.abrir(_ventana_espacios.Modo.GUARDAR)


func _on_espacios_cerrado() -> void:
	if visible:
		_panel_principal.ajustar_centro()
		_panel_principal.show()
		_refrescar_botones()


func _abrir_confirmacion_salir() -> void:
	_confirmando_salir = true
	_opcion_salir = 1
	_refrescar_confirmacion_salir()
	_panel_principal.hide()
	_marco_salir.ajustar_centro()
	_modal_salir.show()


func _cerrar_confirmacion_salir() -> void:
	_confirmando_salir = false
	_modal_salir.hide()
	_panel_principal.ajustar_centro()
	_panel_principal.show()
	_refrescar_botones()


func _confirmar_salir() -> void:
	_confirmando_salir = false
	_modal_salir.hide()
	_ventana_espacios.hide()
	_raiz.hide()
	hide()
	_foco_previo = null

	Estado.detener_musica()
	Estado.detener_todos_los_efectos()
	var escena: Node = get_tree().current_scene
	if escena != null:
		for hijo: Node in escena.get_children():
			if hijo is CanvasLayer and hijo.has_method("start"):
				hijo.hide()
				hijo.queue_free()
	if is_instance_valid(HudPa):
		HudPa.hide()
	if is_instance_valid(Diario):
		Diario.hide()

	get_tree().paused = false
	Estado.saltar_intro_menu = true
	Transicion.cambiar_escena(ESCENA_INICIO, "", 0.4)


func _on_boton_hover(i: int) -> void:
	if _confirmando_salir or _ventana_espacios.visible:
		return
	_indice = i
	_refrescar_botones()


func _seleccionar_salir(i: int) -> void:
	_opcion_salir = clampi(i, 0, 1)
	_refrescar_confirmacion_salir()


func _refrescar_botones() -> void:
	for i: int in range(_botones.size()):
		MarcoUI.aplicar_estilo_boton(_botones[i], i == _indice)


func _refrescar_confirmacion_salir() -> void:
	var btns: Array[Button] = [_btn_salir_si, _btn_salir_no]
	for i: int in range(btns.size()):
		MarcoUI.aplicar_estilo_boton(btns[i], i == _opcion_salir)


func _input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("ui_cancel") and _puede_abrir_pausa():
			get_viewport().set_input_as_handled()
			_abrir_pausa()
		return

	if _ventana_espacios.visible:
		return

	if _confirmando_salir:
		if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left") or event.is_action_pressed("ui_up"):
			get_viewport().set_input_as_handled()
			_seleccionar_salir(0)
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right") or event.is_action_pressed("ui_down"):
			get_viewport().set_input_as_handled()
			_seleccionar_salir(1)
		elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
			get_viewport().set_input_as_handled()
			if _opcion_salir == 0:
				_confirmar_salir()
			else:
				_cerrar_confirmacion_salir()
		elif event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_cerrar_confirmacion_salir()
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cerrar_pausa()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		get_viewport().set_input_as_handled()
		_indice = (_indice - 1 + _botones.size()) % _botones.size()
		_refrescar_botones()
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		get_viewport().set_input_as_handled()
		_indice = (_indice + 1) % _botones.size()
		_refrescar_botones()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_botones[_indice].pressed.emit()
