extends PanelContainer

class_name SlotPalabra

const NOMBRES_MOSTRADOS := {
	"fotografia": "Fotografía"
}

@onready var palabra: Label = %palabra

var clave = ""

func _ready() -> void:
	vaciar()

func llenar(c: String):
	clave = c
	palabra.text = NOMBRES_MOSTRADOS.get(c, c.capitalize())
	tooltip_text = Diario.NOTAS.get(c, "")

func vaciar():
	clave = ""
	palabra.text = ""
	tooltip_text = ""

func estaVacio () -> bool:
	return clave == ""
