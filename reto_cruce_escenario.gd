extends Node2D

func _draw() -> void:
	# El asfalto, aceras, bordillos y el paso peatonal desgastado vienen ahora de Suelo y Borde_suelo (mismos tiles reales que calle.tscn)
	var estado: int = int(get_meta("semaforo_estado", 0))
	var chispa: bool = bool(get_meta("semaforo_chispa", false))
	_dibujar_semaforo_danado(Vector2(62, 78), estado, chispa, 1.0)
	_dibujar_semaforo_danado(Vector2(288, 78), estado, chispa, -1.0)


func _dibujar_semaforo_danado(base: Vector2, estado: int, chispa: bool, lado: float) -> void:
	draw_circle(base + Vector2(0, 2), 4.5, Color(0, 0, 0, 0.45))
	var tope := base + Vector2(lado * 2.0, -34.0)
	draw_line(base, tope, Color("111318"), 4.2)
	draw_line(base, tope, Color("2e333d"), 2.2)

	var caja_pos := tope + Vector2(-6.0, -24.0)
	draw_rect(Rect2(caja_pos - Vector2(1, 1), Vector2(14, 28)), Color("0c0e12"))
	draw_rect(Rect2(caja_pos, Vector2(12, 26)), Color("1f242e"))

	for dy in [5.0, 13.0, 21.0]:
		draw_rect(Rect2(caja_pos.x - 1, caja_pos.y + dy - 3.5, 14, 1.5), Color("0d0f14"))

	var c_rojo := Color("ff3b30") if (estado == 0 or estado == 2) else Color("3a1515")
	var c_amar := Color("ffcc00") if (estado == 1 or estado == 2) else Color("3a3010")
	var c_verd := Color("204028")
	draw_circle(caja_pos + Vector2(6, 5.5), 2.7, c_rojo)
	draw_circle(caja_pos + Vector2(6, 13.5), 2.7, c_amar)
	draw_circle(caja_pos + Vector2(6, 21.5), 2.7, c_verd)

	if chispa:
		var origen := caja_pos + Vector2(6.0 + lado * 5.0, 12.0)
		draw_line(origen, origen + Vector2(lado * 6.0, -4.0), Color("fff0a0"), 1.2)
		draw_line(origen, origen + Vector2(lado * 5.0, 5.0), Color("ffae33"), 1.2)
		draw_circle(origen, 2.0, Color("ffffff"))
