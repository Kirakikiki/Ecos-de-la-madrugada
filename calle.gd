extends Node2D

const COLORES_AUTOS := [
	Color("5d6b4d"),
	Color("3c4f6b"),
	Color("823838"),
	Color("8c6f32"),
	Color("4f4363"),
]

# Exactamente la misma avenida de 12 tiles (192 px: x=944..1136) y 4 carriles que en reto_cruce
const CARRILES_AMBIENTE := [
	{"x": 968.0,  "dir": 1.0,  "vel_min": 130.0, "vel_max": 158.0},
	{"x": 1016.0, "dir": -1.0, "vel_min": 145.0, "vel_max": 175.0},
	{"x": 1064.0, "dir": 1.0,  "vel_min": 152.0, "vel_max": 182.0},
	{"x": 1112.0, "dir": -1.0, "vel_min": 135.0, "vel_max": 162.0},
]

var _autos_ambiente: Node2D = null
var _semaforo_ambiente: _SemaforoAmbiente = null
var _luz_semaforo: PointLight2D = null
var _timers_autos: Array[float] = [0.2, 0.6, 1.0, 0.45]
var _timer_semaforo: float = 0.0
var _tex_luz: Texture2D = null
var _jugador_ref: Node2D = null
var _postes_farola: Array[Dictionary] = []


func _ready() -> void:
	Estado.calle_actual = "principal"
	if Estado.esta_en_lugar_cerrado():
		Estado.salir_a_calle(0.8)
	_iniciar_viento_ambiente()
	_jugador_ref = get_tree().get_first_node_in_group("jugador") as Node2D
	if Estado.regresando_de_iglesia:
		Estado.regresando_de_iglesia = false
		if _jugador_ref != null:
			_jugador_ref.global_position = Vector2(852.0, 170.0)
	call_deferred("_ajustar_colision_pies_jugador")
	_separar_postes_farola()
	_iniciar_trafico_cruce_ambiente()
	_actualizar_profundidad_postes()
	_mostrar_nota_pista_guardada() # si acaba de ganar un reto, muestra la nota del diario
	if is_instance_valid(HudPa) and HudPa.has_method("refrescar"):
		HudPa.refrescar(false)


func _process(delta: float) -> void:
	_actualizar_trafico_ambiente(delta)
	_actualizar_profundidad_postes()


func _ajustar_colision_pies_jugador() -> void:
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	if jugador == null:
		return
	_jugador_ref = jugador
	jugador.z_index = 2
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.limit_left = 0
		cam.limit_right = 1180
		cam.limit_bottom = 398
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44.0, 14.0)
	col.shape = rect
	col.scale = Vector2.ONE
	col.position = Vector2(0.0, 62.0)
	_actualizar_profundidad_postes()


func _separar_postes_farola() -> void:
	var lampara := get_node_or_null("Lampara") as TileMapLayer
	if lampara == null or lampara.tile_set == null:
		return
	lampara.collision_enabled = false
	var celdas := lampara.get_used_cells()
	if celdas.is_empty():
		return

	# Agrupa las columnas de cada farola individual
	var grupos: Dictionary = {}
	for celda in celdas:
		var clave_poste: int = int(floor(float(celda.x) / 10.0))
		if not grupos.has(clave_poste):
			grupos[clave_poste] = []
		grupos[clave_poste].append(celda)

	var tam_tile := Vector2(lampara.tile_set.tile_size)
	var indice := 0
	for clave in grupos.keys():
		var capa_poste := TileMapLayer.new()
		capa_poste.name = "PosteFarola_%d" % indice
		capa_poste.position = lampara.position
		capa_poste.scale = lampara.scale
		capa_poste.tile_set = lampara.tile_set
		capa_poste.collision_enabled = false
		capa_poste.z_index = 4

		var min_x := 1000000
		var max_x := -1000000
		var max_y := -1000000
		for c in grupos[clave]:
			var celda_pos: Vector2i = c
			var src_id := lampara.get_cell_source_id(celda_pos)
			var atlas := lampara.get_cell_atlas_coords(celda_pos)
			var alt := lampara.get_cell_alternative_tile(celda_pos)
			capa_poste.set_cell(celda_pos, src_id, atlas, alt)
			min_x = mini(min_x, celda_pos.x)
			max_x = maxi(max_x, celda_pos.x)
			max_y = maxi(max_y, celda_pos.y)
		add_child(capa_poste)

		# Base visual real del pie del poste en el suelo
		var izq := lampara.map_to_local(Vector2i(min_x, max_y))
		var der := lampara.map_to_local(Vector2i(max_x, max_y))
		var base_local := (izq + der) * 0.5 + Vector2(0.0, tam_tile.y * 0.5 + 1.5)
		var base_global := lampara.to_global(base_local)

		# Colisión compacta exactamente en el pie del pedestal (permite pasar por detrás sin chocar en el tubo)
		var cuerpo := StaticBody2D.new()
		cuerpo.global_position = Vector2(base_global.x, base_global.y - 4.0)
		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(13.0, 6.0)
		col.shape = rect
		cuerpo.add_child(col)
		add_child(cuerpo)

		_postes_farola.append({"nodo": capa_poste, "y_corte": base_global.y - 0.5})
		indice += 1

	# Limpia solo los tiles del contenedor original para conservar las luces PointLight2D hijas
	lampara.clear()


