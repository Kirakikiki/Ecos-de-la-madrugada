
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

const MUSICAS_CONTINUAS: Array[String] = ["calma"]
const RUTAS_MUSICA: Dictionary = {
	"calma": "res://audio/calma.mp3",
	"tension": "res://audio/tension.mp3",
	"amenaza": "res://audio/amenaza.mp3",
}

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
		"Cinco llamadas, cinco voces. Ninguna cuenta la misma historia.",
		"Una madre busca a su hijo. Un niño me pidió ayuda desde un lugar oscuro. Quiero creer que es el mismo.",
		"Nadie más los escuchó. En esta ciudad ya no escucha nadie: solo yo los oigo a todos.",
		"Lo que me cuentan se queda anotado, y lo anotado se enciende en la calle.",
		"Pero la gente miente, recuerda mal o se calla. No le creeré a nadie solo por cómo suena.",
		"Saldré a mirar con mis propios ojos, y sacaré mis propias conclusiones.",
		"Hasta el amanecer tengo tres luces. Cada pista que examine apagará una, a veces dos."
	],
	2: [
		"El niño sigue vivo. Eso, al menos, lo sé.",
		"Pero lo que me cuentan es miedo, y el miedo exagera. Los objetos no.",
		"Las voces me dan el rumbo. Lo que encuentre tendré que juzgarlo yo."
	],
	3: [
		"Ernesto, Rosa, Marta. Cada uno guarda un pedazo del pueblo en la boca.",
		"Hay lugares que se repiten en más de una voz. Eso nunca es casualidad.",
		"Tres luces otra vez. Elegiré con cuidado cuáles gastar."
	],
	4: [
		"Cada noche aparece un detalle nuevo, y casi todos apuntan a la misma calle.",
		"Ya no busco solo a un niño: busco a alguien que camina esta ciudad como si fuera suya.",
		"No puedo seguirlo todo. Tendré que decidir a quién le creo."
	],
	5: [
		"Marta se contradice. El niño cree saber quién fue. Dos voces que se parecen demasiado a una certeza.",
		"Una certeza sin pruebas es solo otra voz. Necesito algo que pueda tocar.",
		"Es la última noche en la calle."
	]
}

const MONOLOGOS_A_CABINA = {
	1: ["Noche 1", "Soy la voz de la madrugada. Casi nadie escucha, pero siempre alguien llama."],
	2: ["Amanece sin respuestas, pero con cosas que antes no tenía.", "Vuelvo a la cabina. Alguien tiene que estar al aire."],
	3: ["Lo que vi no coincide del todo con lo que me contaron.", "Esa diferencia es donde empieza la verdad."],
	4: ["Cada lugar que visito me devuelve más preguntas. Eso también es avanzar.", "Vuelvo a la radio."],
	5: ["Repaso lo que anoté y lo que vi. Algunas cosas ya no pueden ser casualidad.", "Vuelvo al aire."],
	6: ["Última transmisión.", "Lo que sé es lo que vi, y lo que decidí creer. Ya no queda más noche."]
}

const MONOLOGO_ACUSACION = [
	"Cinco noches, decenas de voces. Algunas decían la verdad.",
	"No hay juez ni policía. Solo un locutor con un diario lleno de palabras.",
	"Ahora me toca decidir a quién creer."
]

const HILOS = ["caso", "apagon", "farolas", "migas"]

