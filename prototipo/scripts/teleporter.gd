extends Area2D

@onready var label: Label = $Label
@onready var collision: CollisionShape2D = $CollisionShape2D

@export_file("*.tscn") var new_scene: String
@export var teleporter_id: String = ""   #nombre del teletransporter.
#Al usar uno, spawnea en la escena nueva en el tp de mismo ID. 
#Ej: casa-bosque -> casa-bosque
@export var spawn_offset := Vector2.ZERO #A que direccion aplicar el offset (pos del tp nuevo * spawn_offset del nuevo)
@export var collision_size := Vector2(100.0, 25.0)

var offset_amount := 50
var can_interact := false

func _ready() -> void:
	collision.shape.size = collision_size
	#label.hide()
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and can_interact:
		GameData.change_scene(new_scene, teleporter_id)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_interact = true
		#label.show()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_interact = false
		#label.hide()
