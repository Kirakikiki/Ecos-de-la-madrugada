extends CharacterBody2D

signal lanzar_solicitado(posicion_salida: Vector2)

@export_range(0.3, 0.95, 0.05) var fraccion_intervalo := 0.9 # % del intervalo que dura el ataque

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var boca: Marker2D = $Boca

var velocidad_anim := 1.0
var duracion_base_atack := 2.92

func _ready():
	var anim_atack: Animation = anim.get_animation("atack")
	if anim_atack:
		duracion_base_atack = anim_atack.length
	# Empieza ya en la pose lateral de ataque (sin ponerse de frente)
	anim.play("atack")
	anim.seek(0.0, true)
	anim.pause()

func configurar_ataque(intervalo: float, vel_manual: float = -1.0):
	var duracion_objetivo := maxf(intervalo, 0.1) * fraccion_intervalo
	var vel_automatica := duracion_base_atack / duracion_objetivo
	if vel_manual > 0.0:
		velocidad_anim = maxf(vel_manual, vel_automatica)
	else:
		velocidad_anim = maxf(1.0, vel_automatica)

func atacar():
	anim.play("atack", -1, velocidad_anim)
	anim.seek(0.0, true)

func detener():
	anim.pause()

# Llamada por tu pista del AnimationPlayer en el frame exacto
func _momento_lanzar():
	lanzar_solicitado.emit(boca.global_position)