const FINALES_ALT = {
	"final_apagon": {
		"titulo": "3:13",
		"lineas": [
			"Treinta y un nombres. Una página arrancada. Una hora que nunca avanza.",
			"El niño no era el único que faltaba. Esta ciudad lleva años llamando, y nadie contestaba.",
			"Al niño no lo encontré. Eso me va a pesar más que cualquier hora.",
			"Pero esta noche, por primera vez, el reloj de la torre se movió un minuto."
		]
	},
	"final_farolas": {
		"titulo": "El farolero",
		"lineas": [
			"Gaspar no rompía las farolas. Las apagaba una a una, con su propia mano.",
			"Cerraba el camino viejo para que nadie viera quién pasaba por él.",
			"No sabía quién era. Solo sabía que, cuando dejaba una luz encendida, alguien no volvía a casa.",
			"Ahora lo sé yo también. Y la calle sigue a oscuras, con un niño esperando al final de ella."
		]
	},
	"final_migas": {
		"titulo": "Migas de pan",
		"lineas": [
			"Seguí las migas desde la plaza hasta una puerta baja, detrás de la casa vieja.",
			"Alguien se llevaba el pan de Ernesto cada madrugada y lo bajaba hasta esa puerta. Quien fuera, quería al niño vivo.",
			"Abajo había un niño flaco y vivo. Comía con las dos manos.",
			"No sé quién lo encerró. Él solo repite que alguien tenía llaves.",
			"El caso sigue abierto. Pero esta noche, en esta ciudad, alguien volvió a casa."
		]
	},
	"sin_rumbo": {
		"titulo": "Noche sin nombre",
		"lineas": [
			"Miré un poco de todo y no terminé de entender nada.",
			"Cada voz tenía su pedazo de verdad, pero nunca junté dos pedazos.",
			"Amaneció. El niño no apareció y las farolas siguieron apagándose.",
			"Mañana volverán a llamar. Y yo volveré a escuchar, esta vez con más cuidado."
		]
	}
}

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
var cruce_superado: bool = false

# VARIABLES PARA EL RETO
var reto_actual: String = ""
var retos_superados: Array[String] = []
var posicionPista: Vector2 = Vector2.ZERO
var pista_recien_guardada : String = ""  #ID de la pista recien ganada para mostrar la nota en la calle

# Reproductores de efectos de sonido y música persistente
var reproductores_efectos: Dictionary = {}
var _reproductor_musica: AudioStreamPlayer = null
var musica_actual: String = ""
var acusado_elegido: String = ""
var final_actual: String = ""
var saltar_intro_menu: bool = false


func _ready() -> void:
	_asegurar_reproductor_musica()


func _asegurar_reproductor_musica() -> void:
	if _reproductor_musica != null and is_instance_valid(_reproductor_musica):
		return
	_reproductor_musica = AudioStreamPlayer.new()
	_reproductor_musica.name = "MusicaJuego"
	_reproductor_musica.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_reproductor_musica)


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
	cruce_superado = false
	acusado_elegido = ""
	
	retos_superados.clear()  #Borra el historial de retos ganados
	reto_actual = ""         #Limpia cualquier reto activo
	pista_recien_guardada = ""  #Evita que aparezca una nota pendiente al reiniciar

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
	detener_todos_los_efectos()
	Transicion.cambiar_escena(
		ESCENA_CABINA,
		MONOLOGOS_A_CABINA.get(noche, ["Noche %d" % noche])
	)


func ir_a_exploracion(
	duracion: float = 0.6,
	reiniciar_interaccion: bool = true
) -> void:

	# Reinicia la interacción únicamente cuando corresponde.
	if reiniciar_interaccion:
		interactuo_en_calle = false

	# Detiene los efectos durante la transición normal.
	if duracion <= 0.6:
		detener_todos_los_efectos()

	# Comprueba si debe mostrarse la introducción de la noche.
	var monologo: Array = []

	if not introduccion_calle_mostrada:
		monologo = MONOLOGOS_A_CALLE.get(noche, [])
		introduccion_calle_mostrada = true

	# Conserva el monólogo y la duración de la transición.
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


# Devuelve un numero simple para usar en los dialogos.
# Evita el error "Invalid operands 'Array' and 'int'".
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


# Una sola pregunta para puertas y objetos.
func desbloqueado(id: String) -> bool:
	return id in diario or id in pistas or lugares.has(id)


