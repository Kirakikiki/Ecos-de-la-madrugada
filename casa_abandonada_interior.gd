extends Node2D

@export_group("Audio del lugar")
@export var cancion_casa: AudioStream = null
@export_file("*.ogg", "*.mp3", "*.wav") var ruta_cancion_casa: String = "res://audio/musica/casa_abandonada.mp3"
@export var volumen_musica_db: float = -6.0
@export var fade_entrada_seg: float = 1.0
@export var fade_salida_seg: float = 0.8
@export var fade_salida_final_seg: float = 0.6

@export_group("Llanto del nino")
@export var llanto_audio: AudioStream = null
@export_file("*.ogg", "*.mp3", "*.wav") var ruta_llanto: String = "res://audio/musica/niño_llorar.mp3"
@export var volumen_llanto_db: float = -14.0
@export var max_distance_llanto: float = 170.0
@export var atenuacion_llanto: float = 1.8

@onready var jugador: CharacterBody2D = $Aurelio
@onready var nino_sotano: Node2D = $NinoEscondido
@onready var puerta_salida: Area2D = $PuertaSalida
@onready var aviso_salida: Label = $PuertaSalida/Aviso
@onready var zona_escalera: Area2D = $ZonaEscaleraAtico
@onready var aviso_escalera: Label = $ZonaEscaleraAtico/Aviso
@onready var zona_escombros: Area2D = $ZonaEscombros
@onready var aviso_escombros: Label = $ZonaEscombros/Aviso
@onready var zona_caja: Area2D = $ZonaCajaDerecha
@onready var aviso_caja: Label = $ZonaCajaDerecha/Aviso
@onready var zona_sotano_tuberia: Area2D = $ZonaSotanoTuberia
@onready var aviso_sotano_tuberia: Label = $ZonaSotanoTuberia/Aviso
@onready var zona_sotano_esquina: Area2D = $ZonaSotanoEsquina
@onready var aviso_sotano_esquina: Label = $ZonaSotanoEsquina/Aviso
@onready var zona_nino: Area2D = $ZonaNinoSotano
@onready var aviso_nino: Label = $ZonaNinoSotano/Aviso
@onready var panel_pensamiento: PanelContainer = $Interfaz/Pensamiento
@onready var texto_pensamiento: Label = $Interfaz/Pensamiento/Texto

var _cerca_salida: bool = false
var _cerca_escalera: bool = false
var _zona_activa: String = ""
var _saliendo: bool = false
var _tiempo_escena: float = 0.0
var _tween_pensamiento: Tween = null
var _linterna_pivote: Node2D = null
var _angulo_linterna: float = deg_to_rad(28.0)
var _reproductor_llanto: AudioStreamPlayer2D = null

var _indices_notas: Dictionary = {
	"escombros": 0,
	"caja": 0,
	"tuberia": 0,
	"esquina": 0,
	"nino": 0,
}

const NOTAS_CASA := {
	"escombros": [
		"Un barril oxidado, llantas viejas y una rueda de carreta. Alguien despejó un paso estrecho hacia las escaleras de piedra.",
		"Las tablas clavadas en las ventanas impiden ver hacia el parque, pero por las rendijas se cuela el viento frío.",
	],
	"caja": [
		"Dentro de la caja de madera hay una lata vacía, migas de pan duro y un trapo manchado de barro rojizo.",
		"Es el mismo tipo de barro que aparece cerca del camino viejo... alguien estuvo trayendo comida aquí.",
	],
	"tuberia": [
		"El agua gotea sin parar sobre el charco. En el ladrillo húmedo hay cinco marcas arañadas contando los días.",
		"Humedad, oscuridad y escaleras que crujen... es exactamente el lugar que describió por la radio.",
	],
	"esquina": [
		"Bajo las raíces que rompen el muro hay una manta vieja doblada y un pequeño dibujo arrugado junto al suelo.",
		"El papel está húmedo pero aún se distingue una silueta alta sosteniendo un llavero.",
	],
	"nino": [
		"En la penumbra, pegado a la tubería y al ladrillo frío, hay alguien encogido respirando muy bajito...",
		"'¿Es usted... el de la radio? No haga ruido, por favor. Arriba se oyen pasos a veces.'",
	],
}


