extends Node

var current_file = 1
var file_path = "user://savezone.save"

#Save Data
var time_played = 0

func _ready() -> void:
	load_game()

func set_file(num):
	current_file = num
	match current_file:
		1: file_path = "user://save1.save"
		2: file_path = "user://save2.save"
		3: file_path = "user://save3.save"

func alter_save(slot,item,change):
	set_file(slot)
	match item:
		"TimePlayed": time_played = change
	save_game()
	
	
func new_save():
	var save_dict = {
		"TimePlayed" : 0,
		"username" : "Emerald",
		"position" : Vector3(0,0,0)
	}
	return save_dict
func save():
	var save_dict = {
		"TimePlayed" : time_played,
		"username" : "Emerald",
		"position" : Vector3(0,0,0)
	}
	return save_dict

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


func load_game():
	if not FileAccess.file_exists(file_path):return false

	#Reading File
	var save_game = FileAccess.open(file_path,FileAccess.READ)
	while save_game.get_position() < save_game.get_length():
		var json_string = save_game.get_line()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		var node_data = json.get_data()
		
		return node_data
	
