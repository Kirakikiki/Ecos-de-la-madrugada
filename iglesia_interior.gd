extends Node2D

@export_group("Audio del lugar")
@export var cancion_iglesia: AudioStream = null
@export_file("*.mp3", "*.ogg", "*.wav") var ruta_cancion_iglesia: String = "res://audio/musica/noche_iglesia.mp3"
@export var volumen_musica_db: float = -6.0
@export var fade_entrada_seg: float = 1.0
@export var fade_salida_seg: float = 0.8

@onready var jugador: CharacterBody2D = $Aurelio
@onready var zona_altar: Area2D = $ZonaAltar
@onready var aviso_altar: Label = $ZonaAltar/Aviso
@onready var puerta_salida: Area2D = $PuertaSalida
@onready var aviso_salida: Label = $PuertaSalida/Aviso
@onready var panel_pensamiento: PanelContainer = $Interfaz/Pensamiento
@onready var texto_pensamiento: Label = $Interfaz/Pensamiento/Texto

var _cerca_altar: bool = false
var _cerca_salida: bool = false
var _saliendo: bool = false
var _tiempo_escena: float = 0.0
var _indice_nota: int = 0
var _tween_pensamiento: Tween = null

const NOTAS_ALTAR := [
	"El libro mayor del altar quedó abierto donde arrancaron una hoja… En el margen alguien apretó el lápiz: «3:12, no mires hacia atrás».",
	"Arriba, detrás del rosetón, truenan secos los dientes del reloj grande, trabados como si alguien hubiera metido un hierro en la maquinaria.",
]


func _ready() -> void:
	get_tree().paused = false
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 440
		cam.limit_top = 0
		cam.limit_bottom = 240

	var linterna := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna != null:
		linterna.enabled = true
		linterna.energy = 0.8

	call_deferred("_ajustar_colision_pies_jugador")

	aviso_altar.hide()
	aviso_salida.hide()
	texto_pensamiento.add_theme_font_override("font", preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf"))
	panel_pensamiento.hide()

	zona_altar.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_altar = true
			aviso_altar.show()
	)
	zona_altar.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_altar = false
			aviso_altar.hide()
	)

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

	_iniciar_ambiente()
	if is_instance_valid(HudPa) and HudPa.has_method("refrescar"):
		HudPa.refrescar(false)


func _process(delta: float) -> void:
	_tiempo_escena += delta


func _ajustar_colision_pies_jugador() -> void:
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44.0, 14.0)
	col.shape = rect
	col.scale = Vector2.ONE
	col.position = Vector2(0.0, 62.0)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo or _tiempo_escena <= 0.35:
		return
	if event.is_action_pressed("interactuar"):
		if _cerca_salida:
			get_viewport().set_input_as_handled()
			_salir_a_calle_iglesia()
		elif _cerca_altar:
			get_viewport().set_input_as_handled()
			_mostrar_pensamiento(NOTAS_ALTAR[_indice_nota])
			_indice_nota = (_indice_nota + 1) % NOTAS_ALTAR.size()


func _iniciar_ambiente() -> void:
	var audio: AudioStream = cancion_iglesia
	if audio == null and ruta_cancion_iglesia != "" and ResourceLoader.exists(ruta_cancion_iglesia):
		audio = load(ruta_cancion_iglesia) as AudioStream
	Estado.entrar_lugar_cerrado("iglesia", audio, volumen_musica_db, fade_entrada_seg)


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
	Estado.reproducir_efecto("puerta", -6.0)
	Estado.regresando_de_interior_iglesia = true
	Transicion.cambiar_escena("res://calle_iglesia.tscn", "", 0.65)
