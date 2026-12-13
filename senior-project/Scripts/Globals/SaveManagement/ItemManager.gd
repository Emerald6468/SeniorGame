@tool
extends Node

#spell mods
var size_modifier = 1.0
var sSpeedMod = 1.0

#movement mods
var rSpeedMod = 1.0
var jump_height_mod = 1.0

func reset():
	size_modifier = 1.0
	sSpeedMod = 1.0
	rSpeedMod = 1.0
	jump_height_mod = 1.0

@export var new_item_mode = false
@export var playtest_mode = false
#Items available
const items = {
	"SpeedBoost":0,
	"BigNSlow":0,
	"JumpTime":0,
	"Kirk":0,
	"Apple":0,
	}
@export var item_amounts:Dictionary = items
var saved_items: Dictionary 
var all_items: Array[String]  

#Inventory
var cur_items: Dictionary

func get_current(item_list:Dictionary):
	var temp_list:Dictionary
	for item in item_list:
		if item_list[item] != 0.0 and item_list[item] != 0:
			temp_list.get_or_add(item,item_list[item])
	cur_items = temp_list
	print(cur_items)


func _ready() -> void:
	for item in items: all_items.append(item)
	print(all_items)
	print("test" + str(SaveSystem.load_game()["current_items"]))
	if !playtest_mode:  
			saved_items = SaveSystem.load_game()["current_items"]
			item_amounts = saved_items
	print(item_amounts)
	get_current(item_amounts)
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if new_item_mode:item_amounts = items
		
