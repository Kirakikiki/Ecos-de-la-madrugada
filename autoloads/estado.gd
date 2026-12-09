extends Node

signal musica_cambio(nombre)
signal estatica_cambio(intensidad)
signal llamada_cortada
signal juego_terminado(final)
signal pa_cambio(valor)
signal palabra_guardada(palabra)
signal hallazgo_registrado(id)

const ESCENA_CABINA = "res://radio.tscn"
const ESCENA_EXPLORACION = "res://calle.tscn"
const ESCENA_RETO = "res://reto.tscn"
const PA_MAXIMO = 3
const CONFIANZA_INICIAL = 2
const BUS_LLAMADA = "LlamadaRadio"

const MUSICAS_CONTINUAS: Array[String] = ["calma"]
const RUTAS_MUSICA: Dictionary = {
	"calma": "res://audio/calma.mp3",
	"tension": "res://audio/tension.mp3",
	"amenaza": "res://audio/amenaza.mp3",
}
const CARPETA_MUSICA_LUGARES: String = "res://audio/musica/"
const EXTENSIONES_AUDIO: Array[String] = ["ogg", "mp3", "wav"]
const LUGARES_MUSICA: Dictionary = {
	"iglesia": "noche_iglesia",
	"parque": "noche_parque",
	"casa_abandonada": "casa_abandonada",
}
const LUGARES_CONTINUOS: Array[String] = ["casa_abandonada"]

const EFECTOS_LINEA_TELEFONICA := [
	"estatica",
	"interferencia",
	"entrecorte",
	"ocupado",
	"colgar",
	"respiracion",
	"linea_telefonica",
	"abrir_linea"
]

const ORDEN = {
	1: ["ernesto", "rosa", "gaspar", "marta", "nino"],
	2: ["nino", "gaspar"],
	3: ["ernesto", "rosa", "marta"],
	4: ["nino", "gaspar"],
	5: ["marta", "nino"],
	6: ["final_marta", "final_nino"]
}

const MONOLOGOS_A_CALLE = {
	1: [
		"Cinco llamadas, cinco historias sueltas en la misma madrugada.",
		"Una mujer pregunta por su hijo sin atreverse a dar el nombre. Un niño susurra encerrado bajo llave. Cuesta no pensar que hablamos de la misma silla vacía.",
		"En este pueblo nadie oye a nadie, salvo el tonto que se queda frente al micrófono.",
		"Lo que me sueltan al aire termina apuntado en mi libreta; ahora toca ver qué dejaron tirado afuera.",
		"La gente miente por miedo, por vergüenza o por costumbre. Los objetos en la calle no tienen ese problema.",
		"Me quedan tres golpes de linterna antes de que aclare. Más me vale elegir bien dónde alumbro."
	],
	2: [
		"El niño sigue entero. Con eso me basta para no cerrar la cabina.",
		"Por teléfono todo suena más grande por culpa del miedo; en cambio el hierro raspado y el papel viejo no exageran.",
		"Ellos ponen la dirección. Lo que encuentre en el piso lo juzgo yo."
	],
	3: [
		"Ernesto, Rosa, Marta. Tres llamadas distintas y el mismo barro llevando al fondo del pueblo.",
		"Cuando dos personas que ni se saludan evitan mirar la misma esquina, nunca es coincidencia.",
		"Tres luces otra vez antes del alba. Voy a medir bien cada paso."
	],
	4: [
		"Todas las líneas de esta libreta terminan torciendo hacia el mismo rincón del mapa.",
		"Ya no busco únicamente dónde escondieron a un niño; busco quién camina esta madrugada sintiéndose dueño de la llave.",
		"No me da la noche para seguir todas las pistas. Toca elegir bien cuál levanto."
	],
	5: [
		"Marta mide cada palabra como quien pisa vidrio, y abajo ya son dos las voces que rondan la misma tranca.",
		"Pan tibio, farolas muertas y un sótano que todos fingen haber olvidado. Alguno de los tres miente completo.",
		"Es mi última madrugada en la calle. Lo que no encuentre hoy ya no lo encontré."
	]
}

