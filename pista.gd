
extends Area2D

@export var id: String = ""  # Debe coincidir con una clave de Catalogo.PISTAS
@export var costo = 1

var cerca: bool = false
var peligrosa: bool:
	get:
		var datos = Catalogo.PISTAS.get(id)
		if datos == null:
			return false
		return int(datos.get("costo", 1)) >= 2

func _ready() -> void:
	body_entered.connect(_on_entra)
	body_exited.connect(_on_sale)

	var datos = Catalogo.PISTAS.get(id)

	if datos == null:
		push_warning("Pista sin datos en el catálogo: " + id)
		hide()
		monitoring = false
		return

	# Solo aparece si el jugador tiene alguna de las palabras
	# o pistas requeridas.
	if not Estado.desbloqueado_alguno(datos["requisitos"]):
		hide()
		monitoring = false
		return

	# Si ya la examinó, el brillo se apaga.
	if Estado.tiene_hallazgo(id):
		hide()
		monitoring = false
		return


# ---------------------------------------------------------
# DETECTAR AL JUGADOR
# ---------------------------------------------------------

func _on_entra(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		cerca = true


func _on_sale(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		cerca = false


# ---------------------------------------------------------
# INTERACCIÓN CON LA PISTA
# ---------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not (cerca and event.is_action_pressed("interactuar")):
		return

	get_viewport().set_input_as_handled()

	# Comprueba si es una pista nueva.
	var es_nueva: bool = not Estado.tiene_hallazgo(id)

	var datos = Catalogo.PISTAS.get(id)

	if datos == null:
		push_warning("No se encontraron datos para la pista: " + id)
		return

	# Las pistas ya examinadas no consumen PA.
	if es_nueva:
		var costo_catalogo: int = int(datos.get("costo", 1))

		# Las pistas de 2 PA o más requieren superar un reto.
		# Los PA se cobran después de superar el reto.
		if costo_catalogo >= 2 and id not in Estado.retos_superados:
			Estado.interactuo_en_calle = true
			Estado.reto_actual = id
			Estado.posicionPista = global_position  # dónde estaba la pista
			Estado.posicion_retorno_reto = global_position
			var escena_actual := get_tree().current_scene
			Estado.escena_origen_reto = escena_actual.scene_file_path if escena_actual != null else ""
			Estado.ir_a_reto()
			return

		# Si quedan menos PA que el costo de la pista,
		# se gastan los disponibles para evitar quedar atascado.
		var costo: int = clampi(
			costo_catalogo,
			1,
			maxi(Estado.pa, 1)
		)

		if not Estado.gastar_pa(costo):
			print("Sin puntos de acción")
			return

	# Registra que el jugador interactuó en la calle.
	Estado.interactuo_en_calle = true

	# Registra el hallazgo sin duplicarlo.
	Estado.registrar_hallazgo(id)

	# Apaga el brillo de la pista.
	$Brillo.hide()

	print("Pista examinada: ", id)

	# Busca el visor de pistas.
	var visor = get_tree().get_first_node_in_group("visor")

	if visor:
		visor.mostrar(id)

		# Si era una pista nueva y se acabaron los PA,
		# espera a que el jugador cierre la tarjeta.
		if es_nueva and Estado.pa <= 0:
			await visor.cerrado
			Estado.terminar_investigacion()

	else:
		push_warning("No hay ningún nodo en el grupo 'visor'")

		# Si no existe el visor, igualmente termina
		# la investigación cuando se agotaron los PA.
		if es_nueva and Estado.pa <= 0:
			Estado.terminar_investigacion()
