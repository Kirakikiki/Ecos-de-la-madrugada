extends Node2D

@export_group("Audio del lugar")
@export var cancion_parque: AudioStream = null
@export_file("*.mp3", "*.ogg", "*.wav") var ruta_cancion_parque: String = "res://audio/musica/noche_parque.mp3"
@export var volumen_musica_db: float = -6.0
@export var fade_entrada_seg: float = 1.0
@export var fade_salida_seg: float = 0.8

@onready var jugador: CharacterBody2D = $Mundo/Aurelio
@onready var puerta_salida: Area2D = $PuertaSalida
@onready var aviso_salida: Label = $PuertaSalida/Aviso
@onready var zona_fuente: Area2D = $ZonaFuente
@onready var aviso_fuente: Label = $ZonaFuente/Aviso
@onready var zona_glorieta: Area2D = $ZonaGlorieta
@onready var aviso_glorieta: Label = $ZonaGlorieta/Aviso
@onready var zona_cobertizo: Area2D = $ZonaCobertizo
@onready var aviso_cobertizo: Label = $ZonaCobertizo/Aviso
@onready var zona_columpios: Area2D = $ZonaColumpios
@onready var aviso_columpios: Label = $ZonaColumpios/Aviso
@onready var zona_tobogan: Area2D = $ZonaTobogan
@onready var aviso_tobogan: Label = $ZonaTobogan/Aviso
@onready var zona_papelera: Area2D = $ZonaPapelera
@onready var aviso_papelera: Label = $ZonaPapelera/Aviso
@onready var zona_farola_apagada: Area2D = $ZonaFarolaApagada
@onready var aviso_farola_apagada: Label = $ZonaFarolaApagada/Aviso
@onready var zona_reja_norte: Area2D = $ZonaRejaNorte
@onready var aviso_reja_norte: Label = $ZonaRejaNorte/Aviso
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
	"cobertizo": 0,
	"columpios": 0,
	"tobogan": 0,
	"papelera": 0,
	"farola_apagada": 0,
	"reja_norte": 0,
}

const NOTAS_PARQUE := {
	"fuente": [
		"El agua negra de la fuente está cubierta de musgo y tablas podridas. En el fondo brilla un botón pequeño de abrigo.",
		"En el borde agrietado alguien grabó con hierro: 'Nadie miró el parque cuando dieron las 3:12'.",
	],
	"glorieta": [
		"Las tablas del kiosco crujen bajo los pies. Bajo el farol tibio quedan migas secas envueltas en papel de panadería.",
		"A través de los huecos del tejado se filtra el frío de la madrugada y el eco lejano del campanario.",
	],
	"cobertizo": [
		"La puerta rojiza del cobertizo está cerrada con candado. Por las tablas rotas huele a aceite de lámpara y humedad vieja.",
		"Adentro se distinguen herramientas oxidadas, cuerdas y una caja metálica sin polvo.",
	],
	"columpios": [
		"Uno de los columpios tiene las cadenas arrancadas. Debajo quedó un muñeco de trapo hundido en el barro oscuro.",
		"El asiento que sigue entero aún oscila levemente, aunque apenas corre viento entre los árboles secos.",
	],
	"tobogan": [
		"La casita de madera sobre el tobogán tiene tablas faltantes en el techo. En el metal oxidado hay marcas de barro reciente.",
		"Alguien estuvo subido aquí vigilando el sendero hacia el portón trasero.",
	],
	"papelera": [
		"Entre hojas muertas y papeles mojados hay un volante arrancado con la hora '3:12' escrita al reverso.",
		"El metal del cesto está helado y abollado de un golpe seco.",
	],
	"farola_apagada": [
		"Esta farola está completamente muerta. La tapa inferior del poste tiene muescas recientes de una llave pesada.",
		"No se fundió sola: alguien dejó a oscuras este tramo de la entrada a propósito.",
	],
	"reja_norte": [
		"Una cadena gruesa y oxidada bloquea las dos hojas de hierro. Más allá solo se ve niebla espesa entre árboles muertos.",
		"En una punta del enrejado quedó enganchado un jirón de tela oscura.",
	],
}