# Verdadero si cumple uno de los requisitos de la lista.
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
		# Finales que todavía no tienen escena propia:
		# final_farolas y final_migas.
		var datos = FINALES_ALT[alt]
		var lineas: Array = datos["lineas"].duplicate()

		lineas.append("— %s —" % datos["titulo"])

		Transicion.cambiar_escena(
			"res://final_placeholder.tscn",
			lineas
		)


# ---------------------------------------------------------
# EVENTOS DE LA HISTORIA
# ---------------------------------------------------------

func avisar_autoridades() -> void:
	autoridades_avisadas = true


func cambiar_musica(nombre) -> void:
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

	var mp3: AudioStreamMP3 = audio as AudioStreamMP3
	if mp3 != null:
		mp3.loop = true
	var ogg: AudioStreamOggVorbis = audio as AudioStreamOggVorbis
	if ogg != null:
		ogg.loop = true

	musica_actual = nombre_str
	_reproductor_musica.stream = audio
	_reproductor_musica.play()
	musica_cambio.emit(nombre_str)


func detener_musica() -> void:
	if _reproductor_musica != null and is_instance_valid(_reproductor_musica) and _reproductor_musica.playing:
		_reproductor_musica.stop()
	musica_actual = ""


func estatica(intensidad: float) -> void:
	estatica_cambio.emit(intensidad)


func cortar_llamada() -> void:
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

	juego_terminado.emit(acusado_elegido)
	Transicion.cambiar_escena("res://final_placeholder.tscn")


# ---------------------------------------------------------
# EFECTOS DE SONIDO
# ---------------------------------------------------------

func reproducir_efecto(nombre: String, volumen_db: float = 0.0) -> void:
	var ruta := "res://audio/efectos_dialogos/" + nombre + ".mp3"

	if not ResourceLoader.exists(ruta):
		push_warning("No se encontró el efecto: " + ruta)
		return

	var reproductor: AudioStreamPlayer

	if not reproductores_efectos.has(nombre):
		reproductor = AudioStreamPlayer.new()
		reproductor.name = "Efecto_" + nombre

		add_child(reproductor)
		reproductores_efectos[nombre] = reproductor
	else:
		reproductor = reproductores_efectos[nombre]

	reproductor.stream = load(ruta)
	reproductor.volume_db = volumen_db
	reproductor.play()


func detener_efecto(nombre: String) -> void:
	if reproductores_efectos.has(nombre):
		var reproductor: AudioStreamPlayer = reproductores_efectos[nombre]
		reproductor.stop()


func detener_todos_los_efectos() -> void:
	for nombre in reproductores_efectos:
		detener_efecto(nombre)


# ---------------------------------------------------------
# FUNCIONES PARA REDIRIGIR AL RETO
# ---------------------------------------------------------

func ir_a_reto() -> void:
	detener_todos_los_efectos()
	get_tree().change_scene_to_file(ESCENA_RETO)


func terminar_reto(superado: bool) -> void:
	var pista_ganada = "" # Guardar temporalmente el ID de la pista si gano el reto
	
	if superado:  # si ganó el reto...
		if reto_actual not in retos_superados:  # y no estaba guardado
			retos_superados.append(reto_actual)  # guarda que lo superó
		var costo := int(Catalogo.PISTAS[reto_actual].get("costo", 1))  # costo de la pista
		gastar_pa(clampi(costo, 1, maxi(pa, 1)))  # cobra sin pasarse de los PA disponibles
		registrar_hallazgo(reto_actual)  # la pista pasa directo al diario
		pista_ganada = reto_actual
	reto_actual = ""  # limpia el reto actual
	print("RETO FIN | superado=", superado, " | reto=", reto_actual, " | pa=", pa, " | ganada=", pista_ganada)
	if superado and pa <= 0:  # si era la última acción...
		pista_recien_guardada = "" # No deja nota pendiente para noches futuras
		terminar_investigacion()  # termina la noche
	else:
		pista_recien_guardada = pista_ganada # Guarda el ID para avisar al llegar a la calle
		ir_a_exploracion(0.6, false)  # vuelve a la calle sin reiniciar la interacción
