extends Node

var current_file = 1
var file_path = "user://savezone.save"

func _ready() -> void:
	load_game()

func set_file(num):
	current_file = num
	match current_file:
		1: file_path = "user://save1.save"
		2: file_path = "user://save2.save"
		3: file_path = "user://save3.save"

func save():
	var save_dict = {
		"score" : 67,
		"username" : "Emerald",
		"position" : Vector3(0,0,0)
	}
	return save_dict

func create_empty():
	var new_save = FileAccess.open(file_path,FileAccess.WRITE)
	new_save.store_line("Empty")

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
	
	var save_game = FileAccess.open(file_path,FileAccess.READ)
	
	#Reading File
	while save_game.get_position() < save_game.get_length():
		var json_string = save_game.get_line()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		var node_data = json.get_data()
		
		print(node_data)
	return true
