extends Node

const NUM_ESPACIOS: int = 3
const VERSION_GUARDADO: int = 1
const PREFIJO_ARCHIVO: String = "guardado_"

var _instantanea: Dictionary = {}


func _ready() -> void:
	tomar_instantanea()


# ---------------------------------------------------------
# INSTANTÁNEA DEL INICIO DE LA NOCHE
# ---------------------------------------------------------

func tomar_instantanea() -> void:
	_instantanea = {
		"noche": int(Estado.noche),
		"pa": int(Estado.PA_MAXIMO),
		"diario": _copiar_strings(Estado.diario),
		"credibilidad": int(Estado.credibilidad),
		"confianza_nino": int(Estado.confianza_nino),
		"pistas": _copiar_strings(Estado.pistas),
		"lugares": _copiar_lugares(Estado.lugares),
		"autoridades_avisadas": bool(Estado.autoridades_avisadas),
		"marta_confrontada": bool(Estado.marta_confrontada),
		"tutorial_visto": bool(Estado.tutorial_visto),
		"hallazgos": _copiar_strings(Estado.hallazgos),
		"cruce_superado": bool(Estado.cruce_superado),
		"retos_superados": _copiar_strings(Estado.retos_superados),
		"acusado_elegido": str(Estado.acusado_elegido),
		"final_actual": str(Estado.final_actual),
	}


func reiniciar_partida() -> void:
	Estado.reiniciar_partida()
	if is_instance_valid(Diario) and Diario.has_method("reiniciar"):
		Diario.reiniciar()
	if is_instance_valid(HudPa):
		if HudPa.has_method("refrescar"):
			HudPa.refrescar(false)
		HudPa.hide()
	tomar_instantanea()


# ---------------------------------------------------------
# GUARDADO Y CARGA EN user://
# ---------------------------------------------------------

func guardar_en_espacio(i: int) -> bool:
	if not _espacio_valido(i):
		return false

	if _instantanea.is_empty():
		tomar_instantanea()

	var datos := {
		"version": VERSION_GUARDADO,
		"noche": int(_instantanea.get("noche", 1)),
		"fecha_hora": _fecha_hora_actual(),
		"estado": _instantanea.duplicate(true),
	}

	var nombre_final := "%s%d.json" % [PREFIJO_ARCHIVO, i]
	var nombre_tmp := "%s%d.tmp" % [PREFIJO_ARCHIVO, i]
	var ruta_tmp := "user://" + nombre_tmp

	var f := FileAccess.open(ruta_tmp, FileAccess.WRITE)
	if f == null:
		push_warning("No se pudo abrir temporal de guardado: " + ruta_tmp)
		return false

	f.store_string(JSON.stringify(datos, "\t"))
	f.flush()
	f.close()

	var dir := DirAccess.open("user://")
	if dir == null:
		push_warning("No se pudo acceder a user:// para renombrar guardado.")
		return false

	var err := dir.rename(nombre_tmp, nombre_final)
	if err != OK:
		if dir.file_exists(nombre_final):
			dir.remove(nombre_final)
			err = dir.rename(nombre_tmp, nombre_final)
		if err != OK:
			push_warning("No se pudo renombrar %s -> %s (err=%d)" % [nombre_tmp, nombre_final, err])
			return false

	return true


func cargar_de_espacio(i: int) -> bool:
	var datos := _leer_archivo(i)
	if datos.is_empty():
		return false

	var estado_dict: Dictionary = datos["estado"]
	_aplicar_instantanea(estado_dict)

	get_tree().paused = false
	if is_instance_valid(HudPa):
		if HudPa.has_method("refrescar"):
			HudPa.refrescar(false)
		HudPa.hide()
	if is_instance_valid(Diario):
		if Diario.has_method("reiniciar"):
			Diario.reiniciar()
		else:
			Diario.hide()

	tomar_instantanea()
	Estado.ir_a_cabina()
	return true


func existe_espacio(i: int) -> bool:
	return not _leer_archivo(i).is_empty()


func existe_algun_guardado() -> bool:
	for i in range(1, NUM_ESPACIOS + 1):
		if existe_espacio(i):
			return true
	return false


func info_espacio(i: int) -> Dictionary:
	var datos := _leer_archivo(i)
	if datos.is_empty():
		return {
			"ocupado": false,
			"noche": 0,
			"fecha_hora": "",
		}

	return {
		"ocupado": true,
		"noche": int(datos.get("noche", 1)),
		"fecha_hora": str(datos.get("fecha_hora", "")),
	}