func _ready() -> void:
	get_tree().paused = false
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 720
		cam.limit_top = 0
		cam.limit_bottom = 440
		cam.zoom = Vector2(0.85, 0.85)
		cam.offset = Vector2(0.0, -16.0)

	var linterna := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna != null:
		linterna.enabled = true
		linterna.energy = 0.78

	call_deferred("_ajustar_colision_pies_jugador")
	_configurar_farolas_y_profundidad_parque()

	aviso_salida.hide()
	texto_pensamiento.add_theme_font_override("font", preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf"))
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
	_conectar_zona(zona_cobertizo, aviso_cobertizo, "cobertizo")
	_conectar_zona(zona_columpios, aviso_columpios, "columpios")
	_conectar_zona(zona_tobogan, aviso_tobogan, "tobogan")
	_conectar_zona(zona_papelera, aviso_papelera, "papelera")
	_conectar_zona(zona_farola_apagada, aviso_farola_apagada, "farola_apagada")
	_conectar_zona(zona_reja_norte, aviso_reja_norte, "reja_norte")

	_iniciar_ambiente()
	if is_instance_valid(HudPa) and HudPa.has_method("refrescar"):
		HudPa.refrescar(false)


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
	rect.size = Vector2(44.0, 14.0)
	col.shape = rect
	col.scale = Vector2.ONE
	col.position = Vector2(0.0, 62.0)


func _configurar_farolas_y_profundidad_parque() -> void:
	var mundo := get_node_or_null("Mundo") as Node2D
	if mundo == null:
		return
	# La suela de los zapatos de Aurelio está a +20.7 px debajo de su origen (69 * 0.3); compensamos el Y-Sort
	# de los Sprite2D de Mundo sin alterar su posición visual en pantalla, y agregamos colisión en el pie de cada farola.
	var offset_pies_y: float = 69.0 * jugador.scale.y
	var cuerpo_farolas := StaticBody2D.new()
	cuerpo_farolas.name = "ColisionFarolasParque"
	add_child(cuerpo_farolas)

	for hijo in mundo.get_children():
		if hijo is Sprite2D:
			var sp := hijo as Sprite2D
			var base_pos := sp.global_position
			var compensacion_y: float = offset_pies_y
			if sp.name.begins_with("Farola"):
				var y_base_farola: float = base_pos.y + (-76.0 + 86.5) * sp.scale.y
				var col := CollisionShape2D.new()
				var rect := RectangleShape2D.new()
				rect.size = Vector2(24.0 * sp.scale.x, 5.5)
				col.shape = rect
				col.position = Vector2(base_pos.x, y_base_farola - 3.5)
				cuerpo_farolas.add_child(col)
				compensacion_y = base_pos.y - (y_base_farola - 0.5 - offset_pies_y)

			if absf(sp.scale.y) > 0.001:
				var delta_local_y: float = compensacion_y / sp.scale.y
				sp.position.y -= compensacion_y
				sp.offset.y += delta_local_y
				for sub in sp.get_children():
					if sub is Node2D:
						(sub as Node2D).position.y += delta_local_y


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
	var audio: AudioStream = cancion_parque
	if audio == null and ruta_cancion_parque != "" and ResourceLoader.exists(ruta_cancion_parque):
		audio = load(ruta_cancion_parque) as AudioStream
	Estado.entrar_lugar_cerrado("parque", audio, volumen_musica_db, fade_entrada_seg)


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
	Estado.salir_a_calle(fade_salida_seg)
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -7.0)
	Estado.regresando_de_parque = true
	Transicion.cambiar_escena("res://calle_iglesia.tscn", "", 0.65)
