extends CharacterBody2D

const DialogoUI = preload("res://Personajes/dialogo_calle_ui.gd")

@export var id_npc: String = "camilo"
@export var nombre_mostrar: String = "Vecino"
@export var rol_mostrar: String = ""
@export var texto_aviso: String = ""
@export var ruta_sheet: String = ""
@export var escala_sprite: float = 0.20
@export var direccion_inicial: String = "abajo"
@export var patrulla_offset: Vector2 = Vector2.ZERO
@export var velocidad_patrulla: float = 20.0
@export var pausa_min: float = 2.0
@export var pausa_max: float = 3.8
@export var tiene_farol: bool = false
@export var color_farol: Color = Color(0.98, 0.72, 0.34, 1.0)
@export var energia_farol: float = 0.90
@export var modo_tragaluz: bool = false
@export var usar_z_dinamico: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var area_interaccion: Area2D = $AreaInteraccion
@onready var aviso: Label = $Aviso

var _jugador: CharacterBody2D = null
var _cerca: bool = false
var _hablando: bool = false
var _pos_a: Vector2 = Vector2.ZERO
var _pos_b: Vector2 = Vector2.ZERO
var _hacia_b: bool = true
var _timer_pausa: float = 1.2
var _tiempo_atascado: float = 0.0
var _mirando: String = "abajo"
var _reloj_anim: float = 0.0
var _paso_idx: int = 0
var _veces_hablado: int = 0
var _pose_especial: int = -1

const FILA_DIR := {
	"abajo": 0,
	"izquierda": 1,
	"derecha": 2,
	"arriba": 3,
}


func _ready() -> void:
	_asegurar_textura()
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.scale = Vector2(escala_sprite, escala_sprite)
	sprite.position = Vector2(0.0, -3.0)

	_pos_a = global_position
	_pos_b = global_position + patrulla_offset
	_mirando = direccion_inicial if FILA_DIR.has(direccion_inicial) else "abajo"
	_timer_pausa = randf_range(0.6, pausa_max)
	_aplicar_frame_idle()

	if texto_aviso == "":
		texto_aviso = "[E] Hablar con %s" % nombre_mostrar
	aviso.text = texto_aviso
	aviso.hide()

	area_interaccion.body_entered.connect(_on_body_entered)
	area_interaccion.body_exited.connect(_on_body_exited)

	if tiene_farol:
		_crear_farol()
	if modo_tragaluz:
		sprite.position = Vector2(0.0, -1.0)
		var reja := _RejaTragaluzVisual.new()
		reja.name = "RejaTragaluz"
		add_child(reja)
		queue_redraw()


func _asegurar_textura() -> void:
	if sprite.texture != null:
		return
	if ruta_sheet == "":
		return
	if ResourceLoader.exists(ruta_sheet):
		var tex := load(ruta_sheet) as Texture2D
		if tex != null:
			sprite.texture = tex
			return
	var abs_path := ProjectSettings.globalize_path(ruta_sheet)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			sprite.texture = ImageTexture.create_from_image(img)


func _crear_farol() -> void:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 96
	tex.height = 96
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)

	var luz := PointLight2D.new()
	luz.name = "LuzFarolNPC"
	luz.position = Vector2(0.0, 4.0)
	luz.color = color_farol
	luz.energy = energia_farol
	luz.texture = tex
	luz.texture_scale = 0.95
	add_child(luz)


func _draw() -> void:
	if not modo_tragaluz:
		return
	# Marco hundido de tragaluz de sótano a ras del muro con barrotes oxidados
	draw_rect(Rect2(-16.0, -18.0, 32.0, 34.0), Color(0.03, 0.03, 0.05, 0.88))
	draw_rect(Rect2(-18.0, -20.0, 36.0, 3.0), Color("241b16"))
	draw_rect(Rect2(-18.0, 14.0, 36.0, 4.0), Color("1f1713"))
	draw_rect(Rect2(-18.0, -20.0, 3.0, 38.0), Color("1c1512"))
	draw_rect(Rect2(15.0, -20.0, 3.0, 38.0), Color("1c1512"))


