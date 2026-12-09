extends Control
# Final «3:13» (ruta final_apagon)

# ---------- IMÁGENES ----------
const CARPETA = "res://imagenes/reloj/"
const EXTENSIONES = ["png", "jpg", "jpeg", "webp"]    # prueba cada una hasta encontrar la real
const NOMBRES = ["imagen1", "imagen2", "imagen3"]

@export var alto_ilustracion = 140       # alto de la zona de la ilustración (el resto es la caja de diálogo)
@export var fundido_entrada = 2.5        # segundos del fade in de imagen1
@export var cruce_ciudad = 2.8           # segundos del cruce imagen1 -> imagen2 (2,5 a 3)
@export var cruce_torre = 3.5            # segundos del cruce imagen2 -> imagen3 (3 a 4)
@export var pausa_final = 4.0            # segundos con la torre sola, después del último diálogo
@export var filtro_pixelado = false      # actívalo solo si las ilustraciones son pixel art

# ---------- DIÁLOGO ----------
const RUTA_DIALOGO = "res://dialogos/final_apagon.dialogue"
const TITULO_DIALOGO = "apagon"

# ---------- MÚSICA (OPCIONAL) ----------
# Sin canción asignada, el final funciona en silencio, sin errores.
# Para agregarla: arrastra tu archivo al campo "Cancion" en el Inspector de esta escena,
# o escribe su ruta en "ruta_cancion", por ejemplo "res://audio/final_apagon.mp3".
const NOMBRE_MUSICA_DEFECTO: String = "final_alternativo"

@export var cancion: AudioStream
@export_file("*.ogg", "*.mp3", "*.wav") var ruta_cancion: String = "res://audio/musica/final_alternativo.mp3"
@export var volumen_db = -8.0            # volumen final de la canción
@export var fade_musica = 3.0            # segundos del fade in de la música
@export var fade_salida_musica: float = 1.5  # segundos del fade out al cerrar

const ID_FINAL: String = "final_apagon"
const TITULO_RESPALDO: String = "3:13"
const PantallaTituloFinalScene: PackedScene = preload("res://ui/pantalla_titulo_final.tscn")

# ---------- CIERRE ----------
# Escena a la que se pasa cuando termina el final (por ejemplo, el menú principal).
# Si lo dejas vacío, se reinicia la partida desde la noche 1.
@export var fade_a_negro: float = 1.5
# Si queda vacío, usa automáticamente el título definido en Estado.FINALES_ALT.
@export var titulo_final: String = ""
@export_file("*.tscn") var escena_cierre = "res://pantalla_inicio.tscn"

var _imgs: Array[TextureRect] = []
var _musica: AudioStreamPlayer
var _pantalla_titulo: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Estado.detener_musica()
	Estado.detener_todos_los_efectos()    # evita que suene algo de la noche anterior
	_construir()
	_secuencia()


func _construir() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color.BLACK
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Se crean en orden: imagen3 queda encima de imagen2, y esta encima de imagen1
	for nombre in NOMBRES:
		_imgs.append(_crear_imagen(nombre))

	_pantalla_titulo = PantallaTituloFinalScene.instantiate() as Control
	add_child(_pantalla_titulo)

	_musica = AudioStreamPlayer.new()
	_musica.name = "Musica"
	add_child(_musica)


func _crear_imagen(nombre: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _cargar_imagen(nombre)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED    # conserva las proporciones, sin deformar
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
			print("Final 3:13: cargada ", ruta)
			return load(ruta)
	push_warning("No se encontró '%s' en %s" % [nombre, CARPETA])
	return null


func _secuencia() -> void:
	# Deja terminar el fundido de la transición de escena
	await get_tree().create_timer(1.0).timeout
	_iniciar_musica()

	# PRIMER MOMENTO: imagen1 (el cuaderno) aparece suavemente
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_imgs[0], "modulate:a", 1.0, fundido_entrada)
	await t.finished
	await get_tree().create_timer(0.8).timeout

	# Diálogos (los cruces los dispara el propio diálogo)
	var recurso = load(RUTA_DIALOGO)
	if recurso == null:
		push_error("No se encontró " + RUTA_DIALOGO)
	else:
		DialogueManager.show_dialogue_balloon(recurso, TITULO_DIALOGO)
		await DialogueManager.dialogue_ended

	# CUARTO MOMENTO: la torre sola, fundido a negro, título final y espera de [E]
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


# SEGUNDO MOMENTO: cuaderno -> ciudad. Se llama desde el diálogo con "do! cruzar_a_ciudad()".
func cruzar_a_ciudad() -> void:
	await _cruzar(0, 1, cruce_ciudad)


# TERCER MOMENTO: ciudad -> torre. Se llama desde el diálogo con "do! cruzar_a_torre()".
func cruzar_a_torre() -> void:
	await _cruzar(1, 2, cruce_torre)


# Fundido cruzado: la imagen "desde" pierde opacidad mientras "hasta" gana opacidad,
# a la vez, con curva ease in-out (arranca y termina despacio, sin cortes).
func _cruzar(desde: int, hasta: int, duracion: float) -> void:
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_imgs[desde], "modulate:a", 0.0, duracion)
	t.tween_property(_imgs[hasta], "modulate:a", 1.0, duracion)
	await t.finished


func _iniciar_musica() -> void:
	var audio: AudioStream = Estado.resolver_musica_final(cancion, ruta_cancion, NOMBRE_MUSICA_DEFECTO)
	if audio == null:
		return    # sin canción: la escena sigue en silencio
	_musica.stream = audio
	_musica.volume_db = -60.0
	_musica.play()
	create_tween().tween_property(_musica, "volume_db", volumen_db, fade_musica)


func _cerrar() -> void:
	if _musica.playing:
		var t := create_tween()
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
