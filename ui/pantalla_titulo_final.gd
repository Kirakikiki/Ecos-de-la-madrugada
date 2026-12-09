class_name PantallaTituloFinal
extends Control

signal volver_al_menu_solicitado

const FuenteTitulo: Font = preload("res://ui/fuentes/cinzel_titulo.tres")
const FuenteCursiva: Font = preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf")

const COLOR_TITULO: Color = Color("e8b86a")
const COLOR_SUBTITULO: Color = Color("9e9278")
const TAMANO_TITULO: int = 11
const TAMANO_SUBTITULO: int = 7
const DURACION_FADE_TITULO: float = 1.1
const DURACION_FADE_SUBTITULO: float = 1.4
const TEXTO_SUBTITULO_DEFECTO: String = "Pulsa [E] para volver al menú"

var _titulo_lbl: Label = null
var _sub_lbl: Label = null
var _tween_entrada: Tween = null
var _listo_para_salir: bool = false
var _confirmado: bool = false


func _ready() -> void:
	_asegurar_ui()
	hide()


func _asegurar_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	if _titulo_lbl == null:
		_titulo_lbl = Label.new()
		_titulo_lbl.name = "TituloLabel"
		_titulo_lbl.set_anchors_preset(Control.PRESET_CENTER)
		_titulo_lbl.offset_left = -150
		_titulo_lbl.offset_right = 150
		_titulo_lbl.offset_top = -18
		_titulo_lbl.offset_bottom = 6
		_titulo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_titulo_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_titulo_lbl.add_theme_font_override("font", FuenteTitulo)
		_titulo_lbl.add_theme_color_override("font_color", COLOR_TITULO)
		_titulo_lbl.add_theme_font_size_override("font_size", TAMANO_TITULO)
		_titulo_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_titulo_lbl.modulate.a = 0.0
		add_child(_titulo_lbl)

	if _sub_lbl == null:
		_sub_lbl = Label.new()
		_sub_lbl.name = "SubtituloLabel"
		_sub_lbl.set_anchors_preset(Control.PRESET_CENTER)
		_sub_lbl.offset_left = -150
		_sub_lbl.offset_right = 150
		_sub_lbl.offset_top = 10
		_sub_lbl.offset_bottom = 28
		_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_sub_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_sub_lbl.add_theme_font_override("font", FuenteCursiva)
		_sub_lbl.add_theme_color_override("font_color", COLOR_SUBTITULO)
		_sub_lbl.add_theme_font_size_override("font_size", TAMANO_SUBTITULO)
		_sub_lbl.text = TEXTO_SUBTITULO_DEFECTO
		_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sub_lbl.modulate.a = 0.0
		add_child(_sub_lbl)


func mostrar_titulo_final(titulo: String, subtitulo: String = TEXTO_SUBTITULO_DEFECTO) -> void:
	_asegurar_ui()
	if _tween_entrada != null and _tween_entrada.is_running():
		_tween_entrada.kill()

	_listo_para_salir = false
	_confirmado = false

	var texto_limpio: String = titulo.strip_edges()
	if texto_limpio == "":
		texto_limpio = "Fin del turno"
	if texto_limpio.begins_with("—") and texto_limpio.ends_with("—"):
		_titulo_lbl.text = texto_limpio
	else:
		_titulo_lbl.text = "— %s —" % texto_limpio

	_sub_lbl.text = subtitulo
	_titulo_lbl.modulate.a = 0.0
	_sub_lbl.modulate.a = 0.0
	show()

	_tween_entrada = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween_entrada.tween_property(_titulo_lbl, "modulate:a", 1.0, DURACION_FADE_TITULO)
	_tween_entrada.tween_property(_sub_lbl, "modulate:a", 1.0, DURACION_FADE_SUBTITULO)
	await _tween_entrada.finished

	_listo_para_salir = true


func esperar_salida() -> void:
	if _confirmado:
		return
	await volver_al_menu_solicitado


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not _listo_para_salir or _confirmado:
		return
	if event.is_action_pressed("interactuar") or event.is_action_pressed("ui_accept"):
		_confirmado = true
		get_viewport().set_input_as_handled()
		volver_al_menu_solicitado.emit()
