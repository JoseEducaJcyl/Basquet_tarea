extends Node2D

@export var impulso_caja: float = 240.0
@export var impulso_vertical: float = -700.0

@onready var caja_reposo: RigidBody2D = $CajaReposo
@onready var caja_rampa: RigidBody2D = $CajaRampa
@onready var marcador: Label = $Marcador
@onready var zona_canasta: Area2D = $ZonaCanasta

var puntos: int = 0
var puede_sumar: bool = true
var _pendiente_reset: bool = false

var _pos_inicial_rampa: Vector2
var _rot_inicial_rampa: float
var _pos_inicial_reposo: Vector2
var _rot_inicial_reposo: float

var _bounce_original_rampa: float = 0.0
var _friction_original_rampa: float = 1.0
var _tenia_material_rampa: bool = false

func _ready() -> void:
	_actualizar_marcador()

	if not zona_canasta.body_entered.is_connected(_on_zona_canasta_body_entered):
		zona_canasta.body_entered.connect(_on_zona_canasta_body_entered)

func _physics_process(_delta: float) -> void:
	if _pendiente_reset:
		_pendiente_reset = false
		_aplicar_posicion_y_freno(caja_rampa, _pos_inicial_rampa, _rot_inicial_rampa)
		_aplicar_posicion_y_freno(caja_reposo, _pos_inicial_reposo, _rot_inicial_reposo)

		if _tenia_material_rampa and caja_rampa.physics_material_override != null:
			caja_rampa.physics_material_override.bounce = _bounce_original_rampa
			caja_rampa.physics_material_override.friction = _friction_original_rampa

func _aplicar_posicion_y_freno(cuerpo: RigidBody2D, pos: Vector2, rot: float) -> void:
	cuerpo.sleeping = false
	cuerpo.linear_velocity = Vector2.ZERO
	cuerpo.angular_velocity = 0.0
	cuerpo.global_position = pos
	cuerpo.rotation = rot

func _on_impulso_pressed() -> void:
	puede_sumar = true
	caja_reposo.sleeping = false
	caja_reposo.apply_central_impulse(Vector2(impulso_caja, impulso_vertical))

func _on_reiniciar_pressed() -> void:
	get_tree().reload_current_scene()

func _on_zona_canasta_body_entered(body: Node2D) -> void:
	if body == caja_rampa and puede_sumar:
		puede_sumar = false
		puntos += 1
		_actualizar_marcador()

		if _tenia_material_rampa and caja_rampa.physics_material_override != null:
			caja_rampa.physics_material_override.bounce = 0.0
			caja_rampa.physics_material_override.friction = 1.0

		caja_rampa.linear_velocity = caja_rampa.linear_velocity * 0.15
		caja_rampa.angular_velocity = 0.0

func _actualizar_marcador() -> void:
	marcador.text = "Puntos: %d" % puntos
