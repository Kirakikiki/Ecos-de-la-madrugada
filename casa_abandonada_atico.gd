extends Node2D

@export_group("Audio del lugar")
@export var cancion_casa: AudioStream = null
@export_file("*.ogg", "*.mp3", "*.wav") var ruta_cancion_casa: String = "res://audio/musica/casa_abandonada.mp3"
@export var volumen_musica_db: float = -6.0
@export var fade_entrada_seg: float = 1.0

@onready var jugador: CharacterBody2D = $Aurelio
@onready var escalera_bajada: Area2D = $EscaleraBajada
@onready var aviso_bajada: Label = $EscaleraBajada/Aviso
@onready var zona_cama: Area2D = $ZonaCamaEspejo
@onready var aviso_cama: Label = $ZonaCamaEspejo/Aviso
@onready var zona_bici: Area2D = $ZonaBicicleta
@onready var aviso_bici: Label = $ZonaBicicleta/Aviso
@onready var zona_armario: Area2D = $ZonaArmario
@onready var aviso_armario: Label = $ZonaArmario/Aviso
@onready var zona_baul: Area2D = $ZonaBaul
@onready var aviso_baul: Label = $ZonaBaul/Aviso
@onready var zona_puerta_izq: Area2D = $ZonaPuertaIzq
@onready var aviso_puerta_izq: Label = $ZonaPuertaIzq/Aviso
@onready var panel_pensamiento: PanelContainer = $Interfaz/Pensamiento
@onready var texto_pensamiento: Label = $Interfaz/Pensamiento/Texto

var _cerca_bajada: bool = false
var _zona_activa: String = ""
var _saliendo: bool = false
var _tiempo_escena: float = 0.0
var _tween_pensamiento: Tween = null
var _linterna_pivote: Node2D = null
var _angulo_linterna: float = deg_to_rad(152.0)

var _indices_notas: Dictionary = {
	"cama": 0,
	"bici": 0,
	"armario": 0,
	"baul": 0,
	"puerta": 0,
}

const NOTAS_ATICO := {
	"cama": [
		"Un colchón manchado de humedad y un espejo partido contra la pared. En la mesita quedó una lata vacía.",
		"La habitación parece abandonada hace años, pero las pisadas en el polvo frente a la cama son recientes.",
	],
	"bici": [
		"Una bicicleta pequeña cubierta de óxido y telarañas. Los pedales aún giran con un chirrido seco.",
		"Alguien la escondió aquí arriba junto a las latas vacías.",
	],
	"armario": [
		"Ropa vieja colgada entre polillas y madera podrida. En el fondo del cajón hay una libreta arrancada.",
		"La puerta del armario quedó entreabierta a las apuradas.",
	],
	"baul": [
		"Un baúl antiguo rebosante de papeles amarillentos, cartas sin enviar y recortes sobre el apagón de las 3:12.",
		"Varias hojas tienen nombres tachados con tinta oscura.",
	],
	"puerta": [
		"La puerta de madera está trabada por fuera. No cede ni un milímetro.",
		"Al golpearla solo responde el eco hueco de los tablones.",
	],
}


func _ready() -> void:
	get_tree().paused = false
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 560
		cam.limit_top = 0
		cam.limit_bottom = 315
		cam.zoom = Vector2(0.9, 0.9)
		cam.offset = Vector2(0.0, -14.0)

	_configurar_linterna_direccional()
	call_deferred("_ajustar_colision_pies_jugador")

	aviso_bajada.hide()
	texto_pensamiento.add_theme_font_override("font", preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf"))
	panel_pensamiento.hide()

	escalera_bajada.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_bajada = true
			aviso_bajada.show()
	)
	escalera_bajada.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_bajada = false
			aviso_bajada.hide()
	)

	_conectar_zona(zona_cama, aviso_cama, "cama")
	_conectar_zona(zona_bici, aviso_bici, "bici")
	_conectar_zona(zona_armario, aviso_armario, "armario")
	_conectar_zona(zona_baul, aviso_baul, "baul")
	_conectar_zona(zona_puerta_izq, aviso_puerta_izq, "puerta")

	_iniciar_ambiente()


