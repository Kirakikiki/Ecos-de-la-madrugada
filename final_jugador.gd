extends Control

signal avanzar

const MENU := "res://pantalla_inicio.tscn"                      # pon la ruta real de tu menú
const RAIZ := "res://imagenes/finales/"
const ESPERA_SIN_TEXTO := 2.5
const C_TEXTO := Color("d4c8a0")
const C_AMBAR := Color("c8933a")
const C_AMBAR_OSCURO := Color("5a3a0a")

# Carpetas y nombres de imagen de cada final.
# "omitir": números que no existen. "ext_alt": números con otra extensión.
const IMAGENES := {
	"ernesto": {
		"carpeta": "Ernesto", "prefijo": "F", "total": 20,
		"ext": "png", "ext_alt": {11: "jpg"}, "omitir": [8],
	},
	"gaspar": {
		"carpeta": "Gaspar", "prefijo": "Fr", "total": 15,
		"ext": "jpg", "ext_alt": {}, "omitir": [],
	},
	"hijo_marta": {
		"carpeta": "Hijo Marta", "prefijo": "Fra", "total": 21,
		"ext": "jpg", "ext_alt": {9: "png", 20: "png"}, "omitir": [],
	},
}

# Texto y diálogo por número de imagen. Las imágenes que no aparezcan aquí
# se muestran ESPERA_SIN_TEXTO segundos y pasan solas.
const EVENTOS := {
	"ernesto": {
		1:  {"texto": "Después de escuchar a Ernesto y relacionar los panes desaparecidos, las huellas de barro y la bolsa, Aurelio decide que él es el responsable."},
		2:  {"texto": "Las autoridades llegan a la panadería."},
		4:  {"texto": "Ernesto no opone resistencia, pero insiste en que no ha hecho nada malo."},
		6:  {"texto": "Antes de que se lo lleven, le explica a Aurelio que dejaba los panes afuera porque sabía que alguien los necesitaba, y que tenía miedo de averiguar qué pasaba."},
		7:  {"texto": "Aurelio ignora sus palabras."},
		9:  {"texto": "Regresa a la emisora, convencido de haber resuelto el caso."},
		11: {"texto": "Esa misma noche, durante la transmisión, el teléfono suena. Es Marta."},
		12: {"dialogo": "ernesto_marta"},
		13: {"texto": "La llamada se corta."},
		14: {"texto": "De repente, tres golpes en la puerta. Al abrir no hay nadie. Solo una bolsa de papel con panes."},
		15: {"texto": "Sobre ella, una nota: «Gracias por señalar al hombre equivocado. Ahora nadie estará buscando al verdadero culpable»."},
		16: {"texto": "Aurelio retrocede lentamente."},
		17: {"texto": "El teléfono comienza a sonar otra vez.", "dialogo": "ernesto_ninio"},
		18: {"texto": "Se escuchan pasos detrás de la cabina."},
		19: {"texto": "La transmisión continúa varios segundos, hasta que se oye un golpe seco y el micrófono cae al suelo."},
		20: {"dialogo": "ernesto_narrador"},
	},
	"gaspar": {
		1:  {"texto": "Aurelio sospecha de Gaspar por sus apariciones junto a la farola número siete y sus conocimientos sobre los apagones."},
		2:  {"texto": "Convencido de que Gaspar usa su trabajo para ocultar sus movimientos, lo vigila en secreto."},
		3:  {"texto": "Aurelio entrega las pruebas a las autoridades."},
		4:  {"texto": "Gaspar es detenido mientras realiza su ronda nocturna."},
		5:  {"dialogo": "gaspar_advertencia"},
		6:  {"texto": "Gaspar se marcha detenido."},
		7:  {"texto": "Aurelio regresa a la emisora. Por primera vez en varias noches, las calles parecen tranquilas."},
		8:  {"texto": "Pero poco después, las luces del pueblo comienzan a apagarse una por una."},
		9:  {"texto": "La emisora queda completamente a oscuras. El teléfono suena.", "dialogo": "gaspar_ninio"},
		10: {"texto": "Aurelio se levanta de su silla y escucha tres golpes."},
		11: {"texto": "Pero esta vez no vienen de la habitación del niño. Vienen de la puerta de la emisora."},
		12: {"dialogo": "gaspar_puerta"},
		13: {"texto": "La transmisión se interrumpe."},
		14: {"texto": "A la mañana siguiente, la emisora aparece abierta. Gaspar es liberado al descubrirse que no tenía relación con las desapariciones. Pero de Aurelio no hay rastro."},
		15: {"texto": "En la última grabación recuperada de la emisora se escucha su voz:", "dialogo": "gaspar_grabacion"},
	},
	"hijo_marta": {
		1:  {"texto": "Todo comenzó la noche en que el hijo de Marta desapareció.", "dialogo": "verdad_desaparicion"},
		2:  {"texto": "Aquella noche tomó algunas pertenencias y una linterna de aceite, y abandonó la casa sin decir a dónde iba. A la mañana siguiente, Marta encontró su habitación vacía."},
		3:  {"texto": "Desesperada, decidió llamar a la emisora de Aurelio."},
		4:  {"texto": "Cerca de la torre, el joven se encontró con un hombre. La discusión terminó con su muerte."},
		5:  {"texto": "Pero un niño lo había visto todo.", "dialogo": "verdad_crimen"},
		6:  {"texto": "En el forcejeo, uno de los zapatos del niño quedó en el barro. La lluvia comenzó a caer y las huellas marcaron el camino."},
		7:  {"texto": "Al pasar junto a la farola número siete, la llama de la linterna dejó una marca oscura en el metal."},
		8:  {"texto": "El joven llevó al niño por el camino viejo hasta la casa vieja."},
		9:  {"texto": "Allí lo encerró en el sótano, detrás de una puerta con una estrella torcida.", "dialogo": "verdad_sotano"},
		10: {"texto": "Cuando empezaba la transmisión y su captor salía a vigilar, el niño llamaba a escondidas.", "dialogo": "verdad_llamadas"},
		12: {"texto": "Después de seis noches, Aurelio comprendió que todo estaba conectado. Todas las pistas apuntaban a la casa vieja.", "dialogo": "verdad_conclusion"},
		13: {"texto": "El teléfono volvió a sonar. Era el niño."},
		14: {"dialogo": "verdad_ultima_llamada"},
		15: {"texto": "Aurelio dejó la emisora y se reunió con los agentes. Juntos se dirigieron a la casa vieja."},
		16: {"texto": "Desde el interior se escucharon tres golpes. Los agentes encontraron la entrada al sótano y comenzaron a descender."},
		17: {"dialogo": "verdad_rescate"},
		18: {"texto": "El hijo de Marta había regresado. Al descubrir la casa rodeada, intentó escapar."},
		19: {"dialogo": "verdad_detencion"},
		20: {"texto": "Marta llegó al lugar. Al ver a su hijo esposado, se quedó inmóvil.", "dialogo": "verdad_amanecer"},
		21: {"texto": "Durante seis noches había escuchado los ecos de un pueblo lleno de secretos. Pero aquella madrugada, por fin, todo quedó en silencio. Y esta vez, el silencio no anunciaba una tragedia. Anunciaba el final."},
	},
}

