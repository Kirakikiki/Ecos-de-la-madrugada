extends Node2D

@onready var jugador: CharacterBody2D = $Aurelio
@onready var puerta_salida: Area2D = $PuertaSalida
@onready var aviso_salida: Label = $PuertaSalida/Aviso
@onready var zona_fuente: Area2D = $ZonaFuente
@onready var aviso_fuente: Label = $ZonaFuente/Aviso
@onready var zona_glorieta: Area2D = $ZonaGlorieta
@onready var aviso_glorieta: Label = $ZonaGlorieta/Aviso
@onready var zona_columpios: Area2D = $ZonaColumpios
@onready var aviso_columpios: Label = $ZonaColumpios/Aviso
@onready var zona_tablon: Area2D = $ZonaTablon
@onready var aviso_tablon: Label = $ZonaTablon/Aviso
@onready var zona_reja_norte: Area2D = $ZonaRejaNorte
@onready var aviso_reja_norte: Label = $ZonaRejaNorte/Aviso
@onready var zona_cobertizo: Area2D = $ZonaCobertizo
@onready var aviso_cobertizo: Label = $ZonaCobertizo/Aviso
@onready var zona_farola_apagada: Area2D = $ZonaFarolaApagada
@onready var aviso_farola_apagada: Label = $ZonaFarolaApagada/Aviso
@onready var panel_pensamiento: PanelContainer = $Interfaz/Pensamiento
@onready var texto_pensamiento: Label = $Interfaz/Pensamiento/Texto

var _cerca_salida: bool = false
var _zona_activa: String = ""
var _saliendo: bool = false
var _tiempo_escena: float = 0.0
var _tween_pensamiento: Tween = null
var _indices_notas: Dictionary = {
	"fuente": 0,
	"glorieta": 0,
	"columpios": 0,
	"tablon": 0,
	"reja_norte": 0,
	"cobertizo": 0,
	"farola_apagada": 0,
}

const NOTAS_PARQUE := {
	"fuente": [
		"El agua de la fuente lleva tiempo estancada. En el fondo brillan monedas oxidadas y un botón pequeño de abrigo.",
		"En el borde de piedra alguien grabó con una punta metálica: 'Nadie miró el parque cuando dieron las 3:12'.",
	],
	"glorieta": [
		"En la vieja glorieta quedan una silla plegada y migas secas envueltas en papel de la panadería de Ernesto.",
		"Desde este kiosco se distingue a lo lejos la silueta enorme del campanario recortada contra la niebla.",
	],
	"columpios": [
		"Uno de los columpios aún oscila apenas perceptiblemente, como si alguien lo hubiera soltado hace unos minutos.",
		"En la tierra húmeda bajo el asiento hay huellas pequeñas mezcladas con barro rojizo y unas pisadas mucho más grandes.",
	],
	"tablon": [
		"Avisos viejos cubiertos de rocío: horarios borrados, cortes de luz y un cartel reciente arrancado por la mitad.",
		"Una nota amarillenta advierte: 'Parque cerrado de madrugada por apagones recurrentes en los senderos'.",
	],
	"reja_norte": [
		"El portón trasero está asegurado con una cadena oxidada. Detrás se pierde un sendero oscuro cubierto de barro.",
		"Entre los barrotes de hierro quedó enganchada una hebra de tela oscura mecida por el viento frío.",
	],
	"cobertizo": [
		"El cobertizo de herramientas del parque huele a aceite de lámpara y madera húmeda. El candado parece reciente.",
		"Por el ventanuco enrejado se ven faroles viejos apilados y una caja metálica sin polvo.",
	],
	"farola_apagada": [
		"Esta farola está completamente fría. En la base del poste hay una muesca hecha con una llave o palanca.",
		"No parece una avería eléctrica: alguien cortó el paso desde el registro inferior.",
	],
}


