@tool
extends Node

var current_file = 1
var file_path = "user://save1.save"
var came_from_save = false 
#Save Data
var time_played = 0
var wand_array: Array = ["Firball","IceDart"]
var starting_wands: Array = ["Firball","IceDart"] #TEMP
var unlock_array: Array[String]
var item_dictionary: Dictionary


func new_save():
	var empty_array: Array
	var empty_dict: Dictionary
	var save_dict = {
		"TimePlayed" : 0,
		"wands" : starting_wands,
		"unlocked items" : empty_array,
		"current_items" : ItemManager.items,
	}
	return save_dict
func save():
	var save_dict = {
		"TimePlayed" : time_played,
		"wands" : wand_array,
		"unlocked items" : unlock_array,
		"current_items" : item_dictionary,
	} 
	return save_dict

func alter_save(slot,item,change):
	set_file(slot)
	match item:
		"TimePlayed": time_played = change
		"ItemDictionary": item_dictionary = change
	save_game()
	

func create_empty():
	var new_save_file = FileAccess.open(file_path,FileAccess.WRITE)
	var json_string = JSON.stringify(new_save())
	new_save_file.store_line(json_string) 

func delete_save(num):
	match num:
		1:
			DirAccess.remove_absolute("user://save1.save")
		2:
			DirAccess.remove_absolute("user://save2.save")
		3:
			DirAccess.remove_absolute("user://save3.save")

func save_game():
	var save_game = FileAccess.open(file_path, FileAccess.WRITE)
	
	var json_string = JSON.stringify(save())
	
	save_game.store_line(json_string)

func set_file(num):
	current_file = num
	match current_file:
		1: file_path = "user://save1.save"
		2: file_path = "user://save2.save"
		3: file_path = "user://save3.save"

func load_game():
	if not FileAccess.file_exists(file_path):return false

	#Reading File
	var save_game = FileAccess.open(file_path,FileAccess.READ)
	while save_game.get_position() < save_game.get_length():
		var json_string = save_game.get_line()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		var node_data = json.get_data()
		#print(node_data)
		return node_data
	
