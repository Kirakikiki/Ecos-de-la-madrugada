extends Node2D

func _ready() -> void:
	_iniciar_viento_ambiente()
	if Estado.regresando_de_iglesia:
		Estado.regresando_de_iglesia = false
		var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
		if jugador != null:
			jugador.global_position = Vector2(875.0, 170.0)
	call_deferred("_ajustar_colision_pies_jugador")


func _ajustar_colision_pies_jugador() -> void:
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	if jugador == null:
		return
	var col := jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col == null:
		return
	# Colisión centrada solo en los pies para que la cabeza no choque con postes al pasar por debajo
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120.0, 85.0)
	col.shape = rect
	col.scale = Vector2(0.2, 0.2)
	col.position = Vector2(0.0, 36.0)

func _iniciar_viento_ambiente() -> void:
	if ResourceLoader.exists("res://audio/efectos_dialogos/viento.mp3"):
		var viento := AudioStreamPlayer.new()
		viento.name = "VientoAmbiente"
		var st = load("res://audio/efectos_dialogos/viento.mp3")
		if st is AudioStreamMP3:
			st.loop = true
		viento.stream = st
		viento.volume_db = -11.0  # Nivel claro y atmosferico, sin saturar
		viento.finished.connect(viento.play)
		add_child(viento)
		viento.play()
