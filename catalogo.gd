extends Node

# Una entrada por pista. "requisitos": basta UNO de ellos (palabra, pista de diálogo o lugar).
const PISTAS = {
	"canasta_pan": {
		"hilo": "migas",
		"titulo": "Canasta de pan",
		"imagen": "res://imagenes/pistas/canasta_pan.png",
		"texto": "Junto a la puerta, con un paño limpio. Las migas son de hoy.",
		"requisitos": ["panes", "panes_desaparecidos"],
		"costo" : 2,
		"reto": {"duracion": 10, "vidas": 3, "intervalo": 1.3, "velocidad": 150}
	},
	"soga_campana": {
		"titulo": "Soga de la campana",
		"imagen": "res://imagenes/pistas/soga_campana.png",
		"texto": "Cuelga quieta. Esta noche no hay viento.",
		"requisitos": ["campanas"],
	},
	# Noche 2
	"dibujo_nino":{
		"hilo": "caso",
		"titulo": "Dibujo de crayón",
		"imagen": "res://imagenes/pistas/dibujo_nino.png",
		"texto": "Una casa, una escalera, una figura muy alta. En una ventana diminuta, alguien escribió: 'estoy aqui'. ",
		"requisitos": ["puerta"]
	},
	
	"poste_farola_7":{
		"hilo": "farolas",
		"titulo": "Poste de la farola siete",
		"imagen": "res://imagenes/pistas/poste_farola_7.png",
		"texto": "Una marca de metal en la pistura, a la altura de una mano. Debajo, una lampara de aceite con la inscripcion 'G'. Aun huele a humo",
		"requisitos": ["farola"],
		"costo" : 2,
		"reto": {"duracion": 12, "vidas": 3, "intervalo": 1.0, "velocidad": 210}
	},
	# Noche 3
	"zapato_barro": {
		"hilo": "caso",
		"titulo": "Zapato infantil",
		"imagen": "res://imagenes/pistas/zapato_barro.png",
		"texto": "Solo uno, con los cordones desatados. El barro rojizo es el mismo del camino viejo.",
		"requisitos": ["barro"],
		"costo" : 2,
		"reto": {"duracion": 11, "vidas": 3, "intervalo": 0.75, "velocidad": 270}
	},
	"foto_apagon": {
		"hilo": "apagon",
		"titulo": "Fotografía del apagón",
		"imagen":"res://imagenes/pistas/foto_apagon.png",
		"texto": "Dañada por la humedad. Al fondo, alguien junto a una casa abandonada. Atrás, una fecha y dos inciales casi borradas.",
		"requisitos": ["fotografia"]
	},
	# Noche 4
	"reloj_torre": {
		"hilo": "apagon",
		"titulo": "Reloj de la torre",
		"imagen": "res://imagenes/pistas/reloj_torre.png",
		"texto": "Las agujas marcan las 3:12. Hay una silla puesta para mirarlo.",
		"requisitos": ["torre"]
	},
	
	"llavero": {
		"hilo": "caso",
		"titulo": "Llavero con tres llaves",
		"imagen": "res://imagenes/pistas/llavero.png",
		"texto": "Suena fuerte al moverse. Una llave es muy vieja y tiene una estrella torcida grabada.",
		"requisitos": ["rendija"]
	},
	"tabla_estrella":{
		"hilo": "caso",
		"titulo": "Tabla con una estrella",
		"imagen": "res://imagenes/pistas/tabla_estrella.png",
		"texto": "Tallada a mano, torcida a propósito. Por detrás, con letra de adulto: 'no abrir'. La madera está más fresca de lo que debería",
		"requisitos":["rendija"]
	},
	# Noche 5
	"carta_marta":{
		"hilo": "caso",
		"titulo": "Carta sin enviar",
		"imagen": "res://imagenes/pistas/carta_marta.png",
		"texto": "Sin sello ni destinatario. 'No me preguntes por qué, solo no salgas esta noche'. La tinta está corrida",
		"requisitos":["errores"],
		"costo" : 2,
		"reto": {"duracion": 15, "vidas": 3, "intervalo": 0.55, "velocidad": 340}
	},
	"foto_rota":{
		"hilo": "caso",
		"titulo": "Fotografía rota",
		"imagen": "res://imagenes/pistas/foto_rota.png",
		"texto": "Una mujer joven y un niño frente a la casa vieja. La otra mitad fue arrancada con cuidado. queda una mano grande sobre su hombro",
		"requisitos":["casa"]
	},
	"llave_sotano":{
		"hilo": "caso",
		"titulo": "Llave con cinta roja",
		"imagen": "res://imagenes/pistas/llave_sotano.png",
		"texto": "Llegó en el buzón de la emisora. La nota dice: 'Atrás, por la puerta baja'. No está firmada.",
		"requisitos":["casa"],
		"costo" : 2,
		"reto": {"duracion": 18, "vidas": 3, "intervalo": 0.55, "velocidad": 340}
	},
		"libreta_gaspar": {
		"hilo": "farolas",
		"titulo": "Libreta de Gaspar",
		"imagen": "res://imagenes/pistas/libreta_gaspar.png",
		"texto": "Cada farola apagada, con su número y la hora. Unidas en orden, forman una línea recta hacia el camino viejo.",
		"requisitos": ["farola_7", "marca_poste"],
		"costo": 1,
	},
	"caja_electrica": {
		"hilo": "farolas",
		"titulo": "Caja de las farolas",
		"imagen": "res://imagenes/pistas/caja_electrica.png",
		"texto": "Una palanca sin polvo. Alguien apaga las farolas a mano, de una en una.",
		"requisitos": ["farola", "marca_poste"],
		"costo": 1,
	},
	"llaves_farolero": {
		"hilo": "farolas",
		"titulo": "Llaves del farolero",
		"imagen": "res://imagenes/pistas/llaves_farolero.png",
		"texto": "Abren cada caja del pueblo. Falta una: la del camino viejo.",
		"requisitos": ["torre", "hombre_alto_farola"],
		"costo": 2,
	},
	"libreta_torre": {
		"hilo": "apagon",
		"titulo": "Libreta de la torre",
		"imagen": "res://imagenes/pistas/libreta_torre.png",
		"texto": "Falta la página del 3:12. Quien la arrancó no quería que nadie recordara.",
		"requisitos": ["gente", "reloj_3_12"],
		"costo": 1,
	},
	"lista_nombres": {
		"hilo": "apagon",
		"titulo": "Lista de nombres",
		"imagen": "res://imagenes/pistas/lista_nombres.png",
		"texto": "Treinta y un nombres. Uno tachado cada año. El último, hace una semana.",
		"requisitos": ["gente", "fotografia"],
		"costo": 2,
	},
	"migas_sendero": {
		"hilo": "migas",
		"titulo": "Migas en el camino",
		"imagen": "res://imagenes/pistas/migas_sendero.png",
		"texto": "Salen de la plaza y siguen por el camino viejo. Alguien las deja a propósito.",
		"requisitos": ["panes_desaparecidos", "barro", "camino_viejo"],
		"costo": 1,
	},
	"pan_puerta_baja": {
		"hilo": "migas",
		"titulo": "Pan tibio",
		"imagen": "res://imagenes/pistas/pan_puerta_baja.png",
		"texto": "Envuelto en un paño, frente a la puerta baja de la casa vieja. Aún está tibio.",
		"requisitos": ["bolsa_grande", "casa_vieja"],
		"costo": 2,
	},
}
