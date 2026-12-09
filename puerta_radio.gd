extends Area2D

const FuenteTitulo: Font = preload("res://ui/fuentes/cinzel_titulo.tres")
const FuenteTexto: Font = preload("res://ui/fuentes/AveriaSerifLibre-Regular.ttf")

const C_AMBAR := Color("c8933a")
const C_AMBAR_CLARO := Color("e8b86a")
const C_AMBAR_OSCURO := Color("5a3a0a")
const C_FONDO_MODAL := Color("0c0a06")
const C_HEADER := Color("24190c")
const C_BOTON_SI := Color("6e1212")
const C_BOTON_SI_HOVER := Color("941e1e")
const C_BOTON_NO := Color("1a1510")
const C_BOTON_NO_HOVER := Color("2b231b")
const C_TEXTO := Color("e9e4d8")
const C_TENUE := Color("9e9278")
const C_BORDE_NO := Color("3a2a10")

var jugador: CharacterBody2D = null
var jugador_cerca: bool = false
var entrando: bool = false
var _confirmando: bool = false
var _salio_inicial: bool = false
var _tiempo_escena: float = 0.0
var _aviso_tween: Tween = null

var _modal_capa: CanvasLayer = null
var _lbl_confirmacion: Label = null
var _btn_si: Button = null
var _btn_no: Button = null

@onready var aviso: Label = $Aviso


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	body_entered.connect(_on_entra)
	body_exited.connect(_on_sale)
	aviso.hide()
	_construir_modal_confirmacion()


func _exit_tree() -> void:
	if _confirmando:
		_confirmando = false
		var arbol := get_tree()
		if arbol != null:
			arbol.paused = false


func _physics_process(delta: float) -> void:
	if entrando or _confirmando or get_tree().paused:
		return

	_tiempo_escena += delta

	if jugador == null:
		jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody2D

	# Sincroniza presencia del jugador (tanto por Area2D como por proximidad real a la puerta)
	var cerca_ahora: bool = false
	for body in get_overlapping_bodies():
		if body.is_in_group("jugador"):
			jugador = body as CharacterBody2D
			cerca_ahora = true
			break
	if not cerca_ahora and jugador != null:
		var dx: float = absf(jugador.global_position.x - global_position.x)
		var dy: float = absf(jugador.global_position.y - (global_position.y - 10.0))
		if dx <= 30.0 and dy <= 24.0:
			cerca_ahora = true

	if cerca_ahora != jugador_cerca:
		jugador_cerca = cerca_ahora
		if not jugador_cerca:
			_salio_inicial = true
			if _aviso_tween != null and _aviso_tween.is_running():
				_aviso_tween.kill()
			aviso.hide()

	if jugador != null and not _salio_inicial:
		if jugador.global_position.distance_to(Vector2(127.0, 146.0)) > 9.0:
			_salio_inicial = true

	if jugador_cerca and jugador != null and _tiempo_escena > 0.35:
		if not aviso.visible:
			_mostrar_prompt_entrar()


func _unhandled_input(event: InputEvent) -> void:
	if entrando:
		return

	if _confirmando:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_cerrar_confirmacion()
		elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
			get_viewport().set_input_as_handled()
			if _btn_si != null:
				_btn_si.grab_focus()
		elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
			get_viewport().set_input_as_handled()
			if _btn_no != null:
				_btn_no.grab_focus()
		return

	if get_tree().paused or not jugador_cerca or _tiempo_escena <= 0.35:
		return

	if event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_abrir_confirmacion()


