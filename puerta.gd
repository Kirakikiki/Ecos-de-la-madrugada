extends Area2D

@export_file("*.tscn") var destino = ""
@export var peligroso = false
@export var requisito = ""
@export var cobra_pa = true    # desactívalo si el costo lo pagan las pistas de adentro

var jugador_cerca = false

func _ready():
	body_entered.connect(_on_entra)
	body_exited.connect(_on_sale)
	$Aviso.hide()
	if requisito != "" and not Estado.desbloqueado(requisito):
		hide()
		monitoring = false

func costo() -> int:
	if not cobra_pa:
		return 0
	return 2 if peligroso else 1

func _on_entra(body):
	if body.is_in_group("jugador"):
		jugador_cerca = true
		if costo() == 0:
			$Aviso.text = "E: entrar"
		else:
			$Aviso.text = "E: entrar (%d PA)" % costo()
		$Aviso.show()

func _on_sale(body):
	if body.is_in_group("jugador"):
		jugador_cerca = false
		$Aviso.hide()

func _unhandled_input(event):
	if not (jugador_cerca and event.is_action_pressed("interactuar")):
		return
	get_viewport().set_input_as_handled()

	var c = costo()
	if c > 0 and not Estado.gastar_pa(c):
		$Aviso.text = "No te alcanzan los PA"
		return

	# Si pagó su último PA, la noche termina y pasa a la radio
	if c > 0 and Estado.pa <= 0:
		await get_tree().create_timer(0.35).timeout    # deja ver cómo se apaga el punto
		Estado.terminar_investigacion()
		return

	if destino != "":
		get_tree().change_scene_to_file(destino)
