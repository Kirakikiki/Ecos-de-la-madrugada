extends Control

var _es_final_alt: bool = false

func _ready() -> void:
	_es_final_alt = Estado.FINALES_ALT.has(Estado.final_actual)
	_construir_ui()

func _construir_ui() -> void:
	var fondo := ColorRect.new()
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color("0d1220")
	add_child(fondo)

	var label := Label.new()
	if _es_final_alt:
		var datos: Dictionary = Estado.FINALES_ALT[Estado.final_actual]
		label.text = "— %s —\n\nPulsa [E] para volver a empezar" % datos.get("titulo", Estado.final_actual)
	else:
		var acusado: String = Estado.acusado_elegido
		var nombres := {"ernesto": "Ernesto", "gaspar": "Gaspar", "hijo_marta": "El Hijo de Marta"}
		var nombre_elegido: String = nombres.get(acusado, "???")
		label.text = "Acusaste a:\n%s\n\nAqui debe conectarse con las pantallas de final" % nombre_elegido

	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.add_theme_color_override("font_color", Color("e8d8b0"))
	add_child(label)

func _unhandled_input(event: InputEvent) -> void:
	if _es_final_alt and (event.is_action_pressed("interactuar") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		Estado.reiniciar_partida()
		Estado.ir_a_cabina()