func _on_entra(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador = body as CharacterBody2D
		jugador_cerca = true
		if _tiempo_escena > 0.35:
			_mostrar_prompt_entrar()


func _on_sale(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false
		_salio_inicial = true
		if _aviso_tween != null and _aviso_tween.is_running():
			_aviso_tween.kill()
		aviso.hide()


func _puede_volver() -> bool:
	if Estado.interactuo_en_calle:
		return true
	# Respaldo anti-bloqueo: si no hay ninguna pista nueva alcanzable con los PA actuales, permite volver tras salir de la puerta
	return _salio_inicial and not _hay_pistas_disponibles()


func _hay_pistas_disponibles() -> bool:
	var escena: Node = get_tree().current_scene
	if escena == null:
		return false
	for nodo in escena.get_children():
		if "id" in nodo and nodo is Area2D:
			var area: Area2D = nodo
			var pid: String = str(nodo.get("id"))
			if area.visible and pid != "" and not Estado.tiene_hallazgo(pid):
				var datos: Dictionary = Catalogo.PISTAS.get(pid, {})
				var costo: int = int(datos.get("costo", 1))
				if Estado.tiene_pa(costo):
					return true
	return false


func _mostrar_prompt_entrar() -> void:
	if _aviso_tween != null and _aviso_tween.is_running():
		return
	aviso.text = "[E] Entrar a la cabina"
	aviso.modulate.a = 1.0
	aviso.show()


func _mostrar_aviso_temporal(mensaje: String) -> void:
	if _aviso_tween != null and _aviso_tween.is_running():
		if aviso.text == mensaje:
			return
		_aviso_tween.kill()
	aviso.text = mensaje
	aviso.modulate.a = 1.0
	aviso.show()
	_aviso_tween = create_tween()
	_aviso_tween.tween_interval(1.1)
	_aviso_tween.tween_property(aviso, "modulate:a", 0.0, 0.35)
	_aviso_tween.tween_callback(aviso.hide)


func _construir_modal_confirmacion() -> void:
	_modal_capa = CanvasLayer.new()
	_modal_capa.name = "ConfirmacionCabina"
	_modal_capa.layer = 95
	_modal_capa.process_mode = Node.PROCESS_MODE_ALWAYS
	_modal_capa.visible = false
	add_child(_modal_capa)

	var overlay := ColorRect.new()
	overlay.color = Color(0.02, 0.03, 0.05, 0.74)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_capa.add_child(overlay)

	var modal := Panel.new()
	modal.set_anchors_preset(Control.PRESET_CENTER)
	modal.offset_left = -108
	modal.offset_top = -48
	modal.offset_right = 108
	modal.offset_bottom = 48

	var estilo_modal := StyleBoxFlat.new()
	estilo_modal.bg_color = C_FONDO_MODAL
	estilo_modal.border_color = C_AMBAR
	estilo_modal.set_border_width_all(1)
	estilo_modal.border_width_top = 2
	modal.add_theme_stylebox_override("panel", estilo_modal)
	overlay.add_child(modal)

	var header := ColorRect.new()
	header.color = C_HEADER
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_bottom = 15
	modal.add_child(header)

	var header_lbl := Label.new()
	header_lbl.text = "CABINA DE RADIO"
	header_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	header_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header_lbl.add_theme_font_override("font", FuenteTitulo)
	header_lbl.add_theme_color_override("font_color", C_AMBAR_CLARO)
	header_lbl.add_theme_font_size_override("font_size", 7)
	header.add_child(header_lbl)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_top = 18
	vbox.offset_left = 10
	vbox.offset_right = -10
	vbox.offset_bottom = -8
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 9)
	modal.add_child(vbox)

	_lbl_confirmacion = Label.new()
	_lbl_confirmacion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_confirmacion.add_theme_font_override("font", FuenteTexto)
	_lbl_confirmacion.add_theme_color_override("font_color", C_TEXTO)
	_lbl_confirmacion.add_theme_font_size_override("font_size", 8)
	_lbl_confirmacion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_lbl_confirmacion)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 12)
	vbox.add_child(hbox)

	_btn_si = Button.new()
	_btn_si.text = "Sí, entrar"
	_btn_si.custom_minimum_size = Vector2(68, 18)
	_btn_si.add_theme_color_override("font_color", C_AMBAR_CLARO)
	_btn_si.add_theme_color_override("font_hover_color", Color.WHITE)
	_btn_si.add_theme_color_override("font_focus_color", Color.WHITE)
	_btn_si.add_theme_font_size_override("font_size", 8)
	var estilo_si := StyleBoxFlat.new()
	estilo_si.bg_color = C_BOTON_SI
	estilo_si.border_color = C_AMBAR_OSCURO
	estilo_si.set_border_width_all(1)
	var estilo_si_hover := estilo_si.duplicate() as StyleBoxFlat
	estilo_si_hover.bg_color = C_BOTON_SI_HOVER
	estilo_si_hover.border_color = C_AMBAR_CLARO
	_btn_si.add_theme_stylebox_override("normal", estilo_si)
	_btn_si.add_theme_stylebox_override("hover", estilo_si_hover)
	_btn_si.add_theme_stylebox_override("pressed", estilo_si_hover)
	_btn_si.add_theme_stylebox_override("focus", estilo_si_hover)
	_btn_si.pressed.connect(_on_confirmar_entrada)
	hbox.add_child(_btn_si)

	_btn_no = Button.new()
	_btn_no.text = "Cancelar"
	_btn_no.custom_minimum_size = Vector2(58, 18)
	_btn_no.add_theme_color_override("font_color", C_TENUE)
	_btn_no.add_theme_color_override("font_hover_color", C_TEXTO)
	_btn_no.add_theme_color_override("font_focus_color", C_TEXTO)
	_btn_no.add_theme_font_size_override("font_size", 8)
	var estilo_no := StyleBoxFlat.new()
	estilo_no.bg_color = C_BOTON_NO
	estilo_no.border_color = C_BORDE_NO
	estilo_no.set_border_width_all(1)
	var estilo_no_hover := estilo_no.duplicate() as StyleBoxFlat
	estilo_no_hover.bg_color = C_BOTON_NO_HOVER
	estilo_no_hover.border_color = C_AMBAR
	_btn_no.add_theme_stylebox_override("normal", estilo_no)
	_btn_no.add_theme_stylebox_override("hover", estilo_no_hover)
	_btn_no.add_theme_stylebox_override("pressed", estilo_no_hover)
	_btn_no.add_theme_stylebox_override("focus", estilo_no_hover)
	_btn_no.pressed.connect(_cerrar_confirmacion)
	hbox.add_child(_btn_no)


