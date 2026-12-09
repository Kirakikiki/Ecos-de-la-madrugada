extends CanvasLayer

const DialogoCalleUI = preload("res://Personajes/dialogo_calle_ui.gd")
const ESCENAS_SIN_DIARIO: Array[String] = [
	"res://pantalla_inicio.tscn",
	"res://reto.tscn",
	"res://reto_cruce.tscn",
	"res://final_apagon.tscn",
	"res://final_sin_rumbo.tscn",
	"res://final_nino.tscn",
	"res://final_placeholder.tscn",
]

# Lo que se lee al elegir una palabra. Agrega las de cada noche.
const NOTAS = {
	"panes": "Ernesto hornea cuarenta piezas que nadie compra; al amanecer el canasto aparece vacío.",
	"campanas": "Ernesto jura oír campanadas a las seis, aunque las atribuye al viento en la torre.",
	"luz": "Aquella madrugada de las 3:12 el corte dejó a ciegas todas las manzanas de golpe.",
	"gente": "Con el apagón también faltaron vecinos en sus casas, y el pueblo eligió callar.",
	"farolas": "La lámpara número siete, en la calle de las Farolas, fue la primera en caer.",
	"mano": "Gaspar distinguió a alguien parado bajo el poste siete con una mano alzada en lo oscuro.",
	"puerta": "El niño vio filtrarse luz bajo la puerta del encierro justo antes de oír que arrastraban algo pesado.",
	"farola": "El poste siete tiene una muesca fresca de herramienta metálica a media altura.",
	"barro": "Amaneció arcilla rojiza del camino viejo frente al escalón de la panadería.",
	"fotografia": "Rosa conserva una toma previa al apagón donde asoma alguien junto a la casa clausurada.",
	"rendija": "Por entre las tablas el niño vio una estrella torcida tallada y oyó un llavero pesado.",
	"torre": "Un hombre alto se detuvo bajo la farola apagada mirando fijo hacia el reloj de la torre.",
	"casa": "Al fondo del camino viejo queda una casa familiar tapiada donde Marta asegura que no va nadie.",
	"errores": "Marta perdió la calma al defender a su hijo: dice que solo ha cometido errores por miedo.",
}

@onready var grid: GridContainer = %Grid
@onready var hoja: VBoxContainer = %Hoja
@onready var titulo_pista: Label = %TituloPista
@onready var imagen: TextureRect = %Imagen
@onready var texto: Label = %Texto
@onready var anterior: Button = %Anterior
@onready var siguiente: Button = %Siguiente

var seleccionada = ""
var indice = 0

func _ready():
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	anterior.pressed.connect(func(): _pasarHoja(-1))
	siguiente.pressed.connect(func(): _pasarHoja(1))
	Estado.palabra_guardada.connect(func(_p): if visible: actualizar())
	Estado.hallazgo_registrado.connect(func(_i): if visible: actualizar())
	print("Resolución del juego: ", get_viewport().get_visible_rect().size)
	
	await get_tree().process_frame
	print("Resolución: ", get_viewport().get_visible_rect().size)
	print("MarginContainer: ", $Control/MarginContainer.size)
	print("Panel: ", $Control/MarginContainer/Panel.size)
	var contenedor = $Control/MarginContainer

	contenedor.set_anchors_preset(Control.PRESET_TOP_LEFT)
	contenedor.custom_minimum_size = Vector2.ZERO
	contenedor.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	contenedor.position = Vector2(24, 4)
	contenedor.size = Vector2(296, 152)

	await get_tree().process_frame

	print("Tamaño final: ", contenedor.size)
	print("Posición final: ", contenedor.position)
func _input(event):
	if event.is_action_pressed("diario"):
		get_viewport().set_input_as_handled()
		if visible: 
			cerrar()
		else :
			abrir()
	elif visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cerrar()
	elif visible and event.is_action_pressed("hoja_anterior"):
		get_viewport().set_input_as_handled()
		_pasarHoja(-1)
	elif visible and event.is_action_pressed("hoja_siguiente"):
		get_viewport().set_input_as_handled()
		_pasarHoja(1)

func _puede_abrir() -> bool:
	if get_tree().paused:
		return false
	if Transicion.esta_ocupado():
		return false
	if DialogoCalleUI.esta_abierto():
		return false
	var escena: Node = get_tree().current_scene
	if escena == null or escena.scene_file_path in ESCENAS_SIN_DIARIO:
		return false
	return true

func abrir():
	if not _puede_abrir():
		return
	#abrir en la ultima pista encontrada
	indice = maxi(Estado.hallazgos.size() -1, 0)
	actualizar()
	show()
	get_tree().paused = true
	enfocar()

func cerrar():
	hide()
	get_tree().paused = false

func reiniciar() -> void:
	seleccionada = ""
	indice = 0
	hide()
	actualizar()

func enfocar():
	for slot in grid.get_children():
		if slot.has_method("estaVacio") and not slot.estaVacio():
			slot.grab_focus()
			return
	siguiente.grab_focus()

func actualizar():
	_llenarPalabra()
	_mostrarHoja(indice)

func _llenarPalabra():
	var claves : Array = Estado.diario
	var slots = grid.get_children()
	
	if claves.size() > slots.size():
		push_warning("Hay %d palabras y solo %d casillas." % [claves.size(), slots.size()])
	
	for i in slots.size():
		var slot = slots[i]
		if not slot.has_method("llenar"):
			push_warning("Un hijo del Grid no tiene llenar(): " + str(slot.name))
			continue
		if i < claves.size():
			slot.llenar(claves[i])
		else:
			slot.vaciar()



func _mostrarHoja(i : int):
	var total: int = Estado.hallazgos.size()
	if total == 0:
		titulo_pista.text = ""
		imagen.texture = null
		texto.text = "Aún no has examinado ninguna pista."
		anterior.disabled = true
		siguiente.disabled = true
		return
	
	indice = clampi(i, 0, total -1)
	var id = Estado.hallazgos[indice]
	var datos = Catalogo.PISTAS.get(id, {})
	
	titulo_pista.text = datos.get("titulo", "")
	var ruta: String = datos.get("imagen", "")
	imagen.texture = load(ruta) if ruta != "" and ResourceLoader.exists(ruta) else null
	texto.text = datos.get("texto", "")
	
	anterior.disabled = indice == 0
	siguiente.disabled = indice >= total -1

func _pasarHoja(direccion :int):
	var nuevo = indice + direccion
	if nuevo < 0 or nuevo >= Estado.hallazgos.size():
		return
	_mostrarHoja(nuevo)
	hoja.modulate.a = 0.0
	create_tween().tween_property(hoja, "modulate:a", 1.0, 0.2)