const MONOLOGOS_A_CABINA = {
	1: ["Noche 1.", "Soy la voz de la madrugada. Casi nadie sintoniza a esta hora, pero siempre hay alguien que no puede dormir."],
	2: ["Amaneció sin grandes respuestas, pero traje un par de cosas que anoche no tenía.", "Vuelvo a prender consola. Alguien tiene que dejar la luz roja encendida."],
	3: ["Lo que encontré afuera no termina de cuadrar con lo que me juran por línea.", "Justo en ese descuadre suele estar escondida la verdad."],
	4: ["Cada sitio que reviso contesta una duda y me abre otras dos. Supongo que así se avanza a oscuras.", "De vuelta al micrófono."],
	5: ["Pongo una hoja al lado de la otra sobre la mesa. Hay demasiadas puntas tocándose como para llamarlo mala suerte.", "Al aire otra vez."],
	6: ["Última transmisión.", "Sobre el escritorio está todo lo que pude recoger en cinco noches. Ya no queda margen para dudar."]
}

const MONOLOGO_ACUSACION = [
	"Cinco madrugadas, media docena de voces rotas y una libreta llena de barro y tachones.",
	"Acá adentro no hay fiscal ni comisario; solo un locutor frente al micrófono abierto.",
	"Llegó la hora de dar un nombre al aire."
]

const HILOS = ["caso", "apagon", "farolas", "migas"]

const FINALES_ALT = {
	"final_apagon": {
		"titulo": "3:13",
		"lineas": [
			"Treinta y un nombres. Una hoja arrancada de cuajo. Una aguja clavada en la misma madrugada.",
			"El niño del sótano no era el primero que nos faltaba. Este pueblo lleva décadas marcando un número y nadie contestaba el teléfono.",
			"A él no alcancé a encontrarlo. Ese peso no me lo va a quitar ningún turno.",
			"Pero hoy, por primera vez desde que tengo memoria, el minutero de la torre saltó a las tres y trece."
		]
	},
	"final_farolas": {
		"titulo": "El farolero",
		"lineas": [
			"Gaspar nunca encontró lámparas rotas: bajaba las palancas él mismo, poste por poste, con su propia llave.",
			"Dejaba a ciegas la subida al camino viejo para que ningún vecino se asomara a ver quién cruzaba de madrugada.",
			"Tampoco sabía el nombre del que pasaba. Solo había aprendido que, cada noche que dejaba un foco prendido, al día siguiente faltaba alguien en una mesa.",
			"Ahora ese secreto me pesa a mí también. Y al fondo del corredor oscuro sigue esperando un niño."
		]
	},
	"final_migas": {
		"titulo": "Migas de pan",
		"lineas": [
			"Dejé de mirar cerraduras y seguí el rastro de migas frescas desde la plaza hasta las latas traseras de la casa vieja.",
			"Quien vaciaba el canasto de Ernesto cada madrugada no robaba por hambre: bajaba hasta ese tragaluz para mantener con vida al niño.",
			"Lo encontré encogido sobre un cajón, flaco pero despierto, comiéndose el pan tibio con las dos manos.",
			"No supo decirme quién echó llave por fuera; solo repite que sonaban hierros al caminar.",
			"El culpable sigue suelto entre nosotros. Pero esta mañana, al menos, alguien entró vivo a su casa."
		]
	},
	"final_nino": {
		"titulo": "Primera luz",
		"lineas": []
	},
	"sin_rumbo": {
		"titulo": "Noche sin nombre",
		"lineas": [
			"Alumbré un poco en cada esquina y me quedé en la orilla de todo.",
			"Cada llamada traía una astilla cierta, pero nunca supe juntar dos sobre la mesa.",
			"Se me vino encima la mañana. El niño no apareció y allá afuera cayeron otras dos farolas.",
			"Esta noche volverá a sonar el timbre. Y acá voy a estar, escuchando mejor que ayer."
		]
	}
}