func _ready() -> void:
	get_tree().paused = false
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 640
		cam.limit_top = 0
		cam.limit_bottom = 420
		cam.offset = Vector2(0.0, -18.0)

	var linterna := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna != null:
		linterna.enabled = true
		linterna.energy = 0.85

	call_deferred("_ajustar_colision_pies_jugador")

	aviso_salida.hide()
	panel_pensamiento.hide()

	puerta_salida.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_salida = true
			aviso_salida.show()
	)
	puerta_salida.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_salida = false
			aviso_salida.hide()
	)

	_conectar_zona(zona_fuente, aviso_fuente, "fuente")
	_conectar_zona(zona_glorieta, aviso_glorieta, "glorieta")
	_conectar_zona(zona_columpios, aviso_columpios, "columpios")
	_conectar_zona(zona_tablon, aviso_tablon, "tablon")
	_conectar_zona(zona_reja_norte, aviso_reja_norte, "reja_norte")
	_conectar_zona(zona_cobertizo, aviso_cobertizo, "cobertizo")
	_conectar_zona(zona_farola_apagada, aviso_farola_apagada, "farola_apagada")

	_iniciar_ambiente()


func _conectar_zona(area: Area2D, aviso: Label, clave: String) -> void:
	aviso.hide()
	area.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_zona_activa = clave
			aviso.show()
	)
	area.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			if _zona_activa == clave:
				_zona_activa = ""
			aviso.hide()
	)


func _ajustar_colision_pies_jugador() -> void:
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120.0, 85.0)
	col.shape = rect
	col.scale = Vector2(0.2, 0.2)
	col.position = Vector2(0.0, 36.0)


func _process(delta: float) -> void:
	_tiempo_escena += delta


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo or _tiempo_escena <= 0.35:
		return
	if event.is_action_pressed("interactuar"):
		if _cerca_salida:
			get_viewport().set_input_as_handled()
			_salir_a_calle_iglesia()
		elif _zona_activa != "" and NOTAS_PARQUE.has(_zona_activa):
			get_viewport().set_input_as_handled()
			var lista: Array = NOTAS_PARQUE[_zona_activa]
			var idx: int = int(_indices_notas.get(_zona_activa, 0))
			_mostrar_pensamiento(str(lista[idx]))
			_indices_notas[_zona_activa] = (idx + 1) % lista.size()


func _iniciar_ambiente() -> void:
	if ResourceLoader.exists("res://audio/efectos_dialogos/viento.mp3"):
		var viento := AudioStreamPlayer.new()
		viento.name = "VientoParque"
		var st = load("res://audio/efectos_dialogos/viento.mp3")
		if st is AudioStreamMP3:
			st.loop = true
		viento.stream = st
		viento.volume_db = -11.0
		viento.finished.connect(viento.play)
		add_child(viento)
		viento.play()

	if ResourceLoader.exists("res://audio/efectos_dialogos/goteo.wav"):
		var agua := AudioStreamPlayer.new()
		agua.name = "AguaFuente"
		agua.stream = load("res://audio/efectos_dialogos/goteo.wav")
		agua.volume_db = -17.0
		agua.finished.connect(agua.play)
		add_child(agua)
		agua.play()


func _mostrar_pensamiento(texto: String) -> void:
	if _tween_pensamiento != null and _tween_pensamiento.is_running():
		_tween_pensamiento.kill()
	texto_pensamiento.text = texto
	panel_pensamiento.modulate.a = 1.0
	panel_pensamiento.show()
	_tween_pensamiento = create_tween()
	_tween_pensamiento.tween_interval(3.8)
	_tween_pensamiento.tween_property(panel_pensamiento, "modulate:a", 0.0, 0.5)
	_tween_pensamiento.tween_callback(panel_pensamiento.hide)


func _salir_a_calle_iglesia() -> void:
	if _saliendo:
		return
	_saliendo = true
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -7.0)
	Estado.regresando_de_parque = true
	Transicion.cambiar_escena("res://calle_iglesia.tscn", "", 0.65)
