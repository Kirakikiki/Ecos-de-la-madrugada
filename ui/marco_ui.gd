@tool
extends PanelContainer
class_name MarcoUI

const RUTA_TEXTURA := "res://imagenes/menu/marco_guardado.png"
const REGION_OPACA := Rect2i(31, 74, 1018, 456)
const FACTOR_REDUCCION: int = 4

const COLOR_FONDO_SEL := Color("d2d6de")
const COLOR_BORDE_SEL := Color("f5f7fa")
const COLOR_TEXTO_SEL := Color("141822")
const COLOR_FONDO_NORM := Color(0.06, 0.08, 0.12, 0.88)
const COLOR_BORDE_NORM := Color("3b4252")
const COLOR_TEXTO_NORM := Color("e8e2d5")
const COLOR_TEXTO_VACIO := Color("7d8596")
const COLOR_TITULO := Color("c8933a")
const COLOR_AVISO_OK := Color("e8d8b0")
const COLOR_AVISO_ALERTA := Color("d49a6a")

@export var padding_izq: int = 16:
	set(value):
		padding_izq = value
		_actualizar_padding()

@export var padding_arr: int = 13:
	set(value):
		padding_arr = value
		_actualizar_padding()

@export var padding_der: int = 16:
	set(value):
		padding_der = value
		_actualizar_padding()

@export var padding_abj: int = 14:
	set(value):
		padding_abj = value
		_actualizar_padding()

static var _textura_cache: Texture2D = null

@onready var fondo: NinePatchRect = $Fondo
@onready var contenido: MarginContainer = $Contenido


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var estilo_vacio := StyleBoxEmpty.new()
	add_theme_stylebox_override("panel", estilo_vacio)
	theme = preload("res://ui/tema_ui.tres")

	if is_instance_valid(fondo):
		fondo.texture = _obtener_textura_9slice()
		fondo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fondo.patch_margin_left = 10
		fondo.patch_margin_top = 8
		fondo.patch_margin_right = 10
		fondo.patch_margin_bottom = 9
		fondo.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
		fondo.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE

	_actualizar_padding()
	call_deferred("ajustar_centro")


func obtener_contenedor() -> MarginContainer:
	return contenido


func ajustar_centro() -> void:
	if not is_inside_tree():
		return
	reset_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)


func _actualizar_padding() -> void:
	if not is_instance_valid(contenido):
		return
	contenido.add_theme_constant_override("margin_left", padding_izq)
	contenido.add_theme_constant_override("margin_top", padding_arr)
	contenido.add_theme_constant_override("margin_right", padding_der)
	contenido.add_theme_constant_override("margin_bottom", padding_abj)


static func _obtener_textura_9slice() -> Texture2D:
	if _textura_cache != null:
		return _textura_cache

	var original: Texture2D = load(RUTA_TEXTURA)
	if original == null:
		return null

	var img_orig: Image = original.get_image()
	if img_orig == null or img_orig.is_empty():
		_textura_cache = original
		return _textura_cache

	var region_valida: Rect2i = REGION_OPACA.intersection(Rect2i(Vector2i.ZERO, img_orig.get_size()))
	var recortada: Image = img_orig.get_region(region_valida)
	var ancho_dest: int = maxi(recortada.get_width() / FACTOR_REDUCCION, 24)
	var alto_dest: int = maxi(recortada.get_height() / FACTOR_REDUCCION, 20)
	recortada.resize(ancho_dest, alto_dest, Image.INTERPOLATE_NEAREST)

	_textura_cache = ImageTexture.create_from_image(recortada)
	return _textura_cache


static func aplicar_estilo_boton(btn: Button, seleccionado: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.set_border_width_all(1)
	if seleccionado:
		sb.bg_color = COLOR_FONDO_SEL
		sb.border_color = COLOR_BORDE_SEL
		btn.add_theme_color_override("font_color", COLOR_TEXTO_SEL)
		btn.add_theme_color_override("font_hover_color", COLOR_TEXTO_SEL)
		btn.add_theme_color_override("font_pressed_color", COLOR_TEXTO_SEL)
	else:
		sb.bg_color = COLOR_FONDO_NORM
		sb.border_color = COLOR_BORDE_NORM
		btn.add_theme_color_override("font_color", COLOR_TEXTO_NORM)
		btn.add_theme_color_override("font_hover_color", COLOR_TEXTO_NORM)
		btn.add_theme_color_override("font_pressed_color", COLOR_TEXTO_NORM)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