func obtener_titulo_final(id_final: String, respaldo: String = "Fin del turno") -> String:
	var datos: Dictionary = FINALES_ALT.get(id_final, {})
	var titulo: String = str(datos.get("titulo", "")).strip_edges()
	return titulo if titulo != "" else respaldo

const ESCENAS_FINALES = {
	"sin_rumbo": "res://final_sin_rumbo.tscn",
	"final_apagon": "res://final_apagon.tscn"
}

var noche = 1
var diario: Array[String] = []
var credibilidad = 0
var confianza_nino: int = CONFIANZA_INICIAL
var pistas: Array = []
var lugares: Dictionary = {}
var autoridades_avisadas: bool = false
var marta_confrontada: bool = false
var tutorial_visto = false
var pa = PA_MAXIMO
var hallazgos: Array[String] = []

# Control de introducciones e interacciones en la calle
var introduccion_calle_mostrada: bool = false
var interactuo_en_calle: bool = false
var regresando_de_calle: bool = false
var regresando_de_iglesia: bool = false
var regresando_de_interior_iglesia: bool = false
var regresando_de_parque: bool = false
var regresando_de_casa_abandonada: bool = false
var regresando_de_atico_casa: bool = false
var cruce_superado: bool = false

# VARIABLES PARA EL RETO
var reto_actual: String = ""
var retos_superados: Array[String] = []
var posicionPista: Vector2 = Vector2.ZERO
var escena_origen_reto: String = ""
var posicion_retorno_reto: Vector2 = Vector2.ZERO
var pista_recien_guardada : String = ""
var calle_actual: String = "iglesia"

# Reproductores de efectos de sonido, línea telefónica y música persistente
var reproductores_efectos: Dictionary = {}
var _reproductor_musica: AudioStreamPlayer = null
var _reproductor_lugar: AudioStreamPlayer = null
var _tween_lugar: Tween = null
var _en_lugar_cerrado: bool = false
var _lugar_cerrado_actual: String = ""
var musica_actual: String = ""
var _linea_activa: bool = false
var _reproductor_linea: AudioStreamPlayer = null
var _tween_entrecorte: Tween = null
var acusado_elegido: String = ""
var final_actual: String = ""
var saltar_intro_menu: bool = false


func _ready() -> void:
	_configurar_bus_llamada_radio()
	_asegurar_reproductor_musica()
	_asegurar_reproductor_lugar()


func _configurar_bus_llamada_radio() -> void:
	if AudioServer.get_bus_index(BUS_LLAMADA) != -1:
		return
	var idx := AudioServer.bus_count
	AudioServer.add_bus(idx)
	AudioServer.set_bus_name(idx, BUS_LLAMADA)
	AudioServer.set_bus_send(idx, "Master")

	var hp := AudioEffectHighPassFilter.new()
	hp.cutoff_hz = 290.0
	hp.resonance = 0.55
	AudioServer.add_bus_effect(idx, hp)

	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 2900.0
	lp.resonance = 0.55
	AudioServer.add_bus_effect(idx, lp)


func _asegurar_reproductor_musica() -> void:
	if _reproductor_musica != null and is_instance_valid(_reproductor_musica):
		return
	_reproductor_musica = AudioStreamPlayer.new()
	_reproductor_musica.name = "MusicaJuego"
	_reproductor_musica.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_reproductor_musica)


func _asegurar_reproductor_lugar() -> void:
	if _reproductor_lugar != null and is_instance_valid(_reproductor_lugar):
		return
	_reproductor_lugar = AudioStreamPlayer.new()
	_reproductor_lugar.name = "MusicaLugarCerrado"
	_reproductor_lugar.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_reproductor_lugar)


# ---------------------------------------------------------
# REINICIAR PARTIDA
# ---------------------------------------------------------

