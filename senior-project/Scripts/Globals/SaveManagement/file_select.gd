extends Control

@onready var hurt_shader: ColorRect = $HurtShader

@onready var time1: AutoSizeLabel = $MarginContainer/Control/HBoxContainer/Panel/TimePlayed
@onready var time2: AutoSizeLabel = $MarginContainer/Control/HBoxContainer/Panel2/TimePlayed
@onready var time3: AutoSizeLabel = $MarginContainer/Control/HBoxContainer/Panel3/TimePlayed

var delete_mode = false

func _ready() -> void: 
	hurt_shader.hide()
	set_time(time1)
	set_time(time2)
	set_time(time3)

func set_time(slot : AutoSizeLabel):
	match slot:
		time1: SaveSystem.set_file(1)
		time2: SaveSystem.set_file(2)
		time3: SaveSystem.set_file(3)
	if !SaveSystem.load_game(): slot.text = "Empty"
	else:
		var slot_time = SaveSystem.load_game()["TimePlayed"]
		var min = floori(slot_time/60)
		var sec = int(fmod(slot_time,60.0))
		slot.text = "Time Played: \n" + str(min)+"."+str(sec) + " minutes"

func save_button(num):
	if !delete_mode:
		SaveSystem.set_file(num)
		if !SaveSystem.load_game(): SaveSystem.create_empty()
		else:
			print("---Game Start---")
			SaveSystem.came_from_save = true
			get_tree().change_scene_to_file("res://Scenes/Prefabs/LevelManagement/GameManager.tscn")

	else: SaveSystem.delete_save(num)
	var slot
	match num:
		1: slot = time1
		2: slot = time2
		3: slot = time3
	set_time(slot)

func _on_save_1_pressed() -> void:
	save_button(1)


func _on_save_2_pressed() -> void:
	save_button(2)


func _on_save_3_pressed() -> void:
	save_button(3)


func _on_exit_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Testing/Ground Zero - Raymond/Menu.tscn")


func _on_delete_toggled(toggled_on: bool) -> void:
	if toggled_on: 
		hurt_shader.show()
		delete_mode = true
		
	else:
		hurt_shader.hide()
		delete_mode = false
