@tool
extends Node2D

const ANCHO := 720.0
const ALTO := 440.0


func _draw() -> void:
	var bancos_niebla := [
		Vector2(360, 74), Vector2(110, 86), Vector2(610, 88),
		Vector2(76, 376), Vector2(636, 384), Vector2(280, 388)
	]
	for m in bancos_niebla:
		draw_circle(m, 52.0, Color(0.55, 0.64, 0.72, 0.055))
		draw_circle(m + Vector2(24, 6), 36.0, Color(0.55, 0.64, 0.72, 0.065))
		draw_circle(m + Vector2(-22, 8), 32.0, Color(0.55, 0.64, 0.72, 0.055))