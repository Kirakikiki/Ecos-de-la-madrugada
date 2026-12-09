
extends CanvasLayer

# Autoload: Transicion
# Fundido a negro con un monólogo opcional del locutor mientras se cambia de escena.

const DURACION := 0.6
const PAUSA_FINAL := 0.4
const VELOCIDAD_TEXTO := 38.0
const LECTURA_BASE := 1.2
const LECTURA_POR_LETRA := 0.03
const TAMANO_TEXTO := 10
const RUTA_FUENTE := "res://ui/fuentes/AveriaSerifLibre-Italic.ttf"
const RUTA_FUENTE_AVISO := "res://ui/fuentes/AveriaSerifLibre-Regular.ttf"

var _rect: ColorRect
var _label: Label
var _aviso: Label
var _ocupado := false
var _saltar := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	_rect = ColorRect.new()
	_rect.color = Color.BLACK
	_rect.modulate.a = 0.0
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_rect)

	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = 28
	_label.offset_top = 0
	_label.offset_right = -28
	_label.offset_bottom = 0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", TAMANO_TEXTO)
	_label.add_theme_color_override("font_color", Color("#E9E4D8"))
	_rect.add_child(_label)

	_aviso = Label.new()
	_aviso.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_aviso.offset_left = 0
	_aviso.offset_top = -16
	_aviso.offset_right = -8
	_aviso.offset_bottom = -4
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_aviso.text = "E  continuar"
	_aviso.add_theme_font_size_override("font_size", 7)
	_aviso.add_theme_color_override("font_color", Color(0.91, 0.89, 0.85, 0.4))
	_aviso.hide()
	_rect.add_child(_aviso)

	# Carga de fuente personalizada si existe.
	if RUTA_FUENTE != "" and ResourceLoader.exists(RUTA_FUENTE):
		var f = load(RUTA_FUENTE)
		_label.add_theme_font_override("font", f)
	if RUTA_FUENTE_AVISO != "" and ResourceLoader.exists(RUTA_FUENTE_AVISO):
		var fa = load(RUTA_FUENTE_AVISO)
		_aviso.add_theme_font_override("font", fa)


func esta_ocupado() -> bool:
	return _ocupado


func _input(event: InputEvent) -> void:
	if _ocupado and (
		event.is_action_pressed("interactuar")
		or event.is_action_pressed("ui_accept")
	):
		_saltar = true


# texto: un String o una lista de líneas del monólogo.
# duracion: tiempo configurable del fundido a negro.
func cambiar_escena(
	ruta: String,
	texto: Variant = "",
	duracion: float = DURACION
) -> void:

	if _ocupado:
		return

	_ocupado = true
	_saltar = false

	var lineas: Array = []

	if texto is Array:
		lineas = texto
	elif texto is String and texto != "":
		lineas = [texto]

	_label.text = ""
	_label.visible_ratio = 1.0
	_aviso.hide()

	_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	# Congela la escena actual durante la transición.
	get_tree().paused = true

	# 1) Fundido a negro.
	var t := create_tween()
	t.tween_property(_rect, "modulate:a", 1.0, maxf(duracion, 0.0))
	await t.finished

	# 2) Monólogo sobre la pantalla negra.
	for linea in lineas:
		await _decir(str(linea))

	_label.text = ""

	# 3) Detiene los efectos de sonido antes del cambio.
	Estado.detener_todos_los_efectos()

	# Descongela el árbol para cambiar la escena.
	get_tree().paused = false

	get_tree().change_scene_to_file(ruta)

	# Espera a que la nueva escena termine de cargarse.
	await get_tree().process_frame
	await get_tree().process_frame

	# Mantiene la pantalla negra un momento.
	await get_tree().create_timer(PAUSA_FINAL).timeout

	# 4) Fundido de vuelta.
	var t2 := create_tween()
	t2.tween_property(_rect, "modulate:a", 0.0, DURACION)
	await t2.finished

	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ocupado = false
	_saltar = false


# ---------------------------------------------------------
# SISTEMA DE MONÓLOGOS
# ---------------------------------------------------------

func _decir(linea: String) -> void:
	_label.text = linea
	_label.visible_ratio = 0.0
	_saltar = false

	# Escritura letra por letra.
	var tween := create_tween()
	tween.tween_property(
		_label,
		"visible_ratio",
		1.0,
		maxf(linea.length() / VELOCIDAD_TEXTO, 0.2)
	)

	# E completa la escritura.
	while tween.is_running():
		if _saltar:
			tween.kill()
			_label.visible_ratio = 1.0
			break

		await get_tree().process_frame

	# Pausa para leer el monólogo.
	_saltar = false
	_aviso.show()

	var espera := LECTURA_BASE + linea.length() * LECTURA_POR_LETRA
	var inicio := Time.get_ticks_msec()

	while (
		(Time.get_ticks_msec() - inicio) / 1000.0 < espera
		and not _saltar
	):
		await get_tree().process_frame

	_saltar = false
	_aviso.hide()
