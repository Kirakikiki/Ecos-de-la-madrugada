extends Control

const RUTA_DIALOGO_ACUSACION := "res://dialogos/final_acusacion.dialogue"
const ESCENA_MENU := "res://pantalla_inicio.tscn"
const FuenteTitulo: Font = preload("res://ui/fuentes/cinzel_titulo.tres")
const FuenteCursiva: Font = preload("res://ui/fuentes/AveriaSerifLibre-Italic.ttf")

const RETRATOS := {
	"ernesto": "res://assets/sospechosos/ernesto.jpg",
	"gaspar": "res://assets/sospechosos/gaspar.jpg",
	"hijo_marta": "res://assets/sospechosos/hijo_marta.jpg"
}

const TITULOS_CIERRE := {
	"rescate": "Amanecer en la loma",
	"demasiado_tarde": "Luz de mañana",
	"huida": "Puerta vacía",
	"silencio": "Línea muerta",
	"error_ernesto": "Manos de harina",
	"error_gaspar": "Calle encendida",
	"final_farolas": "El farolero",
	"final_migas": "Migas de pan"
}

var _retrato: TextureRect
var _titulo_lbl: Label
var _sub_lbl: Label
var _musica: AudioStreamPlayer
var _desenlace_id: String = ""
var _listo_para_salir: bool = false
var _saliendo: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Estado.detener_musica()
	Estado.detener_todos_los_efectos()
	Estado.juego_terminado.connect(_on_juego_terminado)

	_construir_ui()
	_ejecutar_secuencia()


func _on_juego_terminado(final_id: String) -> void:
	_desenlace_id = final_id


func _construir_ui() -> void:
	var fondo := ColorRect.new()
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color("07080d")
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)

	if ResourceLoader.exists("res://assets/cabina/imagen de fondo.jpg"):
		var cabina_bg := TextureRect.new()
		cabina_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		cabina_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		cabina_bg.texture = load("res://assets/cabina/imagen de fondo.jpg")
		cabina_bg.modulate = Color(0.35, 0.34, 0.42, 0.28)
		cabina_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(cabina_bg)

	_retrato = TextureRect.new()
	_retrato.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_retrato.offset_top = 12
	_retrato.offset_bottom = 112
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato.modulate = Color(0.88, 0.82, 0.72, 0.0)

	var ruta_img: String = RETRATOS.get(Estado.acusado_elegido, "")
	if ruta_img != "" and ResourceLoader.exists(ruta_img):
		_retrato.texture = load(ruta_img)
	add_child(_retrato)

	_titulo_lbl = Label.new()
	_titulo_lbl.set_anchors_preset(Control.PRESET_CENTER)
	_titulo_lbl.offset_left = -150
	_titulo_lbl.offset_right = 150
	_titulo_lbl.offset_top = -18
	_titulo_lbl.offset_bottom = 6
	_titulo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_titulo_lbl.add_theme_font_override("font", FuenteTitulo)
	_titulo_lbl.add_theme_color_override("font_color", Color("e8b86a"))
	_titulo_lbl.add_theme_font_size_override("font_size", 11)
	_titulo_lbl.modulate.a = 0.0
	add_child(_titulo_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.set_anchors_preset(Control.PRESET_CENTER)
	_sub_lbl.offset_left = -150
	_sub_lbl.offset_right = 150
	_sub_lbl.offset_top = 10
	_sub_lbl.offset_bottom = 28
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_override("font", FuenteCursiva)
	_sub_lbl.add_theme_color_override("font_color", Color("9e9278"))
	_sub_lbl.add_theme_font_size_override("font_size", 7)
	_sub_lbl.text = "Pulsa [E] para volver al menú"
	_sub_lbl.modulate.a = 0.0
	add_child(_sub_lbl)

	_musica = AudioStreamPlayer.new()
	_musica.name = "MusicaFinal"
	add_child(_musica)


func _ejecutar_secuencia() -> void:
	await get_tree().create_timer(0.6).timeout
	_iniciar_musica_ambiente()

	if Estado.final_actual.begins_with("acusa_"):
		if _retrato.texture != null:
			var t_in := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t_in.tween_property(_retrato, "modulate:a", 0.85, 1.4)
			await t_in.finished

		var recurso = load(RUTA_DIALOGO_ACUSACION)
		if recurso != null:
			DialogueManager.show_dialogue_balloon(recurso, "veredicto")
			await DialogueManager.dialogue_ended

		if _retrato.texture != null:
			var t_out := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			t_out.tween_property(_retrato, "modulate:a", 0.0, 0.9)
			await t_out.finished
	else:
		_desenlace_id = Estado.final_actual

	_titulo_lbl.text = "— %s —" % TITULOS_CIERRE.get(_desenlace_id, "Fin del turno")
	var t_cierre := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t_cierre.tween_property(_titulo_lbl, "modulate:a", 1.0, 1.1)
	t_cierre.tween_property(_sub_lbl, "modulate:a", 1.0, 1.4)
	await t_cierre.finished

	_listo_para_salir = true


func _unhandled_input(event: InputEvent) -> void:
	if not _listo_para_salir or _saliendo:
		return
	if event.is_action_pressed("interactuar") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_salir_al_menu()


func _salir_al_menu() -> void:
	if _saliendo:
		return
	_saliendo = true
	Estado.detener_todos_los_efectos()
	if _musica.playing:
		var t_mus := create_tween()
		t_mus.tween_property(_musica, "volume_db", -50.0, 0.8)
		await t_mus.finished

	Guardado.reiniciar_partida()
	if ResourceLoader.exists(ESCENA_MENU):
		Estado.saltar_intro_menu = true
		Transicion.cambiar_escena(ESCENA_MENU, "", 0.6)
	else:
		Estado.ir_a_cabina()


func _iniciar_musica_ambiente() -> void:
	var ruta := "res://audio/tension.mp3"
	if Estado.acusado_elegido == "hijo_marta" and Estado.autoridades_avisadas:
		ruta = "res://audio/calma.mp3"
	if ResourceLoader.exists(ruta):
		_musica.stream = load(ruta)
		_musica.volume_db = -42.0
		_musica.play()
		create_tween().tween_property(_musica, "volume_db", -12.0, 2.2)
