extends Node2D

const ANCHO := 720.0


func _draw() -> void:
	# Cielo nocturno profundo y misterioso
	draw_rect(Rect2(0, -64, ANCHO, 200), Color("0b0e1a"))
	draw_rect(Rect2(0, 76, ANCHO, 56), Color("111526"))

	# Luna llena pálida y halo
	draw_circle(Vector2(130, 26), 22.0, Color(0.75, 0.80, 0.95, 0.08))
	draw_circle(Vector2(130, 26), 14.0, Color(0.82, 0.86, 0.98, 0.14))
	draw_circle(Vector2(130, 26), 9.0, Color("dce3f5"))

	# Estrellas tenues
	var estrellas := [
		Vector2(34, 18), Vector2(76, 35), Vector2(185, 14), Vector2(240, 32),
		Vector2(298, 20), Vector2(590, 22), Vector2(640, 14), Vector2(692, 34),
		Vector2(54, 52), Vector2(212, 48), Vector2(615, 44)
	]
	for e in estrellas:
		draw_rect(Rect2(e, Vector2(1.5, 1.5)), Color(0.85, 0.9, 1.0, 0.55))

	# Neblina lejana sobre el borde superior de la acera
	draw_rect(Rect2(0, 102, ANCHO, 28), Color(0.16, 0.19, 0.28, 0.45))

	# Siluetas de árboles secos y reja del atrio detrás de la acera superior (y=128)
	_dibujar_arbol(Vector2(82, 128), 1.0)
	_dibujar_arbol(Vector2(250, 128), 0.85)
	_dibujar_arbol(Vector2(635, 128), 1.05)

	# Muro bajo y reja de hierro a ambos lados de la iglesia
	_dibujar_reja(0.0, 342.0, 128.0)
	_dibujar_reja(558.0, ANCHO, 128.0)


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