func reiniciar_partida() -> void:
	posicionPista = Vector2.ZERO
	introduccion_calle_mostrada = false
	interactuo_en_calle = false
	regresando_de_calle = false

	tutorial_visto = false
	retos_superados.clear()
	reto_actual = ""
	escena_origen_reto = ""
	posicion_retorno_reto = Vector2.ZERO
	final_actual = ""

	noche = 1
	diario.clear()
	credibilidad = 0
	confianza_nino = CONFIANZA_INICIAL
	pistas.clear()
	lugares.clear()

	autoridades_avisadas = false
	marta_confrontada = false

	hallazgos.clear()
	regresando_de_iglesia = false
	regresando_de_interior_iglesia = false
	regresando_de_parque = false
	regresando_de_casa_abandonada = false
	regresando_de_atico_casa = false
	cruce_superado = false
	acusado_elegido = ""
	pista_recien_guardada = ""

	reiniciar_pa()
	detener_musica()
	detener_todos_los_efectos()


# ---------------------------------------------------------
# HALLAZGOS
# ---------------------------------------------------------

func registrar_hallazgo(id: String) -> void:
	if id not in hallazgos:
		hallazgos.append(id)
		hallazgo_registrado.emit(id)


func tiene_hallazgo(id: String) -> bool:
	return id in hallazgos


# ---------------------------------------------------------
# CAMBIO DE ESCENA
# ---------------------------------------------------------

func ir_a_cabina() -> void:
	if _en_lugar_cerrado:
		salir_a_calle(0.0)
	detener_todos_los_efectos()
	Transicion.cambiar_escena(
		ESCENA_CABINA,
		MONOLOGOS_A_CABINA.get(noche, ["Noche %d" % noche])
	)


func ir_a_exploracion(
	duracion: float = 0.6,
	reiniciar_interaccion: bool = true
) -> void:
	if _en_lugar_cerrado:
		salir_a_calle(0.0)
	if reiniciar_interaccion:
		interactuo_en_calle = false

	if duracion <= 0.6:
		detener_todos_los_efectos()

	var monologo: Array = []

	if not introduccion_calle_mostrada:
		monologo = MONOLOGOS_A_CALLE.get(noche, [])
		introduccion_calle_mostrada = true

	Transicion.cambiar_escena(
		ESCENA_EXPLORACION,
		monologo,
		duracion
	)


func terminar_investigacion() -> void:
	interactuo_en_calle = false

	var alt := final_alternativo()
	if (noche == 4 and alt == "final_apagon") or (noche >= 5 and alt != ""):
		reiniciar_pa()
		ir_a_final()
		return

	regresando_de_calle = true

	reiniciar_pa()
	siguiente_noche()
	ir_a_cabina()


# ---------------------------------------------------------
# PUNTOS DE ACCION
# ---------------------------------------------------------

func tiene_pa(n: int = 1) -> bool:
	return n > 0 and pa >= n


func gastar_pa(n: int = 1) -> bool:
	if not tiene_pa(n):
		return false

	pa -= n
	print("PA restantes: ", pa)
	pa_cambio.emit(pa)

	return true


func reiniciar_pa() -> void:
	pa = PA_MAXIMO
	pa_cambio.emit(pa)
	var hud_pa: Node = get_node_or_null("/root/HudPa")
	if hud_pa != null and hud_pa.has_method("refrescar"):
		hud_pa.refrescar(false)


# ---------------------------------------------------------
# NOCHE
# ---------------------------------------------------------

func siguiente_noche() -> void:
	noche += 1
	introduccion_calle_mostrada = false


# ---------------------------------------------------------
# CREDIBILIDAD Y CONFIANZA
# ---------------------------------------------------------

func sumar_credibilidad(n) -> void:
	credibilidad += n


func cambiar_credibilidad(n) -> void:
	sumar_credibilidad(n)


func cambiar_confianza_nino(n: int) -> void:
	confianza_nino += n


# ---------------------------------------------------------
# PISTAS
# ---------------------------------------------------------

func agregar_pista(id: String) -> void:
	if id not in pistas:
		pistas.append(id)


func num_pistas() -> int:
	return pistas.size()


func guardar_palabra(palabra: String) -> void:
	if palabra not in diario:
		diario.append(palabra)
		palabra_guardada.emit(palabra)