func _actualizar_profundidad_postes() -> void:
	if _jugador_ref == null:
		_jugador_ref = get_tree().get_first_node_in_group("jugador") as Node2D
		if _jugador_ref == null:
			return
	# Posición Y exacta de la suela de los zapatos de Aurelio en coordenadas globales
	var y_pies: float = _jugador_ref.global_position.y + 69.0 * _jugador_ref.scale.y
	for item in _postes_farola:
		var poste := item["nodo"] as TileMapLayer
		if poste != null and is_instance_valid(poste):
			poste.z_index = 4 if y_pies < float(item["y_corte"]) else 1
	if _semaforo_ambiente != null and is_instance_valid(_semaforo_ambiente):
		_semaforo_ambiente.z_index = 4 if y_pies < 188.0 else 1


func _iniciar_viento_ambiente() -> void:
	if get_node_or_null("VientoAmbiente") != null:
		return
	if ResourceLoader.exists("res://audio/efectos_dialogos/viento.mp3"):
		var viento := AudioStreamPlayer.new()
		viento.name = "VientoAmbiente"
		var st = load("res://audio/efectos_dialogos/viento.mp3")
		if st is AudioStreamMP3:
			st.loop = true
		viento.stream = st
		viento.volume_db = -11.0
		viento.finished.connect(viento.play)
		add_child(viento)
		viento.play()


func _iniciar_trafico_cruce_ambiente() -> void:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	_tex_luz = tex

	_autos_ambiente = Node2D.new()
	_autos_ambiente.name = "TraficoCruceAmbiente"
	_autos_ambiente.z_index = 2
	add_child(_autos_ambiente)

	# Semáforo dañado en la esquina redondeada del andén superior, junto al paso peatonal real
	_semaforo_ambiente = _SemaforoAmbiente.new()
	_semaforo_ambiente.position = Vector2(924.0, 188.0)
	_semaforo_ambiente.z_index = 4
	add_child(_semaforo_ambiente)

	var cuerpo_sem := StaticBody2D.new()
	cuerpo_sem.position = Vector2(924.0, 184.5)
	var col_sem := CollisionShape2D.new()
	var rect_sem := RectangleShape2D.new()
	rect_sem.size = Vector2(10.0, 6.0)
	col_sem.shape = rect_sem
	cuerpo_sem.add_child(col_sem)
	add_child(cuerpo_sem)

	_luz_semaforo = PointLight2D.new()
	_luz_semaforo.position = Vector2(926.0, 142.0)
	_luz_semaforo.texture = _tex_luz
	_luz_semaforo.color = Color(1.0, 0.2, 0.15)
	_luz_semaforo.energy = 1.4
	_luz_semaforo.texture_scale = 1.0
	add_child(_luz_semaforo)

	for i in CARRILES_AMBIENTE.size():
		_spawnear_auto_ambiente(i, randf_range(40.0, 320.0))


func _actualizar_trafico_ambiente(delta: float) -> void:
	if _autos_ambiente == null:
		return

	_timer_semaforo -= delta
	if _timer_semaforo <= 0.0:
		_timer_semaforo = randf_range(0.08, 0.26)
		var est := randi() % 4
		_semaforo_ambiente.estado = est
		_semaforo_ambiente.chispa = randf() < 0.35
		_semaforo_ambiente.queue_redraw()
		match est:
			0:
				_luz_semaforo.color = Color(1.0, 0.18, 0.12)
				_luz_semaforo.energy = 1.5
			1:
				_luz_semaforo.color = Color(1.0, 0.75, 0.15)
				_luz_semaforo.energy = 1.3
			2:
				_luz_semaforo.color = Color(1.0, 0.45, 0.12)
				_luz_semaforo.energy = 1.7
			_:
				_luz_semaforo.energy = 0.0

	for i in CARRILES_AMBIENTE.size():
		_timers_autos[i] -= delta
		if _timers_autos[i] <= 0.0:
			_spawnear_auto_ambiente(i)
			_timers_autos[i] = randf_range(1.0, 1.7)

	for auto in _autos_ambiente.get_children():
		var vel: float = float(auto.get_meta("vel", 150.0))
		auto.position.y += vel * delta
		if auto.position.y < -120.0 or auto.position.y > 450.0:
			auto.queue_free()


