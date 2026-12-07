@tool
extends Node2D

const ANCHO := 1360.0


func _draw() -> void:
	# Cielo nocturno profundo ampliado para cubrir también la gran torre del reloj (y=-220..140)
	draw_rect(Rect2(0, -220, ANCHO, 300), Color("080b14"))
	draw_rect(Rect2(0, -40, ANCHO, 116), Color("0b0e1a"))
	draw_rect(Rect2(0, 76, ANCHO, 56), Color("111526"))

	# Luna llena pálida y halo en lo alto
	draw_circle(Vector2(92, -68), 26.0, Color(0.75, 0.80, 0.95, 0.08))
	draw_circle(Vector2(92, -68), 16.0, Color(0.82, 0.86, 0.98, 0.14))
	draw_circle(Vector2(92, -68), 10.0, Color("dce3f5"))

	# Estrellas tenues a lo largo de toda la calle ampliada
	var estrellas := [
		Vector2(34, -110), Vector2(145, -135), Vector2(390, -120), Vector2(520, -88),
		Vector2(640, -105), Vector2(780, -128), Vector2(910, -92), Vector2(1045, -118),
		Vector2(1160, -134), Vector2(1295, -96),
		Vector2(48, 18), Vector2(185, 14), Vector2(465, 22), Vector2(575, 16),
		Vector2(690, 20), Vector2(835, 14), Vector2(960, 28), Vector2(1088, 18),
		Vector2(1270, 24), Vector2(512, 48), Vector2(885, 46), Vector2(1020, 44)
	]
	for e in estrellas:
		draw_rect(Rect2(e, Vector2(1.5, 1.5)), Color(0.85, 0.9, 1.0, 0.55))

	# Neblina lejana sobre el horizonte detrás de la acera
	draw_rect(Rect2(0, 96, ANCHO, 34), Color(0.15, 0.18, 0.27, 0.45))

	# --- ARBOLEDA SECA Y VALLADO UNIFICADO EN TODA LA CALLE (x = 0..1360) ---
	_dibujar_arbol_seco(Vector2(58, 128), 0.95)
	_dibujar_arbol_seco(Vector2(468, 128), 1.0)
	_dibujar_arbol_seco(Vector2(582, 128), 0.88)
	_dibujar_arbol_seco(Vector2(904, 128), 1.02)
	_dibujar_arbol_seco(Vector2(1032, 128), 0.92)
	_dibujar_arbol_seco(Vector2(1148, 128), 1.05)

	# Vallado continuo estilo iglesia conectando iglesia, portón del parque y casa abandonada
	_dibujar_reja_atrio(0.0, 146.0, 128.0)
	_dibujar_reja_atrio(374.0, 692.0, 128.0)
	_dibujar_reja_atrio(837.0, 1208.0, 128.0)


func _dibujar_fondo_parque(x_ini: float, x_fin: float, x_centro: float) -> void:
	# Arboleda frondosa nocturna detrás de la reja del parque
	draw_rect(Rect2(x_ini, 88, x_fin - x_ini, 42), Color("0c1714"))
	var copas := [
		Vector2(624, 96), Vector2(662, 86), Vector2(696, 98),
		Vector2(756, 98), Vector2(792, 86), Vector2(830, 96)
	]
	for c in copas:
		draw_circle(c, 26.0, Color("0b1814"))
		draw_circle(c + Vector2(-4, -6), 19.0, Color("11241d"))
		draw_circle(c + Vector2(3, -10), 13.0, Color("162e25"))

	# Camino de adoquín que se adentra en el parque tras el portón abierto
	draw_rect(Rect2(x_centro - 22, 96, 44, 38), Color("1d2230"))
	for py in range(98, 132, 8):
		draw_line(Vector2(x_centro - 20, py), Vector2(x_centro + 20, py), Color("141824"), 1.0)


func _dibujar_arbol_seco(base: Vector2, esc: float) -> void:
	var c := Color("090b12")
	draw_line(base, base + Vector2(0, -34 * esc), c, 3.0)
	draw_line(base + Vector2(0, -20 * esc), base + Vector2(-14 * esc, -32 * esc), c, 2.0)
	draw_line(base + Vector2(0, -24 * esc), base + Vector2(13 * esc, -36 * esc), c, 2.0)
	draw_line(base + Vector2(-9 * esc, -28 * esc), base + Vector2(-18 * esc, -40 * esc), c, 1.2)
	draw_line(base + Vector2(9 * esc, -32 * esc), base + Vector2(17 * esc, -44 * esc), c, 1.2)


func _dibujar_arbol_tetrico(base: Vector2, esc: float) -> void:
	var c := Color("07090e")
	draw_line(base, base + Vector2(-2 * esc, -42 * esc), c, 3.6)
	draw_line(base + Vector2(-1 * esc, -22 * esc), base + Vector2(-19 * esc, -36 * esc), c, 2.4)
	draw_line(base + Vector2(-19 * esc, -36 * esc), base + Vector2(-26 * esc, -48 * esc), c, 1.4)
	draw_line(base + Vector2(-1 * esc, -28 * esc), base + Vector2(17 * esc, -42 * esc), c, 2.2)
	draw_line(base + Vector2(17 * esc, -42 * esc), base + Vector2(25 * esc, -38 * esc), c, 1.3)
	draw_line(base + Vector2(-2 * esc, -38 * esc), base + Vector2(-10 * esc, -54 * esc), c, 1.5)
	draw_line(base + Vector2(-2 * esc, -38 * esc), base + Vector2(9 * esc, -56 * esc), c, 1.4)


func _dibujar_reja_atrio(x_ini: float, x_fin: float, y_base: float) -> void:
	draw_rect(Rect2(x_ini, y_base - 10, x_fin - x_ini, 10), Color("1c1f29"))
	var x := x_ini
	while x < x_fin:
		draw_rect(Rect2(x, y_base - 26, 2, 16), Color("12141c"))
		x += 8.0
	draw_rect(Rect2(x_ini, y_base - 23, x_fin - x_ini, 2), Color("12141c"))


func _dibujar_cerca_rota(x_ini: float, x_fin: float, y_base: float) -> void:
	draw_rect(Rect2(x_ini, y_base - 6, x_fin - x_ini, 6), Color("16151a"))
	var x := x_ini + 4.0
	var idx := 0
	while x < x_fin - 4.0:
		idx += 1
		if idx % 5 != 0: # huecos de tablas faltantes
			var incl := -2.0 if idx % 3 == 0 else (1.5 if idx % 2 == 0 else 0.0)
			var alt := 15.0 if idx % 4 != 0 else 10.0
			draw_line(Vector2(x, y_base - 4), Vector2(x + incl, y_base - 4 - alt), Color("1f1815"), 2.5)
		x += 10.0
	draw_line(Vector2(x_ini, y_base - 13), Vector2(x_fin, y_base - 11), Color("181311"), 1.5)
