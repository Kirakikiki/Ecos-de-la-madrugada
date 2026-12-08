extends Node2D

signal contestado
signal pensamiento_avanzado
signal caminata_ventana_terminada

const PENSAMIENTOS_NOCHE := {
	1: "Demasiadas voces rondando la misma calle… Voy a salir un rato antes de que aclare.",
	2: "Ese muchacho no se está inventando el frío que tiene. Algo real suena detrás de esa puerta.",
	3: "Barro fresco, fotos viejas y una casa donde según Marta no va nadie. Alguien me está mintiendo.",
	4: "Un llavero pesado y una estrella mal tallada. Si miro bien allá afuera, eso tiene dueño.",
	5: "Nadie guarda tantos secretos gratis. Me queda una última vuelta antes de que amanezca.",
	6: "Se acabó el turno. Con lo que tengo en esta libreta me toca señalar a alguien.",
}

const VELOCIDAD_VENTANA := 54.0
const VELOCIDAD_ENTRADA_VENTANA := 68.0
const PASO_FRAME_DERECHA = 0.09
const PASO_FRAME_IZQUIERDA = 0.128
const HFRAMES = 3
const VFRAMES = 3
const TOTAL_FRAMES = 9

const TEX_LOCUTOR_DERECHA = preload("res://Personajes/Sprits/Aurelio/right.png")
const TEX_LOCUTOR_IZQUIERDA = preload("res://Personajes/Sprits/Aurelio/left.png")

var esperando: bool = false
var timbrando: bool = false
var mostrando_pensamiento: bool = false
var caminando_ventana: bool = false

var _direccion_ventana: int = 1
var _tiempo_paso_ventana: float = 0.0

var tutorial = load("res://dialogos/tutorial.dialogue")
var murmullos = load("res://dialogos/murmullos.dialogue")


func _ready() -> void:
	var viene_de_calle: bool = Estado.regresando_de_calle
	Estado.regresando_de_calle = false
	Guardado.tomar_instantanea()

	$Interfaz/NubePensamiento.hide()
	$LocutorVentana.hide()

	$Interfaz/BotonContestar.pressed.connect(contestar)
	$Interfaz/BotonContestar.hide()

	if ResourceLoader.exists("res://audio/timbre_radio.wav"):
		$Timbre.stream = load("res://audio/timbre_radio.wav")
	else:
		$Timbre.stream = load("res://audio/sonido_llamada.mp3")
	$Timbre.volume_db = -3.5
	$Timbre.finished.connect(func() -> void:
		if timbrando:
			$Timbre.play()
	)

	Estado.estatica_cambio.connect(_on_estatica)
	Estado.llamada_cortada.connect(_on_llamada_cortada)

	if viene_de_calle:
		apagar_on_air()
		_secuencia_regreso_cabina()
	else:
		encender_on_air()
		Estado.cambiar_musica("calma")
		transmitir()


# ---------------------------------------------------------
# REGRESO DESDE LA CALLE
# ---------------------------------------------------------

func _secuencia_regreso_cabina() -> void:
	await get_tree().create_timer(0.55).timeout

	iniciar_entrada_ventana()

	await caminata_ventana_terminada

	Estado.detener_efecto("pasos")

	await get_tree().create_timer(0.2).timeout

	Estado.reproducir_efecto("puerta", -11.0)

	await get_tree().create_timer(0.35).timeout

	encender_on_air()
	Estado.cambiar_musica("calma")

	await get_tree().create_timer(0.4).timeout

	transmitir()


# ---------------------------------------------------------
# MOVIMIENTO DEL LOCUTOR EN LA VENTANA
# ---------------------------------------------------------

func _preparar_locutor(textura: Texture2D, pos: Vector2) -> Sprite2D:
	var locutor: Sprite2D = $LocutorVentana
	locutor.texture = textura
	locutor.hframes = HFRAMES
	locutor.vframes = VFRAMES
	locutor.frame = 0
	locutor.position = pos
	_tiempo_paso_ventana = 0.0
	locutor.show()
	caminando_ventana = true
	Estado.reproducir_efecto("pasos", -11.0)
	return locutor


func _process(delta: float) -> void:
	if not caminando_ventana:
		return

	var locutor: Sprite2D = $LocutorVentana
	var derecha = _direccion_ventana > 0

	var velocidad: float = VELOCIDAD_VENTANA if derecha else VELOCIDAD_ENTRADA_VENTANA
	var paso: float = PASO_FRAME_DERECHA if derecha else PASO_FRAME_IZQUIERDA

	locutor.position.x += float(_direccion_ventana) * velocidad * delta

	_tiempo_paso_ventana += delta

	if _tiempo_paso_ventana >= paso:
		_tiempo_paso_ventana -= paso
		locutor.frame = (locutor.frame + 1) % TOTAL_FRAMES

	if (
		(derecha and locutor.position.x >= 268.0)
		or (not derecha and locutor.position.x <= 77.5)
	):
		caminando_ventana = false
		locutor.hide()
		Estado.detener_efecto("pasos")
		caminata_ventana_terminada.emit()


# ---------------------------------------------------------
# AVANZAR PENSAMIENTO DEL LOCUTOR
# ---------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not mostrando_pensamiento or get_tree().paused:
		return

	var avanzar: bool = false

	if event is InputEventKey:
		var ev_key: InputEventKey = event

		if ev_key.pressed and not ev_key.echo:
			var k: int = ev_key.keycode
			var pk: int = ev_key.physical_keycode

			avanzar = (
				k == KEY_E
				or pk == KEY_E
				or k == KEY_ENTER
				or k == KEY_KP_ENTER
				or k == KEY_SPACE
				or pk == KEY_SPACE
			)

	elif event is InputEventMouseButton:
		var ev_mouse: InputEventMouseButton = event

		avanzar = (
			ev_mouse.pressed
			and ev_mouse.button_index == MOUSE_BUTTON_LEFT
		)

	if avanzar:
		get_viewport().set_input_as_handled()
		pensamiento_avanzado.emit()


