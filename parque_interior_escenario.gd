@tool
extends Node2D

const ANCHO := 640.0
const ALTO := 420.0


func _draw() -> void:
	# Base de césped nocturno oscuro
	draw_rect(Rect2(0, 0, ANCHO, ALTO), Color("0d1714"))

	# Textura sutil de pasto nocturno en parches
	for gy in range(28, int(ALTO) - 24, 24):
		for gx in range(28, int(ANCHO) - 24, 28):
			var par := ((gx / 28) + (gy / 24)) % 2 == 0
			var c_pasto := Color("111e19") if par else Color("0e1915")
			draw_rect(Rect2(gx, gy, 24, 20), c_pasto)
			if (gx + gy) % 3 == 0:
				draw_line(Vector2(gx + 6, gy + 10), Vector2(gx + 8, gy + 6), Color("1a2d24"), 1.0)
				draw_line(Vector2(gx + 9, gy + 10), Vector2(gx + 10, gy + 7), Color("1a2d24"), 1.0)

	# Senderos de adoquín: avenida sur-norte y eje oeste-este
	_dibujar_sendero_rect(Rect2(292, 64, 56, 356))
	_dibujar_sendero_rect(Rect2(116, 191, 408, 48))
	# Sendero secundario sureste hacia el tablón de avisos
	_dibujar_sendero_rect(Rect2(436, 239, 44, 78))
	# Sendero secundario noroeste hacia el cobertizo del guardaparques
	_dibujar_sendero_rect(Rect2(124, 114, 34, 62))

	# Plazoleta central circular de piedra alrededor de la fuente
	var centro_plaza := Vector2(320, 215)
	draw_circle(centro_plaza, 78.0, Color("1a1e29"))
	draw_circle(centro_plaza, 74.0, Color("252a38"))
	draw_arc(centro_plaza, 74.0, 0.0, TAU, 48, Color("363d50"), 2.0)
	draw_arc(centro_plaza, 56.0, 0.0, TAU, 40, Color("1c202c"), 1.2)

	# Plazoleta oeste (Glorieta / Kiosco antiguo)
	var centro_kiosco := Vector2(128, 215)
	draw_circle(centro_kiosco, 58.0, Color("1f2431"))
	draw_arc(centro_kiosco, 58.0, 0.0, TAU, 36, Color("343b4e"), 1.5)
	_dibujar_glorieta(centro_kiosco)

	# Cobertizo viejo de herramientas del parque (noroeste)
	_dibujar_cobertizo(Vector2(141, 92))

	# Zona este (Arenero húmedo y columpios oxidados)
	_dibujar_zona_columpios(Vector2(512, 168))

	# Tablón de avisos del parque (sureste)
	_dibujar_tablon_avisos(Vector2(458, 294))

	# Fuente de piedra circular en el centro
	_dibujar_fuente_central(centro_plaza)

	# Reja perimetral con portón norte encadenado y entrada sur abierta
	_dibujar_reja_perimetral()

	# Parterres de flores marchitas junto a la plazoleta
	_dibujar_parterre(Rect2(214, 132, 38, 22))
	_dibujar_parterre(Rect2(388, 132, 38, 22))
	_dibujar_parterre(Rect2(214, 276, 38, 22))
	_dibujar_parterre(Rect2(388, 276, 38, 22))

	# Árboles frondosos nocturnos repartidos por el parque
	var arboles := [
		Vector2(66, 86), Vector2(218, 82), Vector2(448, 82), Vector2(564, 92),
		Vector2(66, 326), Vector2(182, 342), Vector2(562, 332),
		Vector2(68, 152), Vector2(566, 250), Vector2(216, 368), Vector2(428, 368)
	]
	for pos_a in arboles:
		_dibujar_arbol_parque(pos_a)

	# Arbustos bajos decorativos
	var arbustos := [
		Vector2(258, 96), Vector2(382, 96), Vector2(256, 344), Vector2(384, 344),
		Vector2(154, 286), Vector2(498, 258), Vector2(184, 146)
	]
	for pos_b in arbustos:
		_dibujar_arbusto(pos_b)


func _dibujar_sendero_rect(r: Rect2) -> void:
	draw_rect(Rect2(r.position.x - 2, r.position.y - 2, r.size.x + 4, r.size.y + 4), Color("161a24"))
	draw_rect(r, Color("232836"))
	var paso := 16
	for sy in range(int(r.position.y), int(r.end.y), paso):
		for sx in range(int(r.position.x), int(r.end.x), paso):
			var w := mini(paso, int(r.end.x) - sx)
			var h := mini(paso, int(r.end.y) - sy)
			var claro := ((sx / paso) + (sy / paso)) % 2 == 0
			var col := Color("272d3d") if claro else Color("202533")
			draw_rect(Rect2(sx + 1, sy + 1, maxi(w - 2, 1), maxi(h - 2, 1)), col)