func _ready() -> void:
	get_tree().paused = false
	if Estado.regresando_de_atico_casa:
		Estado.regresando_de_atico_casa = false
		jugador.global_position = Vector2(256.0, 180.0)
		_angulo_linterna = deg_to_rad(152.0)

	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 560
		cam.limit_top = 0
		cam.limit_bottom = 315
		cam.zoom = Vector2(0.9, 0.9)
		cam.offset = Vector2(0.0, -14.0)

	_configurar_linterna_direccional()
	_configurar_oyente_audio()
	if Estado.noche == 5:
		_configurar_nino_sotano()
	else:
		if nino_sotano != null:
			nino_sotano.queue_free()
			nino_sotano = null
		if zona_nino != null:
			zona_nino.monitoring = false
			zona_nino.queue_free()
			zona_nino = null
	call_deferred("_ajustar_colision_pies_jugador")

	aviso_salida.hide()
	aviso_escalera.hide()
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

	zona_escalera.body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_escalera = true
			aviso_escalera.show()
	)
	zona_escalera.body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("jugador"):
			_cerca_escalera = false
			aviso_escalera.hide()
	)

	_conectar_zona(zona_escombros, aviso_escombros, "escombros")
	_conectar_zona(zona_caja, aviso_caja, "caja")
	_conectar_zona(zona_sotano_tuberia, aviso_sotano_tuberia, "tuberia")
	_conectar_zona(zona_sotano_esquina, aviso_sotano_esquina, "esquina")
	if Estado.noche == 5 and zona_nino != null:
		_conectar_zona(zona_nino, aviso_nino, "nino")

	_iniciar_ambiente()


func _configurar_nino_sotano() -> void:
	if nino_sotano == null:
		return
	var cam_n := nino_sotano.get_node_or_null("Camera2D") as Camera2D
	if cam_n != null:
		cam_n.enabled = false
	var col_n := nino_sotano.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col_n != null:
		col_n.set_deferred("disabled", true)
	var anim_n := nino_sotano.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim_n != null and anim_n.has_animation("idle"):
		anim_n.animation_finished.connect(func(_nombre: StringName) -> void:
			anim_n.play("idle")
		)
		anim_n.play("idle")
	# Oculto en la penumbra del sótano: apenas visible hasta que la linterna lo alumbre
	nino_sotano.modulate = Color(0.24, 0.27, 0.34, 0.58)


func _configurar_oyente_audio() -> void:
	if jugador == null or not is_instance_valid(jugador):
		return
	if jugador.get_node_or_null("OyenteAudio2D") != null:
		return
	var oyente: AudioListener2D = AudioListener2D.new()
	oyente.name = "OyenteAudio2D"
	jugador.add_child(oyente)
	oyente.make_current()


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
	_linterna_pivote.position = Vector2(22.0, 12.0)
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
	_actualizar_visibilidad_nino(delta)


func _actualizar_visibilidad_nino(delta: float) -> void:
	if nino_sotano == null or not is_instance_valid(nino_sotano):
		return
	var delta_pos := nino_sotano.global_position - jugador.global_position
	var dist := delta_pos.length()
	var dir_haz := Vector2(cos(_angulo_linterna), sin(_angulo_linterna))
	var alineacion := dir_haz.dot(delta_pos.normalized()) if dist > 1.0 else 1.0
	var iluminado := (jugador.global_position.y > 240.0 and dist < 120.0 and alineacion > 0.55)
	var objetivo_col := Color(0.68, 0.72, 0.78, 0.9) if iluminado else Color(0.24, 0.27, 0.34, 0.52)
	nino_sotano.modulate = nino_sotano.modulate.lerp(objetivo_col, clampf(delta * 4.5, 0.0, 1.0))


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
		if _cerca_salida:
			get_viewport().set_input_as_handled()
			_salir_a_calle_iglesia()
		elif _cerca_escalera:
			get_viewport().set_input_as_handled()
			_subir_al_atico()
		elif _zona_activa == "nino" and Estado.noche == 5:
			get_viewport().set_input_as_handled()
			_iniciar_final_nino()
		elif _zona_activa != "" and NOTAS_CASA.has(_zona_activa):
			get_viewport().set_input_as_handled()
			var lista: Array = NOTAS_CASA[_zona_activa]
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
	_iniciar_llanto_nino()


