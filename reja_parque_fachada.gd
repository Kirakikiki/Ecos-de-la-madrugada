@tool
extends Node2D

# Dibuja la fachada frontal de la reja monumental del parque (centrada en Vector2.ZERO,
# colocada en position = Vector2(726, 142) con z_index = 2 sobre el borde de la acera).


func _draw() -> void:
	# Ancho total: 260 px (-130..+130). Entrada central: -34..+34 (68 px).
	var x_izq := -130.0
	var x_pilar_izq := -34.0
	var x_pilar_der := 34.0
	var x_der := 130.0

	# Sombra suave sobre la acera
	draw_rect(Rect2(x_izq, 0, 96, 5), Color(0, 0, 0, 0.38))
	draw_rect(Rect2(x_pilar_der, 0, 96, 5), Color(0, 0, 0, 0.38))

	# Camino de adoquín que cruza el umbral hacia el interior oscuro del parque
	draw_rect(Rect2(-26, -18, 52, 22), Color("1f2534"))
	for sy in range(-16, 4, 6):
		draw_line(Vector2(-24, sy), Vector2(24, sy), Color("151924"), 1.0)

	# Tramos laterales de muro bajo de piedra y reja alta de hierro forjado
	_dibujar_tramo_reja(x_izq, x_pilar_izq)
	_dibujar_tramo_reja(x_pilar_der, x_der)

	# Pilares extremos de piedra
	_dibujar_pilar_piedra(x_izq + 4.0, 42.0, false)
	_dibujar_pilar_piedra(x_der - 4.0, 42.0, false)

	# Pilares principales del portón con faroles de hierro
	_dibujar_pilar_piedra(x_pilar_izq, 54.0, true)
	_dibujar_pilar_piedra(x_pilar_der, 54.0, true)

	# Arco superior de hierro forjado entre los dos pilares centrales
	_dibujar_arco_porton(x_pilar_izq, x_pilar_der)

	# Hojas dobles de la reja entreabiertas hacia adentro
	_dibujar_hoja_abierta(-28.0, -10.0, true)
	_dibujar_hoja_abierta(10.0, 28.0, false)


func _dibujar_tramo_reja(x0: float, x1: float) -> void:
	var w := x1 - x0
	# Zócalo de piedra musgosa
	draw_rect(Rect2(x0, -13, w, 13), Color("12151f"))
	draw_rect(Rect2(x0 + 1, -12, w - 2, 11), Color("282e3f"))
	draw_rect(Rect2(x0 + 1, -13, w - 2, 2), Color("3b4359"))
	# Manchas de musgo
	draw_rect(Rect2(x0 + 14, -6, 9, 4), Color("1c3326"))
	draw_rect(Rect2(x1 - 26, -8, 11, 5), Color("1c3326"))

	# Travesaños horizontales de hierro
	draw_rect(Rect2(x0, -39, w, 2.2), Color("141720"))
	draw_rect(Rect2(x0, -18, w, 2.0), Color("141720"))

	# Barrotes verticales con puntas de lanza envejecidas
	var bx := x0 + 6.0
	var i := 0
	while bx < x1 - 4.0:
		var alto := 32.0 if i % 2 == 0 else 28.0
		draw_rect(Rect2(bx - 1.0, -13.0 - alto, 2.0, alto), Color("151923"))
		draw_rect(Rect2(bx - 0.5, -13.0 - alto, 1.0, alto), Color("262c3b"))
		# Punta de lanza
		var py := -13.0 - alto
		draw_rect(Rect2(bx - 1.5, py - 3.0, 3.0, 3.0), Color("7a6842") if i % 2 == 0 else Color("343b4e"))
		draw_rect(Rect2(bx - 0.5, py - 5.0, 1.0, 2.0), Color("947e50") if i % 2 == 0 else Color("454e66"))
		bx += 7.0
		i += 1