func tiene_palabra(palabra: String) -> bool:
	return palabra in diario


func marcar_lugar(id, peligroso = false) -> void:
	if peligroso is String:
		peligroso = (peligroso == "peligroso")

	lugares[id] = peligroso


func desbloqueado(id: String) -> bool:
	return id in diario or id in pistas or lugares.has(id)


func desbloqueado_alguno(lista: Array) -> bool:
	for r in lista:
		if desbloqueado(r):
			return true

	return false


func hallazgos_del_hilo(hilo: String) -> int:
	var n := 0

	for id in hallazgos:
		if Catalogo.PISTAS.get(id, {}).get("hilo", "") == hilo:
			n += 1

	return n


func hilo_dominante() -> String:
	var mejor := ""
	var mejor_n := 2

	for h in HILOS:
		var n := hallazgos_del_hilo(h)

		if n > mejor_n:
			mejor_n = n
			mejor = h

	return mejor


func final_alternativo() -> String:
	var h := hilo_dominante()

	if h == "caso":
		return ""

	if h == "":
		return "sin_rumbo"

	return "final_" + h


func ir_a_final() -> void:
	detener_musica()
	detener_todos_los_efectos()

	var alt := final_alternativo()

	if alt == "":
		final_actual = "acusacion"
		Transicion.cambiar_escena(
			"res://pantalla_acusacion.tscn",
			MONOLOGO_ACUSACION
		)
		return

	final_actual = alt
	juego_terminado.emit(alt)

	if ESCENAS_FINALES.has(alt):
		Transicion.cambiar_escena(ESCENAS_FINALES[alt])
	else:
		var datos = FINALES_ALT[alt]
		var lineas: Array = datos["lineas"].duplicate()

		lineas.append("— %s —" % datos["titulo"])

		Transicion.cambiar_escena(
			"res://final_placeholder.tscn",
			lineas
		)


# ---------------------------------------------------------
# EVENTOS DE LA HISTORIA Y MÚSICA PERSISTENTE
# ---------------------------------------------------------

func avisar_autoridades() -> void:
	autoridades_avisadas = true


func cambiar_musica(nombre) -> void:
	if _en_lugar_cerrado:
		return
	_asegurar_reproductor_musica()

	var nombre_str: String = str(nombre)
	if not RUTAS_MUSICA.has(nombre_str):
		push_warning("No existe una música para: " + nombre_str)
		return

	if (
		nombre_str in MUSICAS_CONTINUAS
		and musica_actual == nombre_str
		and _reproductor_musica.playing
	):
		return

	var ruta: String = str(RUTAS_MUSICA[nombre_str])
	if not ResourceLoader.exists(ruta):
		push_warning("No se encontró el archivo de música: " + ruta)
		return

	var recurso: Resource = load(ruta)
	var audio: AudioStream = recurso as AudioStream
	if audio == null:
		push_warning("No se pudo cargar la música: " + ruta)
		return

	_activar_bucle_audio(audio)

	musica_actual = nombre_str
	_reproductor_musica.volume_db = 0.0
	_reproductor_musica.stream = audio
	_reproductor_musica.play()
	musica_cambio.emit(nombre_str)


func detener_musica() -> void:
	_en_lugar_cerrado = false
	_lugar_cerrado_actual = ""
	if _tween_lugar != null and _tween_lugar.is_running():
		_tween_lugar.kill()
	if _reproductor_musica != null and is_instance_valid(_reproductor_musica) and _reproductor_musica.playing:
		_reproductor_musica.stop()
	if _reproductor_lugar != null and is_instance_valid(_reproductor_lugar) and _reproductor_lugar.playing:
		_reproductor_lugar.stop()
	musica_actual = ""


func estatica(intensidad: float) -> void:
	if _en_lugar_cerrado:
		return
	estatica_cambio.emit(intensidad)


func esta_en_lugar_cerrado() -> bool:
	return _en_lugar_cerrado


