extends Node2D

const ANCHO := 440.0
const ALTO := 240.0


func _draw() -> void:
	# Fondo exterior oscuro tras muros
	draw_rect(Rect2(0, 0, ANCHO, ALTO), Color("0a0c12"))

	# Piso de losas de piedra (ajedrezado tenue)
	for gx in range(36, 404, 16):
		for gy in range(48, 226, 16):
			var par := (floori(gx / 16.0) + floori(gy / 16.0)) % 2 == 0
			var col := Color("1f2330") if par else Color("191d28")
			draw_rect(Rect2(gx, gy, 16, 16), col)
			draw_rect(Rect2(gx, gy, 16, 16), Color("12151f"), false, 1.0)

	# Muros de piedra laterales y muro norte
	draw_rect(Rect2(0, 0, ANCHO, 50), Color("141722"))
	draw_rect(Rect2(0, 46, ANCHO, 4), Color("2b3042"))
	draw_rect(Rect2(0, 0, 36, ALTO), Color("12151f"))
	draw_rect(Rect2(404, 0, 36, ALTO), Color("12151f"))
	draw_rect(Rect2(34, 48, 3, 180), Color("282d3e"))
	draw_rect(Rect2(403, 48, 3, 180), Color("282d3e"))

	# Muro sur con puerta doble de salida
	draw_rect(Rect2(0, 224, 198, 16), Color("12151f"))
	draw_rect(Rect2(242, 224, 198, 16), Color("12151f"))
	draw_rect(Rect2(198, 222, 44, 18), Color("2a1b14"))
	draw_line(Vector2(220, 222), Vector2(220, 240), Color("0d0907"), 1.5)

	# Rosetón central tras el altar con engranajes del reloj detenidos
	_dibujar_roseton_engranajes(Vector2(220, 24))

	# Vitrales góticos en el muro norte
	for vx in [74.0, 134.0, 306.0, 366.0]:
		_dibujar_vitral(Vector2(vx, 24), vx < 220.0)

	# Alfombra roja desgastada por el pasillo central
	draw_rect(Rect2(196, 68, 48, 156), Color("4f1820"))
	draw_rect(Rect2(198, 68, 2, 156), Color("8a6a32"))
	draw_rect(Rect2(240, 68, 2, 156), Color("8a6a32"))

	# Tarima elevada del altar
	draw_rect(Rect2(154, 48, 132, 26), Color("262b3a"))
	draw_rect(Rect2(154, 72, 132, 3), Color("3c4358"))
	draw_rect(Rect2(170, 50, 100, 18), Color("32384b"))

	# Mesa del altar, mantel y libro abierto
	draw_rect(Rect2(190, 50, 60, 14), Color("332118"))
	draw_rect(Rect2(194, 48, 52, 10), Color("cfc6b0"))
	draw_rect(Rect2(194, 57, 52, 2), Color("8c703c"))
	# Libro antiguo abierto en el centro del altar
	draw_rect(Rect2(212, 50, 16, 6), Color("e8dec6"))
	draw_line(Vector2(220, 50), Vector2(220, 56), Color("5e4d3a"), 1.0)

	# Candelabros del altar
	for cx in [198.0, 242.0]:
		draw_rect(Rect2(cx - 1.5, 43, 3, 6), Color("8a6e36"))
		draw_rect(Rect2(cx - 1.0, 39, 2, 4), Color("e8dfd0"))
		draw_circle(Vector2(cx, 37.5), 1.8, Color("ffd27d"))

	# 4 filas de bancas de madera a ambos lados del pasillo
	for by in [102.0, 130.0, 158.0, 186.0]:
		_dibujar_banca(Vector2(114, by), 64.0)
		_dibujar_banca(Vector2(262, by), 64.0)

	# Pilares de piedra laterales
	for px in [76.0, 364.0]:
		for py in [112.0, 174.0]:
			draw_rect(Rect2(px - 6, py - 14, 12, 24), Color("222736"))
			draw_rect(Rect2(px - 7, py + 7, 14, 4), Color("343b50"))


func _dibujar_vitral(centro: Vector2, es_izq: bool) -> void:
	draw_rect(Rect2(centro.x - 8, centro.y - 16, 16, 30), Color("0d1018"))
	var col_a := Color("6e222b") if es_izq else Color("23456e")
	var col_b := Color("9e6b2b") if es_izq else Color("4a2a6b")
	draw_rect(Rect2(centro.x - 6, centro.y - 14, 12, 13), col_a)
	draw_rect(Rect2(centro.x - 6, centro.y - 1, 12, 13), col_b)
	draw_line(Vector2(centro.x, centro.y - 14), Vector2(centro.x, centro.y + 12), Color("0d1018"), 1.2)


func _dibujar_roseton_engranajes(centro: Vector2) -> void:
	draw_circle(centro, 19.0, Color("0b0d14"))
	draw_arc(centro, 19.0, 0.0, TAU, 36, Color("4a4234"), 1.5)
	draw_circle(centro, 16.0, Color(0.24, 0.28, 0.42, 0.7))
	# Silueta de engranaje del reloj detrás del rosetón
	draw_circle(centro, 8.0, Color("11141e"))
	for i in 8:
		var ang := float(i) * (TAU / 8.0)
		var p1 := centro + Vector2(cos(ang), sin(ang)) * 7.0
		var p2 := centro + Vector2(cos(ang), sin(ang)) * 12.5
		draw_line(p1, p2, Color("11141e"), 2.6)
	draw_circle(centro, 3.0, Color("3c3528"))


func _dibujar_banca(pos: Vector2, ancho: float) -> void:
	# Sombra
	draw_rect(Rect2(pos.x, pos.y + 8, ancho, 4), Color(0, 0, 0, 0.35))
	# Respaldo y asiento de madera oscura
	draw_rect(Rect2(pos.x, pos.y - 4, ancho, 4), Color("291b14"))
	draw_rect(Rect2(pos.x, pos.y, ancho, 8), Color("3c271d"))
	draw_rect(Rect2(pos.x + 2, pos.y - 3, ancho - 4, 2), Color("4f3426"))