func _iniciar_llanto_nino() -> void:
	if Estado.noche != 5 or nino_sotano == null or not is_instance_valid(nino_sotano):
		return
	if _reproductor_llanto != null and is_instance_valid(_reproductor_llanto):
		return

	var audio_llanto: AudioStream = _resolver_audio_llanto()
	if audio_llanto == null:
		return

	_activar_bucle_stream(audio_llanto)
	var llanto: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	llanto.name = "LlantoNino"
	llanto.position = Vector2.ZERO
	llanto.stream = audio_llanto
	llanto.volume_db = volumen_llanto_db
	llanto.max_distance = max_distance_llanto
	llanto.attenuation = atenuacion_llanto
	llanto.process_mode = Node.PROCESS_MODE_INHERIT
	nino_sotano.add_child(llanto)
	llanto.play()
	_reproductor_llanto = llanto


func _resolver_audio_llanto() -> AudioStream:
	if llanto_audio != null:
		return llanto_audio
	if ruta_llanto != "" and ResourceLoader.exists(ruta_llanto):
		var stream: AudioStream = load(ruta_llanto) as AudioStream
		if stream != null:
			return stream
	for base_nombre: String in ["niño_llorar", "nino_llorar"]:
		for ext: String in ["ogg", "mp3", "wav"]:
			var candidata: String = "res://audio/musica/%s.%s" % [base_nombre, ext]
			if ResourceLoader.exists(candidata):
				var stream_alt: AudioStream = load(candidata) as AudioStream
				if stream_alt != null:
					return stream_alt
	push_warning("No se encontró el audio de llanto del niño: " + ruta_llanto)
	return null


func _activar_bucle_stream(audio: AudioStream) -> void:
	var mp3: AudioStreamMP3 = audio as AudioStreamMP3
	if mp3 != null:
		mp3.loop = true
	var ogg: AudioStreamOggVorbis = audio as AudioStreamOggVorbis
	if ogg != null:
		ogg.loop = true
	var wav: AudioStreamWAV = audio as AudioStreamWAV
	if wav != null:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD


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


func _desvanecer_llanto(duracion: float) -> void:
	if _reproductor_llanto == null or not is_instance_valid(_reproductor_llanto) or not _reproductor_llanto.playing:
		return
	var tween_llanto: Tween = create_tween()
	tween_llanto.tween_property(_reproductor_llanto, "volume_db", -60.0, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween_llanto.tween_callback(_reproductor_llanto.stop)


func _iniciar_final_nino() -> void:
	if _saliendo or Estado.noche != 5:
		return
	_saliendo = true
	if aviso_nino != null:
		aviso_nino.hide()
	if jugador != null and is_instance_valid(jugador):
		jugador.velocity = Vector2.ZERO
		jugador.set_physics_process(false)

	Estado.salir_a_calle(fade_salida_final_seg)
	_desvanecer_llanto(fade_salida_final_seg)
	if fade_salida_final_seg > 0.0:
		await get_tree().create_timer(fade_salida_final_seg).timeout

	Estado.detener_musica()
	Estado.detener_todos_los_efectos()
	Estado.final_actual = "final_nino"
	Estado.juego_terminado.emit("final_nino")
	Transicion.cambiar_escena("res://final_nino.tscn", "", 0.8)


func _subir_al_atico() -> void:
	if _saliendo:
		return
	_saliendo = true
	aviso_escalera.hide()
	_desvanecer_llanto(0.35)
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("pasos", -8.0)
	Transicion.cambiar_escena("res://casa_abandonada_atico.tscn", "Segundo piso", 0.55)


func _salir_a_calle_iglesia() -> void:
	if _saliendo:
		return
	_saliendo = true
	Estado.salir_a_calle(fade_salida_seg)
	_desvanecer_llanto(fade_salida_seg)
	Estado.detener_todos_los_efectos()
	Estado.reproducir_efecto("puerta", -6.0)
	Estado.regresando_de_casa_abandonada = true
	Transicion.cambiar_escena("res://calle_iglesia.tscn", "", 0.65)