func _physics_process(delta: float) -> void:
	if _jugador == null:
		_jugador = get_tree().get_first_node_in_group("jugador") as CharacterBody2D

	_actualizar_orden_z()

	if modo_tragaluz:
		velocity = Vector2.ZERO
		_animar_quieto(delta)
		return

	if _hablando or DialogoUI.esta_abierto():
		velocity = Vector2.ZERO
		_mirar_hacia_jugador()
		_animar_quieto(delta)
		return

	if _cerca and _jugador != null:
		velocity = Vector2.ZERO
		_mirar_hacia_jugador()
		_animar_quieto(delta)
		return

	if patrulla_offset.length_squared() < 4.0:
		velocity = Vector2.ZERO
		_animar_quieto(delta)
		return

	if _timer_pausa > 0.0:
		_timer_pausa -= delta
		velocity = Vector2.ZERO
		_animar_quieto(delta)
		return

	var destino := _pos_b if _hacia_b else _pos_a
	var diff := destino - global_position
	if diff.length() <= 3.0:
		_hacia_b = not _hacia_b
		_timer_pausa = randf_range(pausa_min, pausa_max)
		_tiempo_atascado = 0.0
		velocity = Vector2.ZERO
		_animar_quieto(delta)
		return

	var dir := diff.normalized()
	_actualizar_direccion_mirada(dir)
	var pos_previa := global_position
	velocity = dir * velocidad_patrulla
	move_and_slide()

	if global_position.distance_to(pos_previa) < velocidad_patrulla * delta * 0.25:
		_tiempo_atascado += delta
		if _tiempo_atascado > 0.45:
			_hacia_b = not _hacia_b
			_timer_pausa = randf_range(1.0, 2.2)
			_tiempo_atascado = 0.0
	else:
		_tiempo_atascado = 0.0

	_animar_caminata(delta)


func _actualizar_orden_z() -> void:
	if not usar_z_dinamico:
		return
	var padre := get_parent()
	if padre is Node2D and (padre as Node2D).y_sort_enabled:
		return
	if _jugador == null or not is_instance_valid(_jugador):
		return
	var y_pies_npc := global_position.y + 18.0
	var y_pies_jug := _jugador.global_position.y + 18.0
	z_index = (_jugador.z_index - 1) if y_pies_npc < y_pies_jug else (_jugador.z_index + 1)


func _actualizar_direccion_mirada(dir: Vector2) -> void:
	if absf(dir.x) >= absf(dir.y):
		_mirando = "derecha" if dir.x > 0.0 else "izquierda"
	else:
		_mirando = "abajo" if dir.y > 0.0 else "arriba"


func _mirar_hacia_jugador() -> void:
	if _jugador == null or not is_instance_valid(_jugador):
		return
	var d := _jugador.global_position - global_position
	if d.length_squared() > 1.0:
		_actualizar_direccion_mirada(d)


func _aplicar_frame_idle() -> void:
	if _pose_especial >= 0:
		sprite.frame = _pose_especial
		return
	var fila: int = int(FILA_DIR.get(_mirando, 0))
	if fila == 0 and id_npc == "gaspar":
		sprite.frame = 2 # Sosteniendo el farol encendido
	else:
		sprite.frame = fila * 4


func _animar_quieto(delta: float) -> void:
	_reloj_anim += delta
	if _pose_especial >= 0:
		sprite.frame = _pose_especial
		return
	var fila: int = int(FILA_DIR.get(_mirando, 0))
	if fila == 0:
		if id_npc == "ernesto" and fmod(_reloj_anim, 5.0) > 3.6:
			sprite.frame = 3 # Muestra su canasta de pan recién horneado
		elif id_npc == "gaspar":
			sprite.frame = 2 if fmod(_reloj_anim, 4.4) < 3.4 else 0
		else:
			sprite.frame = 0 if fmod(_reloj_anim, 3.2) < 2.6 else 2
	else:
		sprite.frame = fila * 4


func _animar_caminata(delta: float) -> void:
	_reloj_anim += delta
	if _reloj_anim >= 0.17:
		_reloj_anim = 0.0
		_paso_idx = (_paso_idx + 1) % 4
	var fila: int = int(FILA_DIR.get(_mirando, 0))
	if fila == 0 and id_npc in ["ernesto", "rosa", "gaspar", "marta", "andres", "encapuchado", "nino_tragaluz"]:
		# En las hojas del documento el frame 3 frontal es saludo/pose especial; usamos 0-1-2-1 para caminar de frente
		const CICLO_FRENTE := [0, 1, 2, 1]
		sprite.frame = CICLO_FRENTE[_paso_idx]
	else:
		sprite.frame = fila * 4 + _paso_idx


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		_jugador = body as CharacterBody2D
		_cerca = true
		if not DialogoUI.esta_abierto():
			aviso.text = texto_aviso
			aviso.show()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		_cerca = false
		aviso.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not _cerca or _hablando or get_tree().paused or DialogoUI.esta_abierto():
		return
	if event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		_iniciar_conversacion()