const FINALES := {
	"ernesto": {
		"titulo": "El precio de una acusación",
		"dialogos": "res://dialogos/final_ernesto.dialogue",
	},
	"gaspar": {
		"titulo": "La última luz",
		"dialogos": "res://dialogos/final_gaspar.dialogue",
	},
	"hijo_marta": {
		"titulo": "La verdad detrás de la oscuridad",
		"dialogos": "res://dialogos/final_verdadero.dialogue",
		"musica": "calma",
	},
}

var _imagen: TextureRect
var _panel: PanelContainer
var _texto: Label
var _titulo: Label
var _fundido: ColorRect
var _esperando := false
var _escribiendo := false
var _tween_texto: Tween
var _aviso: Label
var _puede_volver := false


func _ready() -> void:
	get_tree().paused = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if is_instance_valid(HudPa):
		HudPa.hide()
	if is_instance_valid(Diario):
		Diario.hide()
	_construir_ui()

	var id: String = Estado.acusado
	if not FINALES.has(id):
		push_error("Final: acusado desconocido '%s'" % id)
		_volver_al_menu()
		return

	var datos: Dictionary = FINALES[id]
	Estado.detener_todos_los_efectos()
	if datos.has("musica"):
		Estado.cambiar_musica(datos["musica"])
	else:
		Estado.detener_musica()

	await _reproducir(id)
	await _mostrar_titulo(datos["titulo"])
	await _esperar_volver()
	_volver_al_menu()

func _process(_delta: float) -> void:
	if not _puede_volver:
		return
	if Input.is_physical_key_pressed(KEY_E) \
			or Input.is_key_pressed(KEY_E) \
			or Input.is_action_just_pressed("interactuar") \
			or Input.is_key_pressed(KEY_ENTER) \
			or Input.is_key_pressed(KEY_SPACE):
		_puede_volver = false   # evita emitir dos veces
		avanzar.emit()
# ---------------------------------------------------------
# IMÁGENES
# ---------------------------------------------------------

func _lista_imagenes(id: String) -> Array[Dictionary]:
	var cfg: Dictionary = IMAGENES[id]
	var lista: Array[Dictionary] = []
	for n: int in range(1, int(cfg["total"]) + 1):
		if n in cfg["omitir"]:
			continue
		var ext: String = cfg["ext_alt"].get(n, cfg["ext"])
		var ruta := "%s%s/%s%d.%s" % [RAIZ, cfg["carpeta"], cfg["prefijo"], n, ext]
		lista.append({"n": n, "ruta": ruta})
	return lista


# ---------------------------------------------------------
# UI
# ---------------------------------------------------------