func _abrir_confirmacion() -> void:
	if _confirmando or entrando:
		return
	_confirmando = true
	if _aviso_tween != null and _aviso_tween.is_running():
		_aviso_tween.kill()
	aviso.hide()

	if Estado.pa == 1:
		_lbl_confirmacion.text = "¿Seguro que quieres entrar a la cabina?\nAún te queda 1 PA y terminará la noche."
	elif Estado.pa > 1:
		_lbl_confirmacion.text = "¿Seguro que quieres entrar a la cabina?\nAún te quedan %d PA y terminará la noche." % Estado.pa
	else:
		_lbl_confirmacion.text = "¿Seguro que quieres entrar a la cabina?\nTerminará la investigación de esta noche."

	get_tree().paused = true
	_modal_capa.show()
	_btn_si.call_deferred("grab_focus")


func _cerrar_confirmacion() -> void:
	if not _confirmando:
		return
	_confirmando = false
	_modal_capa.hide()
	get_tree().paused = false
	if jugador_cerca:
		_mostrar_prompt_entrar()


func _on_confirmar_entrada() -> void:
	if not _confirmando:
		return
	_confirmando = false
	_modal_capa.hide()
	get_tree().paused = false
	_entrar_a_radio()


func _entrar_a_radio() -> void:
	if entrando:
		return
	entrando = true
	if _aviso_tween != null and _aviso_tween.is_running():
		_aviso_tween.kill()
	aviso.hide()

	Estado.reproducir_efecto("puerta", -6.0)

	if jugador != null:
		jugador.velocity = Vector2.ZERO
		jugador.set_physics_process(false)
		var col: CollisionShape2D = jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if col != null:
			col.set_deferred("disabled", true)
		var anim: AnimationPlayer = jugador.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if anim != null and anim.has_animation("up"):
			anim.play("up")

		var t: Tween = create_tween().set_parallel(true)
		t.tween_property(jugador, "global_position", Vector2(127.0, 134.0), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t.tween_property(jugador, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await t.finished

	Estado.terminar_investigacion()