func _dibujar_pilar_piedra(cx: float, alto: float, con_farol: bool) -> void:
	var hw := 7.0 if con_farol else 5.5
	# Contorno oscuro
	draw_rect(Rect2(cx - hw - 1, -alto - 1, (hw + 1) * 2, alto + 3), Color("0e1118"))
	# Cuerpo de sillares de piedra
	draw_rect(Rect2(cx - hw, -alto, hw * 2, alto + 1), Color("2c3244"))
	draw_rect(Rect2(cx - hw + 1.5, -alto + 2, (hw - 1.5) * 2, alto - 3), Color("363d52"))
	# Juntas horizontales de bloques
	var jy := -8.0
	while jy > -alto + 6.0:
		draw_line(Vector2(cx - hw, jy), Vector2(cx + hw, jy), Color("1b1f2c"), 1.0)
		jy -= 9.0
	# Cornisa superior de piedra
	draw_rect(Rect2(cx - hw - 2, -alto - 4, (hw + 2) * 2, 4), Color("444d66"))
	draw_rect(Rect2(cx - hw - 1, -alto - 6, (hw + 1) * 2, 2), Color("2b3142"))

	if con_farol:
		# Farol de hierro forjado sobre el pilar
		draw_rect(Rect2(cx - 2, -alto - 9, 4, 3), Color("151821"))
		draw_rect(Rect2(cx - 4.5, -alto - 18, 9, 9), Color("141720"))
		draw_rect(Rect2(cx - 3.0, -alto - 16.5, 6, 6), Color("ffd482"))
		# Sombrerete del farol
		var pts := PackedVector2Array([
			Vector2(cx - 6, -alto - 18),
			Vector2(cx + 6, -alto - 18),
			Vector2(cx, -alto - 23)
		])
		draw_colored_polygon(pts, Color("141720"))


func _dibujar_arco_porton(x_izq: float, x_der: float) -> void:
	var centro := Vector2((x_izq + x_der) * 0.5, -52.0)
	var radio := (x_der - x_izq) * 0.5
	draw_arc(centro, radio, PI, TAU, 24, Color("12151e"), 3.2)
	draw_arc(centro, radio - 4.0, PI, TAU, 24, Color("252b3b"), 1.6)
	# Placa central del arco y remate
	draw_rect(Rect2(centro.x - 18, centro.y - radio - 4, 36, 8), Color("161a24"))
	draw_rect(Rect2(centro.x - 17, centro.y - radio - 3, 34, 6), Color("282f40"))
	draw_rect(Rect2(centro.x - 12, centro.y - radio - 1, 24, 2), Color("7d6b45"))
	# Cruz / florón de hierro en la cúspide
	draw_line(Vector2(centro.x, centro.y - radio - 4), Vector2(centro.x, centro.y - radio - 11), Color("181c26"), 2.0)
	draw_line(Vector2(centro.x - 3, centro.y - radio - 8), Vector2(centro.x + 3, centro.y - radio - 8), Color("181c26"), 1.5)


func _dibujar_hoja_abierta(x0: float, x1: float, es_izq: bool) -> void:
	# Hoja de reja abatida en perspectiva hacia el interior (-y)
	var y_bisagra := -2.0
	var y_punta := -13.0
	var x_bisagra := x0 if es_izq else x1
	var x_punta := x1 if es_izq else x0

	# Marco superior e inferior en perspectiva
	draw_line(Vector2(x_bisagra, y_bisagra - 40), Vector2(x_punta, y_punta - 38), Color("141821"), 2.2)
	draw_line(Vector2(x_bisagra, y_bisagra - 4), Vector2(x_punta, y_punta - 4), Color("141821"), 2.0)

	for i in 5:
		var t := float(i) / 4.0
		var bx := lerpf(x_bisagra, x_punta, t)
		var by := lerpf(y_bisagra, y_punta, t)
		var h := lerpf(42.0, 39.0, t)
		draw_line(Vector2(bx, by), Vector2(bx, by - h), Color("1c212e"), 1.8)
		draw_rect(Rect2(bx - 1.0, by - h - 2.5, 2.0, 2.5), Color("826f47"))