func entrar_lugar_cerrado(
	nombre_lugar: String,
	cancion_personalizada: AudioStream = null,
	volumen_db: float = -6.0,
	fade_entrada: float = 1.0
) -> void:
	_asegurar_reproductor_lugar()
	if (
		nombre_lugar in LUGARES_CONTINUOS
		and _en_lugar_cerrado
		and _lugar_cerrado_actual == nombre_lugar
		and _reproductor_lugar != null
		and is_instance_valid(_reproductor_lugar)
		and _reproductor_lugar.playing
	):
		var escena_cont: Node = get_tree().current_scene
		if escena_cont != null:
			_detener_audio_escena(escena_cont)
		return

	detener_musica()
	detener_todos_los_efectos()

	_en_lugar_cerrado = true
	_lugar_cerrado_actual = nombre_lugar

	var escena_actual: Node = get_tree().current_scene
	if escena_actual != null:
		_detener_audio_escena(escena_actual)

	var audio: AudioStream = cancion_personalizada
	if audio == null:
		var ruta: String = _buscar_ruta_musica_lugar(nombre_lugar)
		if ruta == "":
			push_warning("No se encontró la música para '%s' en %s" % [nombre_lugar, CARPETA_MUSICA_LUGARES])
			_reproductor_lugar.stop()
			_reproductor_lugar.stream = null
			return
		audio = load(ruta) as AudioStream
		if audio == null:
			push_warning("No se pudo cargar la música del lugar: " + ruta)
			_reproductor_lugar.stop()
			_reproductor_lugar.stream = null
			return

	_activar_bucle_audio(audio)
	_reproductor_lugar.stream = audio

	if fade_entrada > 0.0:
		_reproductor_lugar.volume_db = -60.0
		_reproductor_lugar.play()
		_tween_lugar = create_tween()
		_tween_lugar.tween_property(_reproductor_lugar, "volume_db", volumen_db, fade_entrada).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_reproductor_lugar.volume_db = volumen_db
		_reproductor_lugar.play()


func salir_a_calle(fade_salida: float = 0.8) -> void:
	_en_lugar_cerrado = false
	_lugar_cerrado_actual = ""
	musica_actual = ""

	if _tween_lugar != null and _tween_lugar.is_running():
		_tween_lugar.kill()

	if _reproductor_lugar != null and is_instance_valid(_reproductor_lugar) and _reproductor_lugar.playing:
		if fade_salida > 0.0:
			_tween_lugar = create_tween()
			_tween_lugar.tween_property(_reproductor_lugar, "volume_db", -60.0, fade_salida).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			_tween_lugar.tween_callback(_reproductor_lugar.stop)
		else:
			_reproductor_lugar.stop()


func _buscar_ruta_musica_lugar(nombre_lugar: String) -> String:
	var clave: String = str(LUGARES_MUSICA.get(nombre_lugar, nombre_lugar))
	for ext: String in EXTENSIONES_AUDIO:
		var candidata: String = "%s%s.%s" % [CARPETA_MUSICA_LUGARES, clave, ext]
		if ResourceLoader.exists(candidata):
			return candidata
	return ""


func _activar_bucle_audio(audio: AudioStream) -> void:
	var mp3: AudioStreamMP3 = audio as AudioStreamMP3
	if mp3 != null:
		mp3.loop = true
	var ogg: AudioStreamOggVorbis = audio as AudioStreamOggVorbis
	if ogg != null:
		ogg.loop = true
	var wav: AudioStreamWAV = audio as AudioStreamWAV
	if wav != null:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD


func resolver_musica_final(
	cancion_directa: AudioStream,
	ruta_cancion: String,
	nombre_defecto: String = ""
) -> AudioStream:
	if cancion_directa != null:
		_activar_bucle_audio(cancion_directa)
		return cancion_directa

	if ruta_cancion != "" and ResourceLoader.exists(ruta_cancion):
		var stream: AudioStream = load(ruta_cancion) as AudioStream
		if stream != null:
			_activar_bucle_audio(stream)
			return stream

	var permite_fallback: bool = (
		nombre_defecto != ""
		and (ruta_cancion == "" or ruta_cancion.get_file().get_basename() == nombre_defecto)
	)
	if permite_fallback:
		for ext: String in EXTENSIONES_AUDIO:
			var candidata: String = "%s%s.%s" % [CARPETA_MUSICA_LUGARES, nombre_defecto, ext]
			if ResourceLoader.exists(candidata):
				var stream_alt: AudioStream = load(candidata) as AudioStream
				if stream_alt != null:
					_activar_bucle_audio(stream_alt)
					return stream_alt

	if ruta_cancion != "" or nombre_defecto != "":
		var etiqueta: String = ruta_cancion if ruta_cancion != "" else (CARPETA_MUSICA_LUGARES + nombre_defecto)
		push_warning("No se encontró la música del final: " + etiqueta)
	return null


func _detener_audio_escena(nodo: Node) -> void:
	if nodo == null or not is_instance_valid(nodo):
		return
	if nodo is AudioStreamPlayer:
		var rep: AudioStreamPlayer = nodo as AudioStreamPlayer
		if rep != _reproductor_musica and rep != _reproductor_lugar and rep.playing:
			rep.stop()
	elif nodo is AudioStreamPlayer2D:
		var rep2d: AudioStreamPlayer2D = nodo as AudioStreamPlayer2D
		if rep2d.playing:
			rep2d.stop()
	for hijo: Node in nodo.get_children():
		_detener_audio_escena(hijo)


func cortar_llamada() -> void:
	cerrar_linea_telefonica(false)
	llamada_cortada.emit()


func terminar_juego(final: String) -> void:
	juego_terminado.emit(final)


func culpar(sospechoso: String) -> void:
	var sospechosos_validos = [
		"ernesto",
		"gaspar",
		"hijo_marta"
	]

	if sospechoso not in sospechosos_validos:
		push_warning("Sospechoso no válido: " + sospechoso)
		return

	acusado_elegido = sospechoso
	final_actual = "acusa_" + sospechoso

	print("El jugador ha culpado a: ", acusado_elegido)

	Transicion.cambiar_escena("res://final_placeholder.tscn", "", 1.0)


# ---------------------------------------------------------
# LÍNEA TELEFÓNICA DE CABINA Y ENTRECORTES DE SEÑAL
# ---------------------------------------------------------

func iniciar_linea_telefonica() -> void:
	_linea_activa = true
	reproducir_efecto("abrir_linea", -6.5)

	if _reproductor_linea == null:
		var ruta := _buscar_ruta_efecto("linea_telefonica")
		if ruta != "":
			_reproductor_linea = AudioStreamPlayer.new()
			_reproductor_linea.name = "LineaTelefonicaCabina"
			_reproductor_linea.bus = BUS_LLAMADA if AudioServer.get_bus_index(BUS_LLAMADA) != -1 else "Master"
			_reproductor_linea.stream = load(ruta)
			_reproductor_linea.finished.connect(func() -> void:
				if _linea_activa and _reproductor_linea != null:
					_reproductor_linea.play()
			)
			add_child(_reproductor_linea)

	if _reproductor_linea != null:
		_reproductor_linea.volume_db = -21.0
		if not _reproductor_linea.playing:
			_reproductor_linea.play()


func cerrar_linea_telefonica(con_clic: bool = true) -> void:
	var estaba_activa := _linea_activa
	_linea_activa = false
	if _reproductor_linea != null and _reproductor_linea.playing:
		_reproductor_linea.stop()
	if con_clic and estaba_activa:
		reproducir_efecto("abrir_linea", -11.0)


func entrecortar_llamada(modo: String = "suave", volumen_db: float = -10.0) -> void:
	if _tween_entrecorte != null and _tween_entrecorte.is_running():
		_tween_entrecorte.kill()

	match modo:
		"fuerte":
			reproducir_efecto("entrecorte", volumen_db, 0.0)
		"rafaga":
			reproducir_efecto("entrecorte", volumen_db, 0.06)
			if reproductores_efectos.has("entrecorte"):
				var rep: AudioStreamPlayer = reproductores_efectos["entrecorte"]
				_tween_entrecorte = create_tween()
				_tween_entrecorte.tween_interval(0.95)
				_tween_entrecorte.tween_property(rep, "volume_db", -46.0, 0.45)
				_tween_entrecorte.tween_callback(rep.stop)
		_:
			reproducir_efecto("entrecorte", volumen_db, 3.72)