# ---------------------------------------------------------
# UTILIDADES INTERNAS
# ---------------------------------------------------------

func _espacio_valido(i: int) -> bool:
	return i >= 1 and i <= NUM_ESPACIOS


func _ruta_espacio(i: int) -> String:
	return "user://%s%d.json" % [PREFIJO_ARCHIVO, i]


func _leer_archivo(i: int) -> Dictionary:
	if not _espacio_valido(i):
		return {}

	var ruta := _ruta_espacio(i)
	if not FileAccess.file_exists(ruta):
		return {}

	var texto := FileAccess.get_file_as_string(ruta)
	if texto.strip_edges() == "":
		return {}

	var json := JSON.new()
	if json.parse(texto) != OK:
		return {}

	if not (json.data is Dictionary):
		return {}

	var datos: Dictionary = json.data
	if int(datos.get("version", -1)) != VERSION_GUARDADO:
		return {}

	if not (datos.get("estado") is Dictionary):
		return {}

	var noche_guardada := int(datos.get("noche", 0))
	if not Estado.ORDEN.has(noche_guardada):
		return {}

	return datos


func _aplicar_instantanea(d: Dictionary) -> void:
	Estado.detener_musica()
	Estado.detener_todos_los_efectos()

	Estado.noche = clampi(int(d.get("noche", 1)), 1, 6)
	Estado.pa = Estado.PA_MAXIMO
	Estado.pa_cambio.emit(Estado.pa)
	if is_instance_valid(HudPa) and HudPa.has_method("refrescar"):
		HudPa.refrescar(false)

	Estado.diario.clear()
	for p in d.get("diario", []):
		var s := str(p)
		if s != "" and s not in Estado.diario:
			Estado.diario.append(s)

	Estado.credibilidad = int(d.get("credibilidad", 0))
	Estado.confianza_nino = int(d.get("confianza_nino", Estado.CONFIANZA_INICIAL))

	Estado.pistas.clear()
	for p in d.get("pistas", []):
		var s := str(p)
		if s != "" and s not in Estado.pistas:
			Estado.pistas.append(s)

	Estado.lugares.clear()
	var lugs = d.get("lugares", {})
	if lugs is Dictionary:
		for k in lugs.keys():
			Estado.lugares[str(k)] = bool(lugs[k])

	Estado.autoridades_avisadas = bool(d.get("autoridades_avisadas", false))
	Estado.marta_confrontada = bool(d.get("marta_confrontada", false))
	Estado.tutorial_visto = bool(d.get("tutorial_visto", false))

	Estado.hallazgos.clear()
	for h in d.get("hallazgos", []):
		var s := str(h)
		if s != "" and s not in Estado.hallazgos:
			Estado.hallazgos.append(s)

	Estado.cruce_superado = bool(d.get("cruce_superado", false))

	Estado.retos_superados.clear()
	for r in d.get("retos_superados", []):
		var s := str(r)
		if s != "" and s not in Estado.retos_superados:
			Estado.retos_superados.append(s)

	Estado.introduccion_calle_mostrada = false
	Estado.interactuo_en_calle = false
	Estado.regresando_de_calle = false
	Estado.regresando_de_iglesia = false
	Estado.regresando_de_interior_iglesia = false
	Estado.regresando_de_parque = false
	Estado.reto_actual = ""
	Estado.escena_origen_reto = ""
	Estado.posicionPista = Vector2.ZERO
	Estado.posicion_retorno_reto = Vector2.ZERO
	Estado.pista_recien_guardada = ""
	Estado.acusado_elegido = str(d.get("acusado_elegido", ""))
	Estado.final_actual = str(d.get("final_actual", ""))


func _copiar_strings(origen: Array) -> Array:
	var out: Array = []
	for item in origen:
		out.append(str(item))
	return out


func _copiar_lugares(origen: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in origen.keys():
		out[str(k)] = bool(origen[k])
	return out


func _fecha_hora_actual() -> String:
	var dt := Time.get_datetime_dict_from_system()
	return "%02d/%02d/%04d %02d:%02d" % [
		int(dt.get("day", 1)),
		int(dt.get("month", 1)),
		int(dt.get("year", 2026)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
	]