func _dibujar_cobertizo(c: Vector2) -> void:
	# Sombra
	draw_rect(Rect2(c.x - 28, c.y - 16, 58, 38), Color(0, 0, 0, 0.42))
	# Muros de tablones oscuros y zócalo de piedra
	draw_rect(Rect2(c.x - 26, c.y - 14, 52, 32), Color("241a15"))
	draw_rect(Rect2(c.x - 26, c.y + 12, 52, 6), Color("262b38"))
	for ly in range(int(c.y) - 10, int(c.y) + 12, 5):
		draw_line(Vector2(c.x - 25, ly), Vector2(c.x + 25, ly), Color("17100d"), 1.0)
	# Tejado a dos aguas envejecido con musgo
	draw_rect(Rect2(c.x - 29, c.y - 24, 58, 12), Color("2e2220"))
	draw_rect(Rect2(c.x - 28, c.y - 26, 56, 4), Color("3d2d2a"))
	draw_rect(Rect2(c.x - 22, c.y - 23, 12, 4), Color("1e3326"))
	# Puerta cerrada con candado y ventanuco enrejado
	draw_rect(Rect2(c.x - 8, c.y - 4, 16, 22), Color("36241b"))
	draw_line(Vector2(c.x, c.y - 4), Vector2(c.x, c.y + 18), Color("1a110c"), 1.0)
	draw_rect(Rect2(c.x + 3, c.y + 6, 3, 4), Color("8a7648")) # candado
	draw_rect(Rect2(c.x - 21, c.y - 4, 8, 8), Color("0f131c"))
	draw_line(Vector2(c.x - 17, c.y - 4), Vector2(c.x - 17, c.y + 4), Color("363d4f"), 1.0)


func _dibujar_fuente_central(c: Vector2) -> void:
	draw_circle(c + Vector2(2, 4), 35.0, Color(0, 0, 0, 0.42))
	draw_circle(c, 34.0, Color("363d4f"))
	draw_circle(c, 30.0, Color("242937"))
	draw_circle(c, 26.0, Color("102230"))
	draw_arc(c, 18.0, 0.3, 2.4, 16, Color(0.45, 0.65, 0.82, 0.25), 1.2)
	draw_arc(c, 11.0, 3.5, 5.6, 14, Color(0.45, 0.65, 0.82, 0.22), 1.0)
	draw_circle(c, 9.0, Color("2f3647"))
	draw_circle(c, 5.5, Color("434c63"))
	draw_circle(c, 2.2, Color("1b202b"))
	draw_circle(c + Vector2(-22, -18), 3.5, Color("1f3829"))
	draw_circle(c + Vector2(24, 15), 4.0, Color("1f3829"))


func _dibujar_glorieta(c: Vector2) -> void:
	draw_circle(c + Vector2(2, 4), 40.0, Color(0, 0, 0, 0.4))
	draw_circle(c, 38.0, Color("2b1e17"))
	draw_circle(c, 35.0, Color("3c291f"))
	draw_arc(c, 36.0, 0.0, TAU, 24, Color("1c1410"), 2.0)
	# Escalones hacia el este y hacia el norte (conectando a los dos senderos)
	draw_rect(Rect2(c.x + 33, c.y - 12, 10, 24), Color("473226"))
	draw_line(Vector2(c.x + 37, c.y - 12), Vector2(c.x + 37, c.y + 12), Color("241811"), 1.2)
	draw_rect(Rect2(c.x + 1, c.y - 42, 20, 9), Color("473226"))
	# Barandal de hierro forjado
	draw_arc(c, 34.0, 0.42, PI * 1.42, 20, Color("161922"), 2.5)
	for i in 8:
		var ang := float(i) * (TAU / 8.0) + 0.39
		var p := c + Vector2(cos(ang), sin(ang)) * 32.0
		draw_circle(p, 3.0, Color("141720"))
		draw_circle(p + Vector2(0, -2), 2.0, Color("2e3446"))
	draw_rect(Rect2(c.x - 8, c.y - 6, 14, 10), Color("261a13"))
	draw_rect(Rect2(c.x - 4, c.y - 4, 5, 4), Color("cfc2a8"))


func _dibujar_zona_columpios(c: Vector2) -> void:
	var r := Rect2(c.x - 46, c.y - 26, 92, 54)
	draw_rect(Rect2(r.position - Vector2(3, 3), r.size + Vector2(6, 6)), Color("2b1f18"))
	draw_rect(r, Color("26211d"))
	draw_circle(c + Vector2(-14, 12), 5.0, Color("3b241e"))
	draw_circle(c + Vector2(16, 14), 4.0, Color("3b241e"))
	var izq := Vector2(c.x - 32, c.y + 8)
	var der := Vector2(c.x + 32, c.y + 8)
	var tope_izq := Vector2(c.x - 28, c.y - 26)
	var tope_der := Vector2(c.x + 28, c.y - 26)
	draw_line(izq + Vector2(4, 4), der + Vector2(4, 4), Color(0, 0, 0, 0.35), 4.0)
	draw_line(izq, tope_izq, Color("2c2628"), 3.2)
	draw_line(der, tope_der, Color("2c2628"), 3.2)
	draw_line(izq + Vector2(-6, 4), tope_izq, Color("211d1f"), 2.4)
	draw_line(der + Vector2(6, 4), tope_der, Color("211d1f"), 2.4)
	draw_line(tope_izq, tope_der, Color("3b2d2b"), 3.5)
	for sx in [-12.0, 12.0]:
		draw_line(Vector2(c.x + sx - 4, c.y - 25), Vector2(c.x + sx - 4, c.y - 2), Color("525866"), 1.2)
		draw_line(Vector2(c.x + sx + 4, c.y - 25), Vector2(c.x + sx + 4, c.y - 2), Color("525866"), 1.2)
		draw_rect(Rect2(c.x + sx - 6, c.y - 3, 12, 4), Color("4a2e20"))


