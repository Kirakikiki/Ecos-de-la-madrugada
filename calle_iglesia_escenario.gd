extends Node2D

const ANCHO := 720.0
const ALTO := 192.0
const CENTRO_RELOJ := Vector2(450.0, 50.0)
const RADIO_RELOJ := 34.0


func _draw() -> void:
	# Cielo nocturno profundo y misterioso
	draw_rect(Rect2(0, 0, ANCHO, 136), Color("0b0e1a"))
	draw_rect(Rect2(0, 80, ANCHO, 56), Color("111526"))

	# Luna llena pálida y halo
	draw_circle(Vector2(130, 28), 22.0, Color(0.75, 0.80, 0.95, 0.08))
	draw_circle(Vector2(130, 28), 14.0, Color(0.82, 0.86, 0.98, 0.14))
	draw_circle(Vector2(130, 28), 9.0, Color("dce3f5"))

	# Estrellas tenues
	var estrellas := [
		Vector2(34, 18), Vector2(76, 35), Vector2(185, 14), Vector2(240, 32),
		Vector2(298, 20), Vector2(590, 22), Vector2(640, 14), Vector2(692, 34),
		Vector2(54, 52), Vector2(212, 48), Vector2(615, 44)
	]
	for e in estrellas:
		draw_rect(Rect2(e, Vector2(1.5, 1.5)), Color(0.85, 0.9, 1.0, 0.55))

	# Neblina lejana
	draw_rect(Rect2(0, 108, ANCHO, 28), Color(0.16, 0.19, 0.28, 0.45))

	# Siluetas de árboles secos y reja del atrio
	_dibujar_arbol(Vector2(82, 134), 1.0)
	_dibujar_arbol(Vector2(265, 134), 0.85)
	_dibujar_arbol(Vector2(620, 134), 1.05)

	# Muro bajo y reja de hierro a ambos lados de la iglesia
	_dibujar_reja(0.0, 338.0, 134.0)
	_dibujar_reja(562.0, ANCHO, 134.0)

	# Iglesia gótica y torre del reloj
	_dibujar_iglesia()

	# Acera empedrada
	draw_rect(Rect2(0, 134, ANCHO, 38), Color("2b2f3c"))
	for x in range(0, int(ANCHO), 16):
		draw_line(Vector2(x, 134), Vector2(x, 172), Color("20232e"), 1.0)
	draw_line(Vector2(0, 152), Vector2(ANCHO, 152), Color("20232e"), 1.0)
	# Bordillo
	draw_rect(Rect2(0, 170, ANCHO, 3), Color("464c5e"))

	# Calzada oscura con charcos que reflejan la luna
	draw_rect(Rect2(0, 173, ANCHO, 19), Color("161820"))
	draw_rect(Rect2(190, 179, 26, 4), Color(0.45, 0.52, 0.72, 0.25))
	draw_rect(Rect2(495, 181, 32, 4), Color(0.55, 0.48, 0.35, 0.22))

	# Reloj gigantesco detenido a las 3:12
	_dibujar_reloj_gigante()


func _dibujar_arbol(base: Vector2, esc: float) -> void:
	var c := Color("090b12")
	draw_line(base, base + Vector2(0, -34 * esc), c, 3.0)
	draw_line(base + Vector2(0, -20 * esc), base + Vector2(-14 * esc, -32 * esc), c, 2.0)
	draw_line(base + Vector2(0, -24 * esc), base + Vector2(13 * esc, -36 * esc), c, 2.0)
	draw_line(base + Vector2(-9 * esc, -28 * esc), base + Vector2(-18 * esc, -40 * esc), c, 1.2)
	draw_line(base + Vector2(9 * esc, -32 * esc), base + Vector2(17 * esc, -44 * esc), c, 1.2)


func _dibujar_reja(x_ini: float, x_fin: float, y_base: float) -> void:
	draw_rect(Rect2(x_ini, y_base - 10, x_fin - x_ini, 10), Color("1c1f29"))
	var x := x_ini
	while x < x_fin:
		draw_rect(Rect2(x, y_base - 26, 2, 16), Color("12141c"))
		x += 8.0
	draw_rect(Rect2(x_ini, y_base - 23, x_fin - x_ini, 2), Color("12141c"))


