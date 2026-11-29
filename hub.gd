extends Control

const COLOR_ACTIVO = Color("#FFFFFF")
const COLOR_GASTADO = Color("#454545")

@onready var puntos = [
	$BarraPuntosAccion/VBoxContainer/HBoxContainer/Punto1,
	$BarraPuntosAccion/VBoxContainer/HBoxContainer/Punto2,
	$BarraPuntosAccion/VBoxContainer/HBoxContainer/Punto3
]

var anterior = -1

func _ready() -> void:
	# Cada punto necesita su propio material, o cambiarían los tres a la vez
	print("HUD cargado en: ", get_tree().current_scene.name, " | PA: ", Estado.pa)
	for p in puntos:
		if p.material:
			p.material = p.material.duplicate()
	Estado.pa_cambio.connect(actualizar_puntos)
	actualizar_puntos(Estado.pa)

func actualizar_puntos(valor: int) -> void:
	for i in range(puntos.size()):
		var material = puntos[i].material as ShaderMaterial
		if material == null:
			continue
		material.set_shader_parameter("color_circulo", COLOR_ACTIVO if i < valor else COLOR_GASTADO)
		# Pulso en los puntos que se acaban de gastar
		if anterior != -1 and i >= valor and i < anterior:
			pulso(puntos[i])
	anterior = valor

func pulso(nodo: Control) -> void:
	nodo.pivot_offset = nodo.size / 2
	var t = create_tween()
	t.tween_property(nodo, "scale", Vector2(1.5, 1.5), 0.1)
	t.tween_property(nodo, "scale", Vector2.ONE, 0.2)