func _dibujar_tablon_avisos(c: Vector2) -> void:
	draw_rect(Rect2(c.x - 16, c.y + 8, 32, 5), Color(0, 0, 0, 0.38))
	draw_rect(Rect2(c.x - 14, c.y - 12, 3, 22), Color("291b13"))
	draw_rect(Rect2(c.x + 11, c.y - 12, 3, 22), Color("291b13"))
	draw_rect(Rect2(c.x - 16, c.y - 16, 32, 16), Color("38251a"))
	draw_rect(Rect2(c.x - 18, c.y - 19, 36, 4), Color("241811"))
	draw_rect(Rect2(c.x - 12, c.y - 13, 8, 10), Color("cfc6b2"))
	draw_rect(Rect2(c.x - 1, c.y - 12, 7, 6), Color("b8ae99"))
	draw_rect(Rect2(c.x + 7, c.y - 13, 5, 9), Color("d6ccb6"))


func _dibujar_parterre(r: Rect2) -> void:
	draw_rect(Rect2(r.position - Vector2(2, 2), r.size + Vector2(4, 4)), Color("2a3040"))
	draw_rect(r, Color("171e18"))
	for i in 5:
		var fx := r.position.x + 5.0 + float(i) * 6.8
		var fy := r.position.y + (7.0 if i % 2 == 0 else 14.0)
		draw_circle(Vector2(fx, fy), 2.5, Color("1f3628"))
		draw_circle(Vector2(fx, fy - 1), 1.3, Color("6e5578") if i % 2 == 0 else Color("8a7548"))


func _dibujar_arbol_parque(pos: Vector2) -> void:
	draw_circle(pos + Vector2(3, 6), 20.0, Color(0, 0, 0, 0.42))
	draw_rect(Rect2(pos.x - 4, pos.y - 6, 8, 14), Color("1f1612"))
	draw_circle(pos + Vector2(0, -14), 19.0, Color("0d1c17"))
	draw_circle(pos + Vector2(-8, -10), 14.0, Color("11241d"))
	draw_circle(pos + Vector2(9, -11), 14.0, Color("10211b"))
	draw_circle(pos + Vector2(0, -20), 13.0, Color("162e25"))
	draw_circle(pos + Vector2(-4, -22), 7.0, Color("1d3b2f"))


func _dibujar_arbusto(pos: Vector2) -> void:
	draw_circle(pos + Vector2(1, 3), 9.0, Color(0, 0, 0, 0.35))
	draw_circle(pos, 8.5, Color("12261e"))
	draw_circle(pos + Vector2(-4, -2), 6.0, Color("183228"))
	draw_circle(pos + Vector2(4, -1), 6.0, Color("152b22"))


func _dibujar_reja_perimetral() -> void:
	_tramo_reja_h(16.0, 292.0, 44.0)
	_tramo_reja_h(348.0, ANCHO - 16.0, 44.0)
	_dibujar_pilar(Vector2(290, 44))
	_dibujar_pilar(Vector2(350, 44))
	for rx in range(296, 348, 6):
		draw_rect(Rect2(rx, 20, 2, 24), Color("161922"))
	draw_rect(Rect2(294, 24, 52, 2), Color("1f2430"))
	draw_rect(Rect2(294, 34, 52, 2), Color("3d2f28"))

	_tramo_reja_h(16.0, 288.0, 408.0)
	_tramo_reja_h(352.0, ANCHO - 16.0, 408.0)
	_dibujar_pilar(Vector2(286, 408))
	_dibujar_pilar(Vector2(354, 408))

	for ry in range(44, 408, 10):
		draw_rect(Rect2(14, ry, 6, 8), Color("1c202b"))
		draw_rect(Rect2(ANCHO - 20, ry, 6, 8), Color("1c202b"))


func _tramo_reja_h(x_ini: float, x_fin: float, y_base: float) -> void:
	draw_rect(Rect2(x_ini, y_base - 8, x_fin - x_ini, 8), Color("1f2431"))
	var x := x_ini
	while x < x_fin:
		draw_rect(Rect2(x, y_base - 22, 2, 14), Color("12151e"))
		x += 7.0
	draw_rect(Rect2(x_ini, y_base - 19, x_fin - x_ini, 2), Color("171b26"))


func _dibujar_pilar(base: Vector2) -> void:
	draw_rect(Rect2(base.x - 6, base.y - 26, 12, 26), Color("282e3e"))
	draw_rect(Rect2(base.x - 7, base.y - 28, 14, 4), Color("394156"))
