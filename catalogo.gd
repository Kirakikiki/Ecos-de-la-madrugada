extends Node

# Una entrada por pista. "requisitos": basta UNO de ellos (palabra, pista de diálogo o lugar).
const PISTAS = {
	"canasta_pan": {
		"hilo": "migas",
		"titulo": "Canasta de pan",
		"imagen": "res://imagenes/pistas/canasta_pan.png",
		"texto": "Junto al umbral de la panadería, cubierta con un paño blanco recién lavado. Las migas del fondo todavía están tibias.",
		"requisitos": ["panes", "panes_desaparecidos"],
		"costo": 2,
		"reto": {"duracion": 10, "vidas": 3, "intervalo": 1.3, "velocidad": 150}
	},
	"soga_campana": {
		"titulo": "Soga de la campana",
		"imagen": "res://imagenes/pistas/soga_campana.png",
		"texto": "Cuelga tensa y quieta hasta el suelo. Afuera no corre ni una gota de viento esta madrugada: alguien la tocó a mano.",
		"requisitos": ["campanas"],
	},

	# Noche 2
	"dibujo_nino": {
		"hilo": "caso",
		"titulo": "Dibujo de crayón",
		"imagen": "res://imagenes/pistas/dibujo_nino.png",
		"texto": "Arrancado de un cuaderno escolar: una casa, una escalera hacia abajo y una sombra larguísima. En un cuadrito diminuto dice: «estoy aquí».",
		"requisitos": ["puerta"]
	},
	"poste_farola_7": {
		"hilo": "farolas",
		"titulo": "Poste de la farola siete",
		"imagen": "res://imagenes/pistas/poste_farola_7.png",
		"texto": "Una muesca de hierro saltó la pintura a la altura del pecho. Al pie quedó un farol de aceite apagado con la letra «G» grabada; aún huele a humo.",
		"requisitos": ["farola"],
		"costo": 2,
		"reto": {"duracion": 12, "vidas": 3, "intervalo": 1.0, "velocidad": 210}
	},

	# Noche 3
	"zapato_barro": {
		"hilo": "caso",
		"titulo": "Zapato infantil",
		"imagen": "res://imagenes/pistas/zapato_barro.png",
		"texto": "Uno solo, pequeño y con los cordones sueltos. La suela guarda la misma arcilla rojiza que baja del camino viejo.",
		"requisitos": ["barro"],
		"costo": 2,
		"reto": {"duracion": 11, "vidas": 3, "intervalo": 0.75, "velocidad": 270}
	},
	"foto_apagon": {
		"hilo": "apagon",
		"titulo": "Fotografía del apagón",
		"imagen": "res://imagenes/pistas/foto_apagon.png",
		"texto": "Comida por el salitre y la humedad. Al fondo de la calle asoma una figura junto a la casa clausurada; detrás quedan una fecha y dos iniciales casi ilegibles.",
		"requisitos": ["fotografia"]
	},

	# Noche 4
	"reloj_torre": {
		"hilo": "apagon",
		"titulo": "Reloj de la torre",
		"imagen": "res://imagenes/pistas/reloj_torre.png",
		"texto": "Las agujas siguen trabadas en las 3:12. Frente al atrio alguien dejó una silla vieja acomodada para sentarse a vigilarlo.",
		"requisitos": ["torre"]
	},
	"llavero": {
		"hilo": "caso",
		"titulo": "Llavero con tres llaves",
		"imagen": "res://imagenes/pistas/llavero.png",
		"texto": "Pesa en la palma y tintinea fuerte al menor roce. La llave más oxidada lleva grabada en la cabeza una estrella de puntas torcidas.",
		"requisitos": ["rendija"]
	},
	"tabla_estrella": {
		"hilo": "caso",
		"titulo": "Tabla con una estrella",
		"imagen": "res://imagenes/pistas/tabla_estrella.png",
		"texto": "Tallada a pulso con navaja, torcida a propósito. Al reverso, con trazo apresurado de adulto, escribieron: «no abrir». La astilla es reciente.",
		"requisitos": ["rendija"]
	},

	# Noche 5
	"carta_marta": {
		"hilo": "caso",
		"titulo": "Carta sin enviar",
		"imagen": "res://imagenes/pistas/carta_marta.png",
		"texto": "Un sobre doblado en cuatro, sin timbre ni nombre afuera: «No me pidas explicaciones hoy; enciérrate y no salgas esta madrugada». La tinta se corrió con agua.",
		"requisitos": ["errores"],
		"costo": 2,
		"reto": {"duracion": 15, "vidas": 3, "intervalo": 0.55, "velocidad": 340}
	},
	"foto_rota": {
		"hilo": "caso",
		"titulo": "Fotografía rota",
		"imagen": "res://imagenes/pistas/foto_rota.png",
		"texto": "Una mujer joven abraza a un muchacho frente al pórtico de la casa vieja. Arrancaron el costado derecho a tirones; solo quedó una mano grande apoyada en su hombro.",
		"requisitos": ["casa"]
	},
	"llave_sotano": {
		"hilo": "caso",
		"titulo": "Llave con cinta roja",
		"imagen": "res://imagenes/pistas/llave_sotano.png",
		"texto": "Apareció deslizada por la ranura de correo de la radio. El papel atado al aro dice apenas: «Por atrás, en la puerta baja». Sin firma.",
		"requisitos": ["casa"],
		"costo": 2,
		"reto": {"duracion": 18, "vidas": 3, "intervalo": 0.55, "velocidad": 340}
	},

	# Hilos secundarios (con sus rutas de imagen del proyecto)
	"libreta_gaspar": {
		"hilo": "farolas",
		"titulo": "Libreta de Gaspar",
		"imagen": "res://imagenes/pistas/libreta_gaspar.png",
		"texto": "Cada poste apagado figura con número y minuto exacto. Si se unen en un plano, trazan un corredor oscuro directo hacia el camino viejo.",
		"requisitos": ["farola_7", "marca_poste"],
		"costo": 1,
	},
	"caja_electrica": {
		"hilo": "farolas",
		"titulo": "Caja de las farolas",
		"imagen": "res://imagenes/pistas/caja_electrica.png",
		"texto": "El candado cede sin chirriar y la palanca no tiene polvo. Alguien viene bajando la cuchilla a mano, cuadra por cuadra.",
		"requisitos": ["farola", "marca_poste"],
		"costo": 1,
	},
	"llaves_farolero": {
		"hilo": "farolas",
		"titulo": "Llaves del farolero",
		"imagen": "res://imagenes/pistas/llaves_farolero.png",
		"texto": "Un aro municipal que abre todos los registros eléctricos del barrio. En el gancho falta una sola: la del sector del camino viejo.",
		"requisitos": ["torre", "hombre_alto_farola"],
		"costo": 2,
	},
	"libreta_torre": {
		"hilo": "apagon",
		"titulo": "Libreta de la torre",
		"imagen": "res://imagenes/pistas/libreta_torre.png",
		"texto": "El libro parroquial salta directo a abril: arrancaron de cuajo el folio de aquella madrugada de las 3:12.",
		"requisitos": ["gente", "reloj_3_12"],
		"costo": 1,
	},
	"lista_nombres": {
		"hilo": "apagon",
		"titulo": "Lista de nombres",
		"imagen": "res://imagenes/pistas/lista_nombres.png",
		"texto": "Treinta y un apellidos escritos con la misma pluma. Uno tachado por año; la última raya tiene tinta de esta misma semana.",
		"requisitos": ["gente", "fotografia"],
		"costo": 2,
	},
	"migas_sendero": {
		"hilo": "migas",
		"titulo": "Migas en el camino",
		"imagen": "res://imagenes/pistas/migas_sendero.png",
		"texto": "Arrancan frente a la panadería y se pierden entre el pasto húmedo del camino viejo. No cayeron por descuido: marcan rastro.",
		"requisitos": ["panes_desaparecidos", "barro", "camino_viejo"],
		"costo": 1,
	},
	"pan_puerta_baja": {
		"hilo": "migas",
		"titulo": "Pan tibio",
		"imagen": "res://imagenes/pistas/pan_puerta_baja.png",
		"texto": "Medio pan envuelto en lienzo limpio, apoyado contra las latas de la puerta baja trasera. Todavía guarda calor del horno.",
		"requisitos": ["bolsa_grande", "casa_vieja"],
		"costo": 2,
	},
}