func _construir_ui() -> void:
	var negro := ColorRect.new()
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	negro.color = Color.BLACK
	add_child(negro)

	_imagen = TextureRect.new()
	_imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_imagen)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 8
	_panel.offset_right = -8
	_panel.offset_bottom = -6
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.03, 0.05, 0.85)
	sb.border_color = C_AMBAR_OSCURO
	sb.set_border_width_all(1)
	sb.border_width_top = 2
	sb.set_content_margin_all(4)
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.hide()
	add_child(_panel)

	_texto = Label.new()
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(0, 28)
	_texto.add_theme_color_override("font_color", C_TEXTO)
	_texto.add_theme_font_size_override("font_size", 7)
	_panel.add_child(_texto)

	_titulo = Label.new()
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_titulo.add_theme_color_override("font_color", C_AMBAR)
	_titulo.add_theme_font_size_override("font_size", 14)
	_titulo.modulate.a = 0.0
	_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_titulo)

	_fundido = ColorRect.new()
	_fundido.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fundido.color = Color.BLACK
	_fundido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fundido)
	
	_aviso = Label.new()
	_aviso.text = "Presiona E para volver al inicio"
	_aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_aviso.offset_top = -22
	_aviso.offset_bottom = -6
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aviso.add_theme_color_override("font_color", C_TEXTO)
	_aviso.add_theme_font_size_override("font_size", 8)
	_aviso.modulate.a = 0.0
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_aviso)
	
	# El título y el aviso deben quedar por encima del fundido negro
	move_child(_titulo, -1)
	move_child(_aviso, -1)


# ---------------------------------------------------------
# REPRODUCCIÓN
# ---------------------------------------------------------

func _reproducir(id: String) -> void:
	var ruta_dialogos: String = FINALES[id]["dialogos"]
	var dialogos: Resource = null
	if ResourceLoader.exists(ruta_dialogos):
		dialogos = load(ruta_dialogos)
	else:
		push_warning("Final: no existe %s" % ruta_dialogos)

	var eventos: Dictionary = EVENTOS.get(id, {})

	for img: Dictionary in _lista_imagenes(id):
		await _fundir(1.0, 0.35)

		var ruta: String = img["ruta"]
		if ResourceLoader.exists(ruta):
			_imagen.texture = load(ruta)
		else:
			push_warning("Final: falta la imagen %s" % ruta)
			_imagen.texture = null

		await _fundir(0.0, 0.5)

		var ev: Dictionary = eventos.get(img["n"], {})

		if ev.has("texto"):
			await _mostrar_texto(ev["texto"])
			_panel.hide()

		if ev.has("dialogo") and dialogos != null:
			DialogueManager.show_dialogue_balloon(dialogos, ev["dialogo"])
			await DialogueManager.dialogue_ended

		if ev.is_empty():
			await get_tree().create_timer(ESPERA_SIN_TEXTO).timeout

	await _fundir(1.0, 0.8)


func _mostrar_texto(mensaje: String) -> void:
	_texto.text = mensaje
	_texto.visible_ratio = 0.0
	_panel.show()
	_escribiendo = true
	_tween_texto = create_tween()
	_tween_texto.tween_property(_texto, "visible_ratio", 1.0, mensaje.length() * 0.025)
	_tween_texto.finished.connect(func(): _escribiendo = false)
	_esperando = true
	await avanzar
	_esperando = false


func _fundir(alpha: float, duracion: float) -> void:
	var t := create_tween()
	t.tween_property(_fundido, "color:a", alpha, duracion)
	await t.finished


func _mostrar_titulo(mensaje: String) -> void:
	_titulo.text = mensaje
	var t := create_tween()
	t.tween_property(_titulo, "modulate:a", 1.0, 1.2)
	t.tween_interval(2.0)
	t.tween_property(_titulo, "modulate:a", 0.0, 1.0)
	await t.finished


# ---------------------------------------------------------
# INPUT
# ---------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not _esperando:
		return
	var pulsado := false
	if event is InputEventKey and event.pressed and not event.echo:
		pulsado = event.keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] \
				or event.physical_keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	elif event is InputEventMouseButton:
		pulsado = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not pulsado:
		return
	get_viewport().set_input_as_handled()
	if _escribiendo:
		_tween_texto.kill()
		_texto.visible_ratio = 1.0
		_escribiendo = false
	else:
		avanzar.emit()


func _volver_al_menu() -> void:
	Estado.acusado = ""
	Estado.saltar_intro_menu = true
	get_tree().change_scene_to_file(MENU)
	

func _esperar_volver() -> void:
	var t := create_tween()
	t.tween_property(_aviso, "modulate:a", 1.0, 0.8)
	await t.finished

	var parpadeo := create_tween().set_loops()
	parpadeo.tween_property(_aviso, "modulate:a", 0.35, 0.9)
	parpadeo.tween_property(_aviso, "modulate:a", 1.0, 0.9)

	_puede_volver = true
	await avanzar
	_puede_volver = false
	parpadeo.kill()