func _dibujar_iglesia() -> void:
	var piedra_oscura := Color("1c202c")
	var piedra := Color("272c3b")
	var piedra_clara := Color("363d50")

	# Nave lateral izquierda y derecha
	draw_rect(Rect2(340, 74, 220, 60), piedra)
	draw_rect(Rect2(340, 74, 220, 4), piedra_clara)
	# Contrafuertes
	draw_rect(Rect2(336, 68, 12, 66), piedra_oscura)
	draw_rect(Rect2(552, 68, 12, 66), piedra_oscura)

	# Ventanales góticos laterales (vitrales tenues)
	for vx in [366.0, 514.0]:
		draw_rect(Rect2(vx, 88, 18, 28), Color("10131c"))
		draw_rect(Rect2(vx + 2, 90, 14, 24), Color("5e262b"))
		draw_line(Vector2(vx + 9, 90), Vector2(vx + 9, 114), Color("10131c"), 1.5)
		draw_line(Vector2(vx + 2, 102), Vector2(vx + 16, 102), Color("10131c"), 1.5)

	# Torre central gigantesca del reloj
	draw_rect(Rect2(400, 8, 100, 126), piedra)
	draw_rect(Rect2(396, 8, 6, 126), piedra_oscura)
	draw_rect(Rect2(498, 8, 6, 126), piedra_oscura)
	# Almenas / techo puntiagudo superior
	draw_colored_polygon(PackedVector2Array([
		Vector2(392, 8), Vector2(450, -18), Vector2(508, 8)
	]), piedra_oscura)

	# Puerta doble de madera pesada
	draw_rect(Rect2(432, 96, 36, 38), Color("120e0c"))
	draw_rect(Rect2(435, 99, 14, 35), Color("2d1e17"))
	draw_rect(Rect2(451, 99, 14, 35), Color("2d1e17"))
	draw_circle(Vector2(446, 118), 1.5, Color("8c7444"))
	draw_circle(Vector2(454, 118), 1.5, Color("8c7444"))


func _dibujar_reloj_gigante() -> void:
	# Marco exterior de bronce oscuro
	draw_circle(CENTRO_RELOJ, RADIO_RELOJ + 4.0, Color("141210"))
	draw_circle(CENTRO_RELOJ, RADIO_RELOJ + 2.0, Color("6e5528"))
	# Esfera luminosa marfil
	draw_circle(CENTRO_RELOJ, RADIO_RELOJ - 1.0, Color("e6dec8"))
	draw_arc(CENTRO_RELOJ, RADIO_RELOJ - 3.0, 0.0, TAU, 48, Color("8a7548"), 1.2)

	# Marcas de minutos (60) y horas (12)
	for m in 60:
		var ang := -PI * 0.5 + float(m) * (TAU / 60.0)
		var dir := Vector2(cos(ang), sin(ang))
		var es_hora := (m % 5 == 0)
		var r_int := RADIO_RELOJ - (7.5 if es_hora else 4.2)
		var r_ext := RADIO_RELOJ - 2.0
		var grosor := 1.8 if es_hora else 0.8
		var col := Color("1f1b16") if es_hora else Color("5c5242")
		draw_line(CENTRO_RELOJ + dir * r_int, CENTRO_RELOJ + dir * r_ext, col, grosor)

	# Números principales (12, 3, 6, 9) para lectura inmediata
	var fuente := ThemeDB.fallback_font
	if fuente != null:
		var nums := [
			{"t": "12", "pos": Vector2(-5.5, -RADIO_RELOJ + 16.0)},
			{"t": "3",  "pos": Vector2(RADIO_RELOJ - 14.0, 3.0)},
			{"t": "6",  "pos": Vector2(-3.0, RADIO_RELOJ - 9.0)},
			{"t": "9",  "pos": Vector2(-RADIO_RELOJ + 9.0, 3.0)},
		]
		for n in nums:
			draw_string(fuente, CENTRO_RELOJ + n["pos"], n["t"], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("1a1612"))

	# Manecillas detenidas exactamente en las 3:12
	var ang_hora := -PI * 0.5 + (3.0 + 12.0 / 60.0) * (TAU / 12.0)
	var ang_min := -PI * 0.5 + 12.0 * (TAU / 60.0)

	# Manecilla de la hora (gruesa y corta)
	draw_line(CENTRO_RELOJ, CENTRO_RELOJ + Vector2(cos(ang_hora), sin(ang_hora)) * 18.0, Color("14110e"), 3.2)
	# Manecilla de los minutos (larga y definida)
	draw_line(CENTRO_RELOJ, CENTRO_RELOJ + Vector2(cos(ang_min), sin(ang_min)) * 26.5, Color("14110e"), 2.0)
	# Centro metálico
	draw_circle(CENTRO_RELOJ, 3.0, Color("5a431c"))
	draw_circle(CENTRO_RELOJ, 1.5, Color("c89d4c"))