# ---------------------------------------------------------
# RESPONDER LLAMADAS
# ---------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if esperando and event.is_action_pressed("interactuar"):
		contestar()


func contestar() -> void:
	if not esperando:
		return

	esperando = false
	timbrando = false

	$Interfaz/BotonContestar.hide()
	$Timbre.stop()

	Estado.iniciar_linea_telefonica()
	contestado.emit()


func esperar_llamada() -> void:
	timbrando = true
	$Timbre.play()

	if not Estado.tutorial_visto:
		Estado.tutorial_visto = true

		await get_tree().create_timer(1.5).timeout

		DialogueManager.show_dialogue_balloon(
			tutorial,
			"primer_timbre"
		)

		await DialogueManager.dialogue_ended

	esperando = true
	$Interfaz/BotonContestar.show()

	await contestado


# ---------------------------------------------------------
# MURMULLOS
# ---------------------------------------------------------

func murmullo() -> void:
	if randf() < 0.5:
		var titulos = [
			"murmullo_1",
			"murmullo_2",
			"murmullo_3"
		]

		DialogueManager.show_dialogue_balloon(
			murmullos,
			titulos.pick_random()
		)

		await DialogueManager.dialogue_ended

	await get_tree().create_timer(2.0).timeout


# ---------------------------------------------------------
# TRANSMISIÓN DE LLAMADAS
# ---------------------------------------------------------

func transmitir() -> void:
	var recurso = load(
		"res://dialogos/noche_%d.dialogue" % Estado.noche
	)

	if recurso == null:
		push_error(
			"No se pudo cargar el diálogo de la noche %d" % Estado.noche
		)
		return

	if not Estado.ORDEN.has(Estado.noche):
		push_error(
			"No existe un orden de llamadas para la noche %d" % Estado.noche
		)
		return

	for oyente in Estado.ORDEN[Estado.noche]:
		await murmullo()
		await esperar_llamada()

		DialogueManager.show_dialogue_balloon(
			recurso,
			"llamada_" + oyente
		)

		await DialogueManager.dialogue_ended
		Estado.cerrar_linea_telefonica()

	await terminar_noche()


# ---------------------------------------------------------
# INDICADOR ON AIR
# ---------------------------------------------------------

func encender_on_air() -> void:
	$Aviso.modulate = Color.WHITE
	$Aviso.play("Aviso")
	$LedRojo1.encender()


func apagar_on_air() -> void:
	$Aviso.stop()
	$Aviso.frame = 0
	$Aviso.modulate = Color(0.55, 0.75, 0.75, 1.0)
	$LedRojo1.apagar()


# ---------------------------------------------------------
# PENSAMIENTO DEL LOCUTOR
# ---------------------------------------------------------

func mostrar_pensamiento_noche() -> void:
	var mensaje: String = PENSAMIENTOS_NOCHE.get(
		Estado.noche,
		""
	)

	if mensaje == "":
		await get_tree().create_timer(0.5).timeout
		return

	var nube: Control = $Interfaz/NubePensamiento
	var etiqueta: Label = $Interfaz/NubePensamiento/Texto

	etiqueta.text = mensaje

	nube.modulate.a = 0.0
	nube.scale = Vector2(0.88, 0.88)
	nube.show()

	var t := create_tween().set_parallel(true)

	t.tween_property(
		nube,
		"modulate:a",
		1.0,
		0.3
	)

	t.tween_property(
		nube,
		"scale",
		Vector2.ONE,
		0.3
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await t.finished

	await get_tree().create_timer(0.3).timeout

	mostrando_pensamiento = true

	await pensamiento_avanzado

	mostrando_pensamiento = false

	var t_salida := create_tween()

	t_salida.tween_property(
		nube,
		"modulate:a",
		0.0,
		0.9
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	t_salida.tween_callback(nube.hide)


# ---------------------------------------------------------
# CAMINATA DEL LOCUTOR
# ---------------------------------------------------------

func iniciar_caminata_ventana() -> void:
	_direccion_ventana = 1
	_preparar_locutor(TEX_LOCUTOR_DERECHA, Vector2(77.5, 53.6))


func iniciar_entrada_ventana() -> void:
	_direccion_ventana = -1
	_preparar_locutor(TEX_LOCUTOR_IZQUIERDA, Vector2(262.0, 53.6))


# ---------------------------------------------------------
# FINALIZAR NOCHE
# ---------------------------------------------------------

func terminar_noche() -> void:
	apagar_on_air()

	timbrando = false
	Estado.cerrar_linea_telefonica(false)
	Estado.detener_efecto("estatica")

	$Timbre.stop()
	if Estado.musica_actual not in Estado.MUSICAS_CONTINUAS:
		Estado.detener_musica()

	Estado.reproducir_efecto("apagado", -8.0)

	await mostrar_pensamiento_noche()

	if Estado.noche >= 6:
		await get_tree().create_timer(0.9).timeout
		Estado.ir_a_final()
	else:
		iniciar_caminata_ventana()
		await caminata_ventana_terminada
		await get_tree().create_timer(0.3).timeout
		Estado.ir_a_exploracion(1.6)


# ---------------------------------------------------------
# EVENTOS DE AUDIO
# ---------------------------------------------------------

func _on_estatica(intensidad: float) -> void:
	Estado.reproducir_efecto("estatica", intensidad)


func _on_llamada_cortada() -> void:
	timbrando = false
	$Timbre.stop()
	Estado.cerrar_linea_telefonica(false)
	Estado.detener_efecto("estatica")
