extends Area2D

@export var id = ""    # debe coincidir con una clave de Catalogo.PISTAS

var cerca = false

func _ready():
	body_entered.connect(_on_entra)
	body_exited.connect(_on_sale)

	var datos = Catalogo.PISTAS.get(id)
	if datos == null:
		push_warning("Pista sin datos en el catálogo: " + id)
		hide()
		monitoring = false
		return

	# Solo aparece si el jugador tiene alguna de las palabras o pistas requeridas
	if not Estado.desbloqueado_alguno(datos["requisitos"]):
		hide()
		monitoring = false
		return

	# Si ya la examinó, el brillo se apaga
	if Estado.tiene_hallazgo(id):
		$Brillo.hide()

func _on_entra(body):
	if body.is_in_group("jugador"):
		cerca = true

func _on_sale(body):
	if body.is_in_group("jugador"):
		cerca = false

func _unhandled_input(event):
	if not (cerca and event.is_action_pressed("interactuar")):
		return
	get_viewport().set_input_as_handled()

	var es_nueva = not Estado.tiene_hallazgo(id)

	if es_nueva:
		var costo_catalogo = Catalogo.PISTAS[id].get("costo", 1)

		# Las pistas de 2 PA o más piden superar un reto primero.
		# Los PA se cobran DESPUÉS del reto, cuando el jugador vuelva y la examine.
		if costo_catalogo >= 2 and id not in Estado.retos_superados:
			Estado.reto_actual = id
			Estado.ir_a_reto()
			return

		# Si cuesta más de lo que queda, se gasta lo que queda, para no quedar atascado.
		var costo = clampi(costo_catalogo, 1, maxi(Estado.pa, 1))
		if not Estado.gastar_pa(costo):
			print("Sin puntos de acción")
			return

	Estado.registrar_hallazgo(id)
	$Brillo.hide()

	var visor = get_tree().get_first_node_in_group("visor")
	if visor:
		visor.mostrar(id)
		# Si se acabaron los PA, espera a que el jugador cierre la tarjeta
		if es_nueva and Estado.pa <= 0:
			await visor.cerrado
			Estado.terminar_investigacion()
	else:
		push_warning("No hay ningún nodo en el grupo 'visor'")
		if es_nueva and Estado.pa <= 0:
			Estado.terminar_investigacion()
