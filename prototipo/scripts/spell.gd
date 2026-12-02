class_name Spell extends Area2D

@export var cooldown := 0.5

var is_finished := false

func cast(caster: Node2D, origin: Vector2, target: Vector2) -> void:
	push_warning(name + ": este hechizo no implementó cast().")

func finish(audio: AudioStreamPlayer2D = null):
	if is_finished:
		return
		
	is_finished = true
	set_deferred("monitoring", false)
	hide()
	set_physics_process(false)
	
	if audio != null and audio.playing:
		await audio.finished
	
	queue_free()
