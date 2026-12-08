extends Control
# Final malo: "Noche sin nombre" (ruta sin_rumbo)

# ---------- IMÁGENES ----------
const CARPETA = "res://imagenes/noche sin nombre/"
const EXTENSIONES = ["png", "jpg", "jpeg", "webp"]    # prueba cada una hasta encontrar la real

@export var alto_ilustracion = 140       # alto de la zona de la ilustración (el resto es la caja de diálogo)
@export var fundido_entrada = 2.5        # segundos del fade in de imagen1
@export var duracion_cruce = 3.5         # segundos del cruce imagen1 -> imagen2 (3 a 4)
@export var pausa_final = 3.0            # segundos con imagen2 sola, después del último diálogo
@export var filtro_pixelado = false      # actívalo solo si las ilustraciones son pixel art

# ---------- DIÁLOGO ----------
const RUTA_DIALOGO = "res://dialogos/final_sin_rumbo.dialogue"
const TITULO_DIALOGO = "sin_rumbo"

# ---------- MÚSICA (OPCIONAL) ----------
# Sin canción asignada, el final funciona en silencio, sin errores.
# Para agregarla: arrastra tu archivo al campo "Cancion" en el Inspector de esta escena,
# o escribe su ruta en "ruta_cancion", por ejemplo "res://audio/final_malo.mp3".
@export var cancion: AudioStream
@export var ruta_cancion = ""
@export var volumen_db = -8.0            # volumen final de la canción
@export var fade_musica = 3.0            # segundos del fade in de la música

# ---------- CIERRE ----------
# Escena a la que se pasa cuando termina el final (por ejemplo, el menú principal).
# Si lo dejas vacío, se reinicia la partida desde la noche 1.
@export_file("*.tscn") var escena_cierre = "res://pantalla_inicio.tscn"

var _img1: TextureRect
var _img2: TextureRect
var _musica: AudioStreamPlayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Estado.detener_todos_los_efectos()    # evita que suene algo de la noche anterior
	_construir()
	_secuencia()


func _construir() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color.BLACK
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_img1 = _crear_imagen("imagen1")
	_img2 = _crear_imagen("imagen2")    # se crea después, así queda por encima

	_musica = AudioStreamPlayer.new()
	_musica.name = "Musica"
	add_child(_musica)


func _crear_imagen(nombre: String) -> TextureRect:
	var r := TextureRect.new()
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
	for ext in EXTENSIONES:
		var ruta := "%s%s.%s" % [CARPETA, nombre, ext]
		if ResourceLoader.exists(ruta):
			print("Final sin rumbo: cargada ", ruta)
			return load(ruta)
	push_warning("No se encontró '%s' en %s" % [nombre, CARPETA])
	return null


func _secuencia() -> void:
	# Deja terminar el fundido de la transición de escena
	await get_tree().create_timer(1.0).timeout
	_iniciar_musica()

	# PRIMER MOMENTO: imagen1 aparece suavemente
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_img1, "modulate:a", 1.0, fundido_entrada)
	await t.finished
	await get_tree().create_timer(0.8).timeout

	# Diálogos (el cruce de imágenes lo dispara el propio diálogo)
	var recurso = load(RUTA_DIALOGO)
	if recurso == null:
		push_error("No se encontró " + RUTA_DIALOGO)
	else:
		DialogueManager.show_dialogue_balloon(recurso, TITULO_DIALOGO)
		await DialogueManager.dialogue_ended

	# Cierre: imagen2 sola, sin diálogos
	await get_tree().create_timer(pausa_final).timeout
	await _cerrar()


# TERCER MOMENTO: fundido cruzado. Se llama desde el diálogo con "do! cruzar_imagenes()".
func cruzar_imagenes() -> void:
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_img1, "modulate:a", 0.0, duracion_cruce)
	t.tween_property(_img2, "modulate:a", 1.0, duracion_cruce)
	await t.finished


func _iniciar_musica() -> void:
	var audio: AudioStream = cancion
	if audio == null and ruta_cancion != "" and ResourceLoader.exists(ruta_cancion):
		audio = load(ruta_cancion)
	if audio == null:
		return    # sin canción: la escena sigue en silencio
	_musica.stream = audio
	_musica.volume_db = -60.0
	_musica.play()
	create_tween().tween_property(_musica, "volume_db", volumen_db, fade_musica)


func _cerrar() -> void:
	if _musica.playing:
		var t := create_tween()
		t.tween_property(_musica, "volume_db", -60.0, 1.5)
		await t.finished
	Guardado.reiniciar_partida()
	if escena_cierre != "":
		if escena_cierre.ends_with("pantalla_inicio.tscn"):
			Estado.saltar_intro_menu = true
		Transicion.cambiar_escena(escena_cierre)
	else:
		Estado.ir_a_cabina()