func _iniciar_conversacion() -> void:
	_hablando = true
	aviso.hide()
	Estado.interactuo_en_calle = true

	if not modo_tragaluz:
		_mirar_hacia_jugador()

	# Gesto característico durante la conversación según el personaje
	if id_npc == "encapuchado":
		_mirando = "abajo"
		_pose_especial = 3 # Mano enguantada levantada en silencio, tal como vio Gaspar bajo la farola 7
		Estado.reproducir_efecto("pasos", -16.0)
	elif id_npc == "ernesto" and _mirando == "abajo":
		_pose_especial = 3
	elif id_npc == "gaspar" and _mirando == "abajo":
		_pose_especial = 2
	elif id_npc == "rosa" and _mirando == "abajo" and _veces_hablado == 0:
		_pose_especial = 3
	_aplicar_frame_idle()

	var lineas := _obtener_lineas_dialogo()
	_veces_hablado += 1

	var ui = DialogoUI.obtener(get_tree())
	ui.mostrar_dialogo(nombre_mostrar, rol_mostrar, lineas, _jugador)
	await ui.dialogo_cerrado

	_pose_especial = -1
	_hablando = false
	_aplicar_frame_idle()
	if _cerca and not get_tree().paused:
		aviso.show()


func _obtener_lineas_dialogo() -> Array[String]:
	var n: int = int(Estado.noche)
	var turno: int = _veces_hablado % 2

	match id_npc:
		"ernesto":
			if n <= 1:
				if turno == 0:
					return [
						"Buenas madrugadas, don Aurelio. Recién saqué los cuarenta panes del horno y salí a sacudirme el calor.",
						"Ahí junto a la puerta dejé el canasto tapado con un paño limpio. Cuando aclara nunca queda ni una miga, aunque hace años que nadie entra a comprar."
					]
				return [
					"En el cuarto del fondo tengo un radio viejo sintonizado en su frecuencia. Acompaña bastante mientras amaso.",
					"A veces, cerca de las seis, todavía juraría que suenan las campanas allá arriba en la iglesia."
				]
			elif n == 2:
				return [
					"Otra vez amaneció vacío el canasto de afuera, locutor. Quien pasa por él ni siquiera roza el picaporte.",
					"Dobla el trapo blanco con cuidado antes de irse… como si agradeciera en silencio."
				]
			elif n == 3:
				if turno == 0:
					return [
						"Hoy sí me quedé intranquilo al barrer la entrada, Aurelio. Dejaron greda rojiza pegada en todo el escalón.",
						"Ese barro solo baja del camino viejo, pasando la iglesia. Alcancé a ver de reojo un bulto apurado cargando un costal grande."
					]
				return [
					"Uno en este pueblo aprendió a bajar la persiana y no preguntar de más… pero de noche la conciencia pesa."
				]
			else:
				return [
					"Sigo dejando pan tibio cada madrugada, locutor. No sé quién lo recoge, pero si mantiene con vida a alguien encerrado en este frío, no voy a cerrar el horno hoy.",
					"Cuídese cuando cruce la avenida; la niebla está más espesa del otro lado."
				]

		"gaspar":
			if n <= 1:
				if turno == 0:
					return [
						"Qué tal, locutor. Vengo cerrando el conteo del alumbrado con la libreta: ochenta y nueve encendidas apenas.",
						"Los filamentos están intactos. Alguien abre las cajas y baja la cuchilla a mano, como oscureciendo un corredor."
					]
				return [
					"La primera que cayó fue la farola siete, allá pasando el cruce rumbo a la casa vieja. Si se asoma por ahí, no vaya sin linterna."
				]
			elif n == 2:
				return [
					"Revisé de cerca los registros eléctricos y las palancas ni polvo tienen, don Aurelio.",
					"En el poste siete quedó una muesca limpia de fierro a media altura. Apenas cae la luz en ese tramo se oyen pasos tirando hacia el monte."
				]
			elif n == 3:
				return [
					"Veinte años cargando este manojo municipal y nunca me pesó tanto en el cinturón.",
					"Créame una cosa: hay esquinas de este pueblo donde cuando queda una luz prendida, al otro día falta alguien en su casa."
				]
			else:
				if turno == 0:
					return [
						"Al fondo del camino viejo ya no vuelvo a entrar solo, locutor. El tipo alto que espié bajo la farola siete ni tropezaba en lo oscuro.",
						"Se quedó quieto mirando fijo el reloj de la torre, como midiendo la hora, antes de perderse entre las cercas."
					]
				return [
					"Me quedo vigilando las farolas de esta avenida principal. Al menos acá todavía llega la luz de su emisora."
				]

		"rosa":
			if n <= 1:
				if turno == 0:
					return [
						"Mire allá arriba, Aurelio… las tres y doce clavadas desde aquella madrugada del apagón grande.",
						"Cuando volvió la luz ya había puertas abiertas y vecinos que nunca aparecieron. Y todos cerramos las cortinas sin preguntar."
					]
				return [
					"Por eso salgo a caminar frente al atrio cuando no pego el ojo. Adentro de mi casa el silencio suena igualito a esa noche."
				]
			elif n == 2:
				return [
					"Desde mi balcón se ven cruzar sombras apuradas rumbo al terreno clausurado del fondo.",
					"Nadie dice nada en voz alta, mijo, pero esta semana el pueblo volvió a oler al mismo miedo de hace años."
				]
			elif n == 3:
				return [
					"Estuve revolviendo mi lata de recortes viejos y saqué aquella fotografía tomada justo antes del apagón.",
					"Mírela bien si da con ella: al fondo de esta misma acera ya salía alguien parado junto a la cerca de la casa abandonada."
				]
			else:
				return [
					"Treinta y un nombres callados durante años, locutor… Qué vergüenza cargamos encima los viejos de esta cuadra.",
					"Ojalá usted sí logre que este reloj vuelva a caminar algún día."
				]

		"marta":
			if Estado.marta_confrontada or n >= 5:
				if turno == 0:
					return [
						"No me mire con esos ojos, locutor. Vine al altar porque ya no me quedan fuerzas ni para llorar en mi casa.",
						"Usted no sabe lo que cuesta criar sola bajo este techo… que un muchacho cometa errores por miedo no lo vuelve un monstruo."
					]
				return [
					"Por lo que más quiera, no revuelva más detrás de la casa vieja. Solo quiero evitar que una desgracia termine peor."
				]
			elif n >= 3:
				if turno == 0:
					return [
						"Sigo sin pegar el ojo, don Aurelio. Fui a preguntar por el taller y todos bajan la mirada cuando paso.",
						"Si alguien le nombra la propiedad vieja de mi familia al final de la calle… ni pierda tiempo allá, eso lleva años clausurado con tablas."
					]
				return [
					"Prendí dos velas junto al altar. Prométame que si sabe algo me lo dirá a mí antes que a nadie."
				]
			else:
				if turno == 0:
					return [
						"Ay, usted es la voz de la radio… Vine a rezar un momento porque mi casa vacía se me hace eterna esperando a mi hijo.",
						"Por favor, no diga su nombre al aire ni llame a las autoridades todavía; en este pueblo enseguida inventan infamias."
					]
				return [
					"Él no es mal muchacho, ¿sabe? Seguro se asustó por algo y pronto toca la puerta."
				]

		"andres":
			if n <= 2:
				if turno == 0:
					return [
						"…¿Se le perdió algo, señor? Solo vine al parque a tomar aire frío lejos de las ventanas chismosas.",
						"No me alumbre la ropa con esa linterna. El barro de los zapatos me lo hice caminando cerca de la reja, nada más."
					]
				return [
					"A esta hora es mejor que cada quien siga su camino y no ande metiendo la nariz en terrenos cerrados."
				]
			elif n == 3:
				return [
					"¿Usted es el locutor que deja el micrófono abierto toda la madrugada? Mi vieja no apaga nunca ese aparato.",
					"En el taller de carpintería hablan demasiado… nadie vio lo que pasó en el callejón, así que deje de buscar fantasmas."
				]
			else:
				if turno == 0:
					return [
						"Todavía huelo a aserrín húmedo y ya siento que media cuadra me sigue los pasos.",
						"Escúcheme bien: mientras las farolas del fondo sigan muertas, más le vale no acercarse a las tablas traseras de ninguna casa vieja."
					]
				return [
					"Yo no quería hacerle daño a nadie… solo necesitaba tiempo para pensar sin que todo se viniera abajo. Déjeme solo."
				]

		"encapuchado":
			if n <= 2:
				return [
					"(Bajo la capucha no se distingue ni un rasgo. Levanta despacio una mano enguantada desde la penumbra, midiéndote en silencio).",
					"Aurelio: Se quedó clavado junto al tramo sin luz mirando hacia el reloj de la torre… igual que en el relato de Gaspar."
				]
			else:
				return [
					" Voz hueca: Tres y doce… En este callejón el que alumbra demasiado termina quedándose a oscuras, locutor.",
					"(El tintineo seco de un aro metálico se apaga un paso atrás entre la bruma fría)."
				]

		"nino_tragaluz":
			if n <= 2:
				return [
					"(Detrás de los barrotes bajos del tragaluz se encoge un niño temblando de frío; al ver la luz retrocede asustado hacia el rincón húmedo).",
					"Niño (susurro): ¡Shhh…! Si pisa fuerte arriba va a bajar… El hierro de esta ventanita está clavado por dentro, busque pruebas antes de que me oiga."
				]
			else:
				return [
					"Niño (susurro): ¿Señor… es usted el de la radio? ¡No haga ruido! Aquí huele a tierra mojada y a pan tibio…",
					"Niño (susurro): La escalera sube hacia atrás, donde pusieron latas y una tranca con llave… no me deje solo cuando amanezca."
				]

		# ----------------- NPCS DE AMBIENTACION (AJENOS AL CASO) -----------------
		"camilo":
			if turno == 0:
				return [
					"Buenas noches, don Aurelio. Aquí dándole escoba a las hojas secas antes de que el rocío las pegue al adoquín.",
					"Lo escucho todas las madrugadas con un radiecito a pilas en el bolsillo del abrigo. Ponga algún bolero viejo mañana, ¿sí?"
				]
			return [
				"Con esta humedad las rodillas avisan lluvia mejor que cualquier pronóstico.",
				"Antes pasaba el camión lechero a las cuatro en punto haciendo sonar las cantinas; ahora la calle es toda nuestra."
			]

		"lucia":
			if turno == 0:
				return [
					"¡Hola, locutor! Reconocería esa voz en cualquier esquina; en la guardia del dispensario siempre dejamos puesta su emisora.",
					"Acabo de entregar el turno de urgencias y sin este termo de café cargado no llego despierta a mi casa."
				]
			return [
				"Tenga cuidado si va a cruzar la avenida: ese semáforo lleva días echando chispas y los autos pasan como alma que lleva el diablo.",
				"Abríguese bien la garganta, que sin locutor la madrugada se hace larguísima."
			]

		"julian":
			if turno == 0:
				return [
					"Qué frío pela, ¿verdad, maestro? Estoy esperando la camioneta de los diarios provinciales, que con la neblina siempre llega atrasada.",
					"Ya casi nadie lee papel impreso, pero media docena de jubilados me reclaman si no les tiro el periódico por debajo de la puerta antes de las cinco."
				]
			return [
				"Lo bueno de repartir de madrugada es caminar sin empujones. Solo nos cruzamos los gatos, el panadero y los trasnochados como usted."
			]

		"mateo":
			if turno == 0:
				return [
					"Buenas, jefe. Me vine un rato al parque porque en mi pensión las paredes son de cartón y si rasgueo dos acordes me golpean el techo con una escoba.",
					"Acá junto a la fuente el agua cayendo marca un compás lentísimo… ideal para anotar letras en la libreta."
				]
			return [
				"Alguna madrugada de estas le llevo un casete grabado a la cabina para que suene algo de guitarra acústica entre llamada y llamada."
			]

		"ines":
			if turno == 0:
				return [
					"Paz y bien, hijo. Paso cada madrugada despabilando los pabilos de cera antes de que el aire frío de los vitrales los apague.",
					"El padre duerme pesado, así que yo vigilo que nunca falte una llama encendida para el que necesite sentarse en silencio."
				]
			return [
				"Cuesta un mundo limpiar el hollín de estos candelabros antiguos, pero la iglesia vacía tiene una calma que no se halla afuera."
			]

	return ["Buenas madrugadas, locutor. Hace demasiado frío para andar despierto a estas horas."]


class _RejaTragaluzVisual extends Node2D:
	func _draw() -> void:
		# Parte baja tapada por el muro/alféizar de piedra y barrotes de hierro oxidado frente al niño
		draw_rect(Rect2(-18.0, 5.0, 36.0, 16.0), Color("191412"))
		draw_rect(Rect2(-19.0, 4.0, 38.0, 3.0), Color("2b211c"))
		for bx in [-11.0, -4.0, 3.0, 10.0]:
			draw_line(Vector2(bx, -19.0), Vector2(bx, 5.0), Color("120e0d"), 2.2)
			draw_line(Vector2(bx - 0.5, -19.0), Vector2(bx - 0.5, 5.0), Color("362822"), 1.0)
		# Tablón cruzado semi-astillado
		draw_line(Vector2(-17.0, -4.0), Vector2(17.0, -1.0), Color("2e2017"), 3.0)
		draw_line(Vector2(-17.0, -5.0), Vector2(17.0, -2.0), Color("453022"), 1.0)
