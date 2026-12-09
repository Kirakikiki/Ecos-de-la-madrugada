extends Control
# Final «Primera luz» (activado al encontrar al niño en la casa abandonada)

# ---------- IMÁGENES ----------
const CARPETA: String = "res://imagenes/casanino/"
const EXTENSIONES: Array[String] = ["png", "jpg", "jpeg", "webp"]
const NOMBRES_IMAGENES: Array[String] = [
	"foto1",
	"foto2",
	"foto3",
	"foto4",
	"foto5",
	"foto6",
	"foto7",
]

@export var alto_ilustracion: int = 140       # alto de la zona de la ilustración (el resto es la caja de diálogo)
@export var fundido_entrada: float = 2.5        # segundos del fade in de foto1
@export var duracion_cruce: float = 2.0         # segundos del fundido cruzado al avanzar imagen
@export var pausa_final: float = 4.0            # segundos con la última imagen sola, tras el diálogo
@export var filtro_pixelado: bool = false       # actívalo solo si las ilustraciones son pixel art

# ---------- DIÁLOGO ----------
const RUTA_DIALOGO: String = "res://dialogos/final_nino.dialogue"
const TITULO_DIALOGO: String = "nino"

# ---------- MÚSICA (OPCIONAL) ----------
const NOMBRE_MUSICA_DEFECTO: String = "final_nino"

@export var cancion: AudioStream = null
@export_file("*.ogg", "*.mp3", "*.wav") var ruta_cancion: String = "res://audio/musica/final_nino.mp3"
@export var volumen_db: float = -8.0            # volumen final de la canción
@export var fade_musica: float = 3.0            # segundos del fade in de la música
@export var fade_salida_musica: float = 1.5     # segundos del fade out al cerrar

const ID_FINAL: String = "final_nino"
const TITULO_RESPALDO: String = "Primera luz"
const PantallaTituloFinalScene: PackedScene = preload("res://ui/pantalla_titulo_final.tscn")

# ---------- CIERRE ----------
@export var fade_a_negro: float = 1.5
# Si queda vacío, usa automáticamente el título definido en Estado.FINALES_ALT.
@export var titulo_final: String = ""
@export_file("*.tscn") var escena_cierre: String = "res://pantalla_inicio.tscn"

var _imgs: Array[TextureRect] = []
var _indice_imagen: int = 0
var _musica: AudioStreamPlayer = null
var _pantalla_titulo: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Estado.detener_musica()
	Estado.detener_todos_los_efectos()
	_construir()
	_secuencia()


func _construir() -> void:
	var fondo: ColorRect = ColorRect.new()
	fondo.color = Color.BLACK
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	for nombre: String in NOMBRES_IMAGENES:
		_imgs.append(_crear_imagen(nombre))

	_pantalla_titulo = PantallaTituloFinalScene.instantiate() as Control
	add_child(_pantalla_titulo)

	_musica = AudioStreamPlayer.new()
	_musica.name = "Musica"
	add_child(_musica)


func _crear_imagen(nombre: String) -> TextureRect:
	var r: TextureRect = TextureRect.new()
	r.texture = _cargar_imagen(nombre)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if filtro_pixelado else CanvasItem.TEXTURE_FILTER_LINEAR
	r.modulate.a = 0.0
	add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	r.offset_bottom = alto_ilustracion
	return r


func _cargar_imagen(nombre: String) -> Texture2D:
	for ext: String in EXTENSIONES:
		var ruta: String = "%s%s.%s" % [CARPETA, nombre, ext]
		if ResourceLoader.exists(ruta):
			print("Final Primera luz: cargada ", ruta)
			return load(ruta) as Texture2D
	push_warning("No se encontró '%s' en %s" % [nombre, CARPETA])
	return null


func _secuencia() -> void:
	# Deja terminar el fundido de la transición de escena
	await get_tree().create_timer(1.0).timeout
	_iniciar_musica()

	# Imagen 1 aparece suavemente
	if not _imgs.is_empty():
		var t: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(_imgs[0], "modulate:a", 1.0, fundido_entrada)
		await t.finished
	await get_tree().create_timer(0.8).timeout

	# Diálogos (los cambios de imagen se disparan con "do! avanzar_imagen()")
	var recurso: DialogueResource = load(RUTA_DIALOGO) as DialogueResource
	if recurso == null:
		push_error("No se encontró " + RUTA_DIALOGO)
	else:
		DialogueManager.show_dialogue_balloon(recurso, TITULO_DIALOGO)
		while is_inside_tree():
			var fin: DialogueResource = await DialogueManager.dialogue_ended
			if fin == recurso:
				break

	# Pausa final con la última imagen sola, fundido a negro, título final y espera de [E]
	await get_tree().create_timer(pausa_final).timeout
	await _fundir_imagenes_a_negro()
	await _pantalla_titulo.mostrar_titulo_final(_resolver_titulo_final())
	await _pantalla_titulo.esperar_salida()
	await _cerrar()


func _resolver_titulo_final() -> String:
	var personalizado: String = titulo_final.strip_edges()
	if personalizado != "":
		return personalizado
	return Estado.obtener_titulo_final(ID_FINAL, TITULO_RESPALDO)


func _fundir_imagenes_a_negro() -> void:
	var visibles: Array[TextureRect] = []
	for img: TextureRect in _imgs:
		if img.modulate.a > 0.0:
			visibles.append(img)
	if visibles.is_empty():
		return
	if fade_a_negro <= 0.0:
		for img: TextureRect in visibles:
			img.modulate.a = 0.0
		return
	var t_negro: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for img: TextureRect in visibles:
		t_negro.tween_property(img, "modulate:a", 0.0, fade_a_negro)
	await t_negro.finished


# Fundido cruzado a la siguiente ilustración. Se llama desde el diálogo con "do! avanzar_imagen()".
func avanzar_imagen() -> void:
	var siguiente: int = _indice_imagen + 1
	if siguiente >= _imgs.size():
		return
	var actual: TextureRect = _imgs[_indice_imagen]
	var prox: TextureRect = _imgs[siguiente]
	_indice_imagen = siguiente
	var t: Tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(actual, "modulate:a", 0.0, duracion_cruce)
	t.tween_property(prox, "modulate:a", 1.0, duracion_cruce)
	await t.finished


func _iniciar_musica() -> void:
	var audio: AudioStream = Estado.resolver_musica_final(cancion, ruta_cancion, NOMBRE_MUSICA_DEFECTO)
	if audio == null:
		return
	_musica.stream = audio
	_musica.volume_db = -60.0
	_musica.play()
	create_tween().tween_property(_musica, "volume_db", volumen_db, fade_musica)


func _cerrar() -> void:
	if _musica != null and _musica.playing:
		var t: Tween = create_tween()
		t.tween_property(_musica, "volume_db", -60.0, fade_salida_musica)
		await t.finished
		_musica.stop()
	Guardado.reiniciar_partida()
	Estado.detener_musica()
	Estado.detener_todos_los_efectos()
	if escena_cierre != "":
		if escena_cierre.ends_with("pantalla_inicio.tscn"):
			Estado.saltar_intro_menu = true
		Transicion.cambiar_escena(escena_cierre)
	else:
		Estado.ir_a_cabina()
