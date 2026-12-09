extends CanvasLayer

@export var fuente: Font          # opcional: arrastra aquí tu fuente pixelada
@export var tamano_fuente = 8
@export var escenas_visibles: Array[String] = [
	"res://calle.tscn",
	"res://calle_iglesia.tscn",
	"res://iglesia_interior.tscn",
	"res://parque_interior.tscn",
]
#@export var escenas_visibles: Array[String] = ["res://calle.tscn", "res://lugar_panaderia.tscn"]

const FuentePA: Font = preload("res://ui/fuentes/cinzel_titulo.tres")
const ENCENDIDO = Color("#FFC15E")
const NUCLEO = Color("#FFF4D6")
const APAGADO = Color("#3A3D48")
const BORDE_APAGADO = Color("#565A68")
const PANEL = Color(0.10, 0.125, 0.21, 0.88)
const BORDE_PANEL = Color(0.91, 0.89, 0.85, 0.35)
const TEXTO = Color("#E9E4D8")

const MARGEN = 6
const RADIO = 4
const SEPARACION = 14
const ALTO = 18

var total = 3
var brillo: Array[float] = []
var chispa: Array[float] = []
var onda: Array[float] = []
var encendido: Array[bool] = []
var lienzo: Control
var tiempo = 0.0

func _ready():
	layer = 90    # sobre el visor (80), bajo el diario (110)
	process_mode = Node.PROCESS_MODE_ALWAYS
	total = Estado.PA_MAXIMO
	for i in total:
		brillo.append(1.0)
		chispa.append(0.0)
		onda.append(0.0)
		encendido.append(true)

	lienzo = Control.new()
	lienzo.set_anchors_preset(Control.PRESET_FULL_RECT)
	lienzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lienzo.draw.connect(_dibujar)
	lienzo.resized.connect(lienzo.queue_redraw)
	add_child(lienzo)

	Estado.pa_cambio.connect(_on_pa)
	_on_pa(Estado.pa, false)

func _process(delta):
	tiempo += delta
	var escena = get_tree().current_scene
	var debe_verse = escena != null and escena.scene_file_path in escenas_visibles
	if visible != debe_verse:
		visible = debe_verse
	if visible:
		lienzo.queue_redraw()


func _on_pa(valor: int, animar: bool = true):
	var retraso = 0.0
	for i in total:
		var debe = i < valor
		if debe == encendido[i]:
			continue
		encendido[i] = debe
		if not animar:
			brillo[i] = 1.0 if debe else 0.0
			continue
		if debe:
			_encender(i, retraso)
		else:
			_apagar(i, retraso)
		retraso += 0.12

func _apagar(i, retraso):
	var t = create_tween().set_parallel(true)
	t.tween_method(func(v): chispa[i] = v, 1.0, 0.0, 0.4).set_delay(retraso)
	t.tween_method(func(v): onda[i] = v, 0.0, 1.0, 0.55).set_delay(retraso)
	t.tween_method(func(v): brillo[i] = v, brillo[i], 0.0, 0.5).set_delay(retraso + 0.05)

func _encender(i, retraso):
	var t = create_tween().set_parallel(true)
	t.tween_method(func(v): brillo[i] = v, brillo[i], 1.0, 0.45).set_delay(retraso)
	t.tween_method(func(v): chispa[i] = v, 0.6, 0.0, 0.45).set_delay(retraso)

func _dibujar():
	var fnt = fuente if fuente else FuentePA
	var ancho = 26 + (total - 1) * SEPARACION + 14
	var origen = Vector2(MARGEN, lienzo.size.y - ALTO - MARGEN).floor()

	# Panel
	lienzo.draw_rect(Rect2(origen, Vector2(ancho, ALTO)), PANEL)
	lienzo.draw_rect(Rect2(origen, Vector2(ancho, ALTO)), BORDE_PANEL, false, 1.0)
	lienzo.draw_string(fnt, origen + Vector2(6, 12), "PA", HORIZONTAL_ALIGNMENT_LEFT, -1, tamano_fuente, TEXTO)

	# Bolitas
	for i in total:
		var c = (origen + Vector2(26 + i * SEPARACION, ALTO / 2.0)).floor()
		var respira = 0.88 + 0.12 * sin(tiempo * 2.5 + i * 1.3)
		var b = brillo[i] * (respira if encendido[i] else 1.0)

		# Halo de luz
		if b > 0.01:
			lienzo.draw_circle(c, RADIO + 5, Color(ENCENDIDO, 0.07 * b))
			lienzo.draw_circle(c, RADIO + 3, Color(ENCENDIDO, 0.14 * b))
			lienzo.draw_circle(c, RADIO + 1.5, Color(ENCENDIDO, 0.25 * b))

		# Cuerpo y borde: ámbar si está encendida, gris oscuro si está apagada
		lienzo.draw_circle(c, RADIO, APAGADO.lerp(ENCENDIDO, b))
		lienzo.draw_arc(c, RADIO, 0, TAU, 20, BORDE_APAGADO.lerp(NUCLEO, brillo[i]), 1.0)

		# Punto de luz interior
		if b > 0.01:
			lienzo.draw_circle(c + Vector2(-1, -1), 1.3, Color(NUCLEO, b))

		# Efecto al apagarse: destello blanco y onda que se expande
		if chispa[i] > 0.0:
			lienzo.draw_circle(c, RADIO + 1, Color(1, 1, 1, chispa[i]))
		if onda[i] > 0.0 and onda[i] < 1.0:
			lienzo.draw_arc(c, RADIO + onda[i] * 9.0, 0, TAU, 28, Color(NUCLEO, (1.0 - onda[i]) * 0.9), 1.0)