func _spawnear_auto_ambiente(carril: int, y_ini: float = -999.0) -> void:
	var c: Dictionary = CARRILES_AMBIENTE[carril]
	var x_pos: float = c["x"]
	var dir: float = c["dir"]
	var y_pos := y_ini
	if y_pos < -500.0:
		y_pos = -100.0 if dir > 0.0 else 430.0

	var auto := _AutoPixelVisual.new()
	auto.position = Vector2(x_pos, y_pos)
	auto.dir = dir
	auto.color_auto = COLORES_AUTOS.pick_random()
	auto.set_meta("vel", randf_range(c["vel_min"], c["vel_max"]) * dir)

	var faro := PointLight2D.new()
	faro.texture = _tex_luz
	faro.color = Color(1.0, 0.94, 0.72)
	faro.energy = 1.15
	faro.texture_scale = 0.9
	faro.position = Vector2(0.0, dir * 26.0)
	auto.add_child(faro)

	var freno := PointLight2D.new()
	freno.texture = _tex_luz
	freno.color = Color(1.0, 0.16, 0.16)
	freno.energy = 0.65
	freno.texture_scale = 0.35
	freno.position = Vector2(0.0, -dir * 18.0)
	auto.add_child(freno)

	_autos_ambiente.add_child(auto)


