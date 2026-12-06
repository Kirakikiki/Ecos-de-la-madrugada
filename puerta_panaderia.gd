extends Area2D

@export_file("*.tscn") var destino = ""

var jugador_cerca = false

func _ready():
	body_entered.connect(_on_entra)
	body_exited.connect(_on_sale)
	$Aviso.hide()

func _on_entra(body):
	if body.is_in_group("jugador"):
		jugador_cerca = true
		$Aviso.text = "E: entrar"
		$Aviso.show()

func _on_sale(body):
	if body.is_in_group("jugador"):
		jugador_cerca = false
		$Aviso.hide()

func _unhandled_input(event):
	if jugador_cerca and event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		if destino == "":
			$Aviso.text = "Cerrado"
			return
		get_tree().change_scene_to_file(destino)
