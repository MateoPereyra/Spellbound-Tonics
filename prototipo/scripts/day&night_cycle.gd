extends CanvasModulate

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var day_label: Label = $CanvasLayer/DayLabel

@export var day_duration := 30.0
@export var day_duration_on_testing := 5.0
@export var testing : bool

signal new_day

var day_to_night := true  #true mientras la animación va de día a noche

func _ready() -> void:
	set_day_duration()
	new_day.connect(GameData.on_new_day)
	update_label()

func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	if day_to_night:
		#Acaba de hacerse de noche
		new_day.emit()
		animation_player.play_backwards("ciclo")
	else:
		#Acaba de amanecer
		animation_player.play("ciclo")
	day_to_night = not day_to_night
	update_label()

func update_label() -> void:
	var texto := "Día " + str(GameData.current_day) + ". "
	if GameData.is_rent_day():
		texto += "Esta noche hay que pagar $" + str(GameData.rent)
	else:
		var d : int = GameData.days_until_rent()
		texto += "En " + str(d) + (" día" if d == 1 else " días") + " se debe pagar $" + str(GameData.rent)
	day_label.text = texto

func set_day_duration():
	var anim = animation_player.get_animation("ciclo")
	if testing:
		anim.length = day_duration_on_testing
	else:
		anim.length = day_duration
	
	#Valor de finalizacion de la clave color
	var track_index = 0
	var last_key = anim.track_get_key_count(track_index) - 1  
	anim.track_set_key_time(track_index, last_key, anim.length)