func _mostrar_nota_pista_guardada() -> void:
	print("CALLE NOTA | pista_recien_guardada=", Estado.pista_recien_guardada)
	# Si no hay ninguna pista recién ganada, no hace nada
	if Estado.pista_recien_guardada == "":
		return

	# Copia el ID de la pista y limpia la variable para que la nota salga solo una vez
	var id_pista = Estado.pista_recien_guardada
	Estado.pista_recien_guardada = ""

	# Busca el titulo legible de la pista dentro del catalogo
	var titulo: String = Catalogo.PISTAS.get(id_pista, {}).get("titulo", "Nueva Pista")

	# Crea una capa de interfaz encima de la escena
	var capa = CanvasLayer.new()
	capa.layer = 20 # capa alta para quedar sobre luces, autos y personas
	add_child(capa)

	# Contenedor con margen superior para separar la nota del borde de la pantalla
	var margen = MarginContainer.new()
	margen.set_anchors_preset(Control.PRESET_TOP_WIDE)
	margen.add_theme_constant_override("margin_top", 6)
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(margen)

	# Centra horizontalmente la tarjeta de la nota
	var centro = CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_child(centro)

	# Panel de fondo de la nota
	var panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.modulate.a = 0.0

	# Estilo visual del recuadro
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.11, 0.09, 0.08, 0.94)
	estilo.border_color = Color(0.76, 0.65, 0.44, 0.9)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(3)
	estilo.content_margin_left = 8
	estilo.content_margin_right = 8
	estilo.content_margin_top = 4
	estilo.content_margin_bottom = 4
	panel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel)

	# Texto que verá el jugador dentro de la nota
	var texto = Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size.x = minf(210.0, get_viewport().get_visible_rect().size.x * 0.75)
	texto.text = "Nota del diario \nLa pista \"%s\" fue guardada en el diario." % titulo
	texto.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	texto.add_theme_font_size_override("font_size", 8)
	texto.add_theme_constant_override("line_spacing", 2)
	panel.add_child(texto)

	# Animación automática
	var tween = create_tween()
	tween.tween_interval(0.5)
	tween.tween_property(panel, "modulate:a", 1.0, 0.35)
	tween.tween_interval(3.2)
	tween.tween_property(panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback(capa.queue_free)


class _SemaforoAmbiente extends Node2D:
	var estado: int = 0
	var chispa: bool = false

	func _draw() -> void:
		draw_circle(Vector2(0, 2), 4.5, Color(0, 0, 0, 0.45))
		var tope := Vector2(2.0, -34.0)
		draw_line(Vector2.ZERO, tope, Color("111318"), 4.2)
		draw_line(Vector2.ZERO, tope, Color("2e333d"), 2.2)
		var caja := tope + Vector2(-6.0, -24.0)
		draw_rect(Rect2(caja - Vector2(1, 1), Vector2(14, 28)), Color("0c0e12"))
		draw_rect(Rect2(caja, Vector2(12, 26)), Color("1f242e"))
		var c_rojo := Color("ff3b30") if (estado == 0 or estado == 2) else Color("3a1515")
		var c_amar := Color("ffcc00") if (estado == 1 or estado == 2) else Color("3a3010")
		draw_circle(caja + Vector2(6, 5.5), 2.6, c_rojo)
		draw_circle(caja + Vector2(6, 13.5), 2.6, c_amar)
		draw_circle(caja + Vector2(6, 21.5), 2.6, Color("204028"))
		if chispa:
			var o := caja + Vector2(11.0, 12.0)
			draw_line(o, o + Vector2(6.0, -4.0), Color("fff0a0"), 1.2)
			draw_line(o, o + Vector2(5.0, 5.0), Color("ffae33"), 1.2)


class _AutoPixelVisual extends Node2D:
	var dir: float = 1.0
	var color_auto: Color = Color("5d6b4d")

	func _draw() -> void:
		var ancho := 20.0
		var largo := 34.0
		var hw := ancho * 0.5
		var hl := largo * 0.5
		# Sombra bajo el auto
		draw_rect(Rect2(-hw + 2.0, -hl + 2.0, ancho, largo), Color(0, 0, 0, 0.42))
		# Ruedas y espejos retrovisores con contorno pixel-art
		draw_rect(Rect2(-hw - 1.5, -hl + 5.0, 2.0, 6.0), Color("0d0f14"))
		draw_rect(Rect2(-hw - 1.5, hl - 11.0, 2.0, 6.0), Color("0d0f14"))
		draw_rect(Rect2(hw - 0.5, -hl + 5.0, 2.0, 6.0), Color("0d0f14"))
		draw_rect(Rect2(hw - 0.5, hl - 11.0, 2.0, 6.0), Color("0d0f14"))
		var esp_y := (hl - 12.0) if dir > 0 else (-hl + 10.0)
		draw_rect(Rect2(-hw - 2.0, esp_y, 2.0, 2.5), Color("161820"))
		draw_rect(Rect2(hw, esp_y, 2.0, 2.5), Color("161820"))
		# Contorno oscuro exterior de carrocería
		draw_rect(Rect2(-hw - 1.0, -hl - 1.0, ancho + 2.0, largo + 2.0), Color("111318"))
		# Carrocería principal y capó/baúl sombreados
		draw_rect(Rect2(-hw, -hl, ancho, largo), color_auto)
		draw_rect(Rect2(-hw + 1.0, -hl + 1.0, ancho - 2.0, largo - 2.0), color_auto.darkened(0.08))
		# Cabina / techo elevado y parabrisas delantero/trasero
		var techo_y := -hl + (6.0 if dir > 0 else 9.0)
		draw_rect(Rect2(-hw + 2.0, techo_y - 1.0, ancho - 4.0, 19.0), Color("14171f"))
		draw_rect(Rect2(-hw + 3.0, techo_y + (0.0 if dir > 0 else 4.0), ancho - 6.0, 13.0), color_auto.lightened(0.18))
		var parabrisas_y := (techo_y + 13.0) if dir > 0 else techo_y
		var medallon_y := techo_y if dir > 0 else (techo_y + 15.0)
		draw_rect(Rect2(-hw + 3.0, parabrisas_y, ancho - 6.0, 4.5), Color("263547"))
		draw_rect(Rect2(-hw + 3.5, medallon_y, ancho - 7.0, 2.5), Color("1e2a38"))
		# Parachoques y luces
		var frente_y := (hl - 2.5) if dir > 0 else (-hl + 0.5)
		var atras_y := (-hl + 0.5) if dir > 0 else (hl - 2.5)
		draw_rect(Rect2(-hw + 1.5, frente_y, 4.0, 2.0), Color("fff2a6"))
		draw_rect(Rect2(hw - 5.5, frente_y, 4.0, 2.0), Color("fff2a6"))
		draw_rect(Rect2(-hw + 2.0, atras_y, 3.5, 2.0), Color("e03228"))
		draw_rect(Rect2(hw - 5.5, atras_y, 3.5, 2.0), Color("e03228"))
