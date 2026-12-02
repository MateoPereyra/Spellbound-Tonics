extends CharacterBody2D

@export var velocidad := 100
@export var rango := 100
#@export var health := 100
#@export var damage := 5
#@export var loot : ItemDefinition

var direction := Vector2.ZERO
var destino : Vector2
var has_destino := false
var espera := false

func _ready() -> void:
	generar_nuevo_destino()

func _physics_process(_delta: float) -> void:
	movimiento()
	#update_walk_sound()

func generar_nuevo_destino():
	destino = global_position + Vector2(randf_range(-rango, rango), randf_range(-rango, rango))
	has_destino = true

func movimiento():
	if not has_destino:
		return
	
	direction = (destino - global_position).normalized()
	velocity = direction * velocidad
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		generar_nuevo_destino()
		return
	
	if global_position.distance_to(destino) < 5:
		has_destino = false
		velocity = Vector2.ZERO
		direction = Vector2.ZERO
		await get_tree().create_timer(3).timeout
		generar_nuevo_destino()
	
	if not espera:
			espera = true
			await get_tree().create_timer(3).timeout
			espera = false
			generar_nuevo_destino()
