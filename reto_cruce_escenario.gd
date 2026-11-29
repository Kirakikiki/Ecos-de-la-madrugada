extends Node2D

func _draw() -> void:
	# Acera izquierda (inicio)
	draw_rect(Rect2(0, 0, 48, 192), Color("3c414f"))
	draw_rect(Rect2(46, 0, 3, 192), Color("5a6070"))

	# Calzada vertical de 4 carriles
	draw_rect(Rect2(49, 0, 247, 192), Color("1d2028"))

	# Acera derecha (meta: al otro lado)
	draw_rect(Rect2(296, 0, 48, 192), Color("3c414f"))
	draw_rect(Rect2(295, 0, 3, 192), Color("5a6070"))

	# Paso peatonal horizontal (cebra) en el centro
	for x in range(56, 288, 14):
		draw_rect(Rect2(x, 82, 8, 44), Color(0.84, 0.84, 0.80, 0.65))

	# Líneas discontinuas verticales entre carriles
	for y in range(6, 188, 20):
		if y < 74 or y > 130:
			draw_rect(Rect2(110, y, 1.5, 11), Color(0.75, 0.75, 0.72, 0.45))
			draw_rect(Rect2(233, y, 1.5, 11), Color(0.75, 0.75, 0.72, 0.45))

	# Doble línea amarilla central vertical
	draw_rect(Rect2(170, 0, 1.5, 192), Color(0.85, 0.66, 0.18, 0.72))
	draw_rect(Rect2(173, 0, 1.5, 192), Color(0.85, 0.66, 0.18, 0.72))

	# Semáforos dañados (muy visibles en ambas aceras junto al paso peatonal)
	var estado: int = int(get_meta("semaforo_estado", 0))
	var chispa: bool = bool(get_meta("semaforo_chispa", false))
	_dibujar_semaforo_danado(Vector2(36, 72), estado, chispa, 1.0)
	_dibujar_semaforo_danado(Vector2(308, 72), estado, chispa, -1.0)


func _dibujar_semaforo_danado(base: Vector2, estado: int, chispa: bool, lado: float) -> void:
	# Sombra de la base
	draw_circle(base + Vector2(0, 2), 4.0, Color(0, 0, 0, 0.4))
	# Poste metálico ligeramente torcido por el daño
	var tope := base + Vector2(lado * 2.0, -34.0)
	draw_line(base, tope, Color("2e333d"), 3.2)
	draw_line(base, tope, Color("4b5263"), 1.0)

	# Caja del semáforo inclinada/dañada
	var caja_pos := tope + Vector2(-6.0, -24.0)
	draw_rect(Rect2(caja_pos, Vector2(12, 26)), Color("121418"))
	draw_rect(Rect2(caja_pos + Vector2(1, 1), Vector2(10, 24)), Color("1f242e"))

	# Viseras de los focos
	for dy in [5.0, 13.0, 21.0]:
		draw_rect(Rect2(caja_pos.x - 1, caja_pos.y + dy - 3.5, 14, 1.5), Color("0d0f14"))

	# Luces: 0=rojo, 1=amarillo, 2=rojo+amarillo (cortocircuito), 3=apagado
	var c_rojo := Color("ff3b30") if (estado == 0 or estado == 2) else Color("3a1515")
	var c_amar := Color("ffcc00") if (estado == 1 or estado == 2) else Color("3a3010")
	var c_verd := Color("204028")
	draw_circle(caja_pos + Vector2(6, 5.5), 2.7, c_rojo)
	draw_circle(caja_pos + Vector2(6, 13.5), 2.7, c_amar)
	draw_circle(caja_pos + Vector2(6, 21.5), 2.7, c_verd)

	# Chispas eléctricas cuando falla
	if chispa:
		var origen := caja_pos + Vector2(6.0 + lado * 5.0, 12.0)
		draw_line(origen, origen + Vector2(lado * 6.0, -4.0), Color("fff0a0"), 1.2)
		draw_line(origen, origen + Vector2(lado * 5.0, 5.0), Color("ffae33"), 1.2)
		draw_circle(origen, 2.0, Color("ffffff"))
