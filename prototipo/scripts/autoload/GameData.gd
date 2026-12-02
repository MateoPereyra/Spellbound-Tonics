extends Node

signal scene_changing
signal affection_changed(npc: String, value: int)

const GAME_OVER = preload("res://scenes/UI/game_over.tscn")
const MAX_AFFECTION := 100

var just_started := true
var tp_id := ""
var affection : Dictionary = {}

var inventory_items : Array[ItemInstance] = []
var in_table_items : Dictionary = {}

var saved_money : int = 0
var current_day : int = 1

var rent : int:
	get:
		return 100 * (floori((current_day - 1) / 7.0) + 1)

#region Para misiones
#Para guardar y cargar
var item_guardado : ItemDefinition = null
var pago_guardado : int = 0
var on_mission := false
#endregion

func _ready() -> void:
	prints("Dia " + str(current_day))

#region Dias
func is_rent_day() -> bool:
	return current_day % 7 == 0

func days_until_rent() -> int:
	return (7 - current_day % 7) % 7

func on_new_day() -> void:
	if is_rent_day() and not cobrar():
		return
	next_day()

func next_day() -> void:
	current_day += 1
	prints("Dia " + str(current_day))

func restart_day_count():
	current_day = 1
#endregion

#region Plata
func cobrar() -> bool:
	var player = get_tree().get_first_node_in_group("Player")
	if player == null:
		return false
		
	if player.can_pay(rent):
		player.pay(rent)
		return true
	
	game_over()
	return false

func pay_player(amount: int):
	var player = get_tree().get_first_node_in_group("Player")
	if player == null:
		return
	
	player.update_money(amount)

func restart_saved_money():
	saved_money = 0
#endregion

#region TPs
func change_scene(path: String, spawn_id: String = "") -> void:
	tp_id = spawn_id
	scene_changing.emit()
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	place_player_at_spawn()

func place_player_at_spawn() -> void:
	if tp_id == "":
		return
	
	var player = get_tree().get_first_node_in_group("Player")
	if player == null:
		return
	
	for t in get_tree().get_nodes_in_group("Teleporters"):
		if t.teleporter_id == tp_id:
			player.global_position = t.global_position + (t.spawn_offset.normalized() * t.offset_amount)
			player.get_node("Camera2D").reset_smoothing()
			tp_id = ""
			return
	
	push_warning("No se encontró un teletransporte con id: " + tp_id)
	tp_id = ""
#endregion

#region NPCs
func restart_mission_vars():
	item_guardado = null
	pago_guardado = 0

func add_affection(npc: String, amount: int) -> void:
	affection[npc] = clampi(affection.get(npc, 0) + amount, 0, MAX_AFFECTION)
	affection_changed.emit(npc, affection[npc])

func restart_affection() -> void:
	affection.clear()
#endregion

func game_over():
	var go_ui = GAME_OVER.instantiate()
	get_tree().current_scene.add_child(go_ui)
	just_started = true