# ---------------------------------------------------------
# EFECTOS DE SONIDO (.mp3 / .wav / .ogg)
# ---------------------------------------------------------

func _buscar_ruta_efecto(nombre: String) -> String:
	for carpeta in ["res://audio/efectos_dialogos/", "res://audio/"]:
		for ext in ["mp3", "wav", "ogg"]:
			var candidata := "%s%s.%s" % [carpeta, nombre, ext]
			if ResourceLoader.exists(candidata):
				return candidata
	return ""


func reproducir_efecto(nombre: String, volumen_db: float = 0.0, desde_segundo: float = 0.0) -> void:
	var ruta := _buscar_ruta_efecto(nombre)

	if ruta == "":
		push_warning("No se encontró el efecto: res://audio/efectos_dialogos/" + nombre)
		return

	var reproductor: AudioStreamPlayer

	if not reproductores_efectos.has(nombre):
		reproductor = AudioStreamPlayer.new()
		reproductor.name = "Efecto_" + nombre
		if nombre in EFECTOS_LINEA_TELEFONICA and AudioServer.get_bus_index(BUS_LLAMADA) != -1:
			reproductor.bus = BUS_LLAMADA
		add_child(reproductor)
		reproductores_efectos[nombre] = reproductor
	else:
		reproductor = reproductores_efectos[nombre]

	if nombre == "entrecorte" and _tween_entrecorte != null and _tween_entrecorte.is_running():
		_tween_entrecorte.kill()

	reproductor.stream = load(ruta)
	reproductor.volume_db = volumen_db
	reproductor.play(desde_segundo)


func detener_efecto(nombre: String) -> void:
	if reproductores_efectos.has(nombre):
		var reproductor: AudioStreamPlayer = reproductores_efectos[nombre]
		reproductor.stop()


func detener_todos_los_efectos() -> void:
	cerrar_linea_telefonica(false)
	if _tween_entrecorte != null and _tween_entrecorte.is_running():
		_tween_entrecorte.kill()
	for nombre in reproductores_efectos:
		detener_efecto(nombre)


# ---------------------------------------------------------
# FUNCIONES PARA REDIRIGIR AL RETO
# ---------------------------------------------------------

func ir_a_reto() -> void:
	detener_todos_los_efectos()
	get_tree().change_scene_to_file(ESCENA_RETO)


func terminar_reto(superado: bool) -> void:
	var pista_ganada := ""
	var reto_terminado := reto_actual
	var escena_retorno := escena_origen_reto

	if superado and reto_terminado != "":
		if reto_terminado not in retos_superados:
			retos_superados.append(reto_terminado)
		var costo := int(Catalogo.PISTAS.get(reto_terminado, {}).get("costo", 1))
		gastar_pa(clampi(costo, 1, maxi(pa, 1)))
		registrar_hallazgo(reto_terminado)
		pista_ganada = reto_terminado

	reto_actual = ""
	escena_origen_reto = ""
	print("RETO FIN | superado=", superado, " | reto=", reto_terminado, " | pa=", pa, " | ganada=", pista_ganada)

	if superado and pa <= 0:
		pista_recien_guardada = ""
		posicion_retorno_reto = Vector2.ZERO
		terminar_investigacion()
	else:
		pista_recien_guardada = pista_ganada
		if escena_retorno != "" and escena_retorno != ESCENA_EXPLORACION and ResourceLoader.exists(escena_retorno):
			detener_todos_los_efectos()
			Transicion.cambiar_escena(escena_retorno, "", 0.6)
		else:
			posicion_retorno_reto = Vector2.ZERO
			ir_a_exploracion(0.6, false)