func _configurar_linterna_direccional() -> void:
	var linterna_base := jugador.get_node_or_null("Linterna") as PointLight2D
	if linterna_base != null:
		linterna_base.enabled = true
		linterna_base.color = Color(1.0, 0.9, 0.72, 1.0)
		linterna_base.energy = 0.55
		linterna_base.texture_scale = 0.65

	_linterna_pivote = Node2D.new()
	_linterna_pivote.name = "LinternaDireccional"
	_linterna_pivote.z_index = 2
	_linterna_pivote.position = Vector2(-22.0, 12.0)
	_linterna_pivote.rotation = _angulo_linterna
	jugador.add_child(_linterna_pivote)

	if ResourceLoader.exists("res://assets/investigacion/casa_abandonada/linterna_mano.png"):
		var spr := Sprite2D.new()
		spr.texture = load("res://assets/investigacion/casa_abandonada/linterna_mano.png")
		spr.scale = Vector2(2.3, 2.3)
		spr.position = Vector2(12.0, 0.0)
		_linterna_pivote.add_child(spr)

	var haz_vis := Polygon2D.new()
	haz_vis.polygon = PackedVector2Array([
		Vector2(24.0, -5.0),
		Vector2(305.0, -118.0),
		Vector2(305.0, 118.0),
		Vector2(24.0, 5.0),
	])
	haz_vis.vertex_colors = PackedColorArray([
		Color(1.0, 0.93, 0.72, 0.24),
		Color(1.0, 0.88, 0.62, 0.0),
		Color(1.0, 0.88, 0.62, 0.0),
		Color(1.0, 0.93, 0.72, 0.24),
	])
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	haz_vis.material = mat
	_linterna_pivote.add_child(haz_vis)

	if ResourceLoader.exists("res://assets/investigacion/casa_abandonada/linterna_cono.png"):
		var luz_cono := PointLight2D.new()
		luz_cono.name = "HazConoLuz"
		luz_cono.position = Vector2(22.0, 0.0)
		luz_cono.color = Color(1.0, 0.91, 0.68, 1.0)
		luz_cono.energy = 2.05
		luz_cono.texture = load("res://assets/investigacion/casa_abandonada/linterna_cono.png")
		luz_cono.texture_scale = 3.2
		_linterna_pivote.add_child(luz_cono)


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


func _process(delta: float) -> void:
	_tiempo_escena += delta
	_actualizar_linterna(delta)


func _actualizar_linterna(delta: float) -> void:
	if _linterna_pivote == null:
		return
	var objetivo_ang := _angulo_linterna
	if jugador.velocity.length() > 4.0:
		objetivo_ang = jugador.velocity.angle()
	elif "mirando" in jugador:
		match str(jugador.mirando):
			"derecha":
				objetivo_ang = deg_to_rad(18.0)
			"izquierda":
				objetivo_ang = deg_to_rad(162.0)
			"arriba":
				objetivo_ang = deg_to_rad(-90.0)
			"abajo":
				objetivo_ang = deg_to_rad(32.0) if _linterna_pivote.position.x >= 0.0 else deg_to_rad(148.0)

	_angulo_linterna = lerp_angle(_angulo_linterna, objetivo_ang, clampf(delta * 10.0, 0.0, 1.0))
	_linterna_pivote.rotation = _angulo_linterna

	var lado_x := 22.0 if cos(_angulo_linterna) >= -0.15 else -22.0
	_linterna_pivote.position.x = lerpf(_linterna_pivote.position.x, lado_x, clampf(delta * 12.0, 0.0, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo or _tiempo_escena <= 0.35:
		return
	if event.is_action_pressed("interactuar"):
		if _cerca_bajada:
			get_viewport().set_input_as_handled()
			_bajar_a_planta_baja()
		elif _zona_activa != "" and NOTAS_ATICO.has(_zona_activa):
			get_viewport().set_input_as_handled()
			var lista: Array = NOTAS_ATICO[_zona_activa]
			var idx: int = int(_indices_notas.get(_zona_activa, 0))
			_mostrar_pensamiento(str(lista[idx]))
			_indices_notas[_zona_activa] = (idx + 1) % lista.size()


func _iniciar_ambiente() -> void:
	if Estado.noche != 5:
		return
	var audio_casa: AudioStream = cancion_casa
	if audio_casa == null and ruta_cancion_casa != "" and ResourceLoader.exists(ruta_cancion_casa):
		audio_casa = load(ruta_cancion_casa) as AudioStream
	Estado.entrar_lugar_cerrado("casa_abandonada", audio_casa, volumen_musica_db, fade_entrada_seg)


func _mostrar_pensamiento(texto: String) -> void:
	if _tween_pensamiento != null and _tween_pensamiento.is_running():
		_tween_pensamiento.kill()
	texto_pensamiento.text = texto
	panel_pensamiento.modulate.a = 1.0
	panel_pensamiento.show()
	_tween_pensamiento = create_tween()
	_tween_pensamiento.tween_interval(4.0)
	_tween_pensamiento.tween_property(panel_pensamiento, "modulate:a", 0.0, 0.5)
	_tween_pensamiento.tween_callback(panel_pensamiento.hide)


func _bajar_a_planta_baja() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_bajada.hide()
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("pasos", -8.0)
	Estado.regresando_de_atico_casa = true
	Transicion.cambiar_escena("res://casa_abandonada_interior.tscn", "", 0.55)
