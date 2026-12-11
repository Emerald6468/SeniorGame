extends Control

@onready var hurt_shader: ColorRect = $HurtShader

var delete_mode = false

func _ready() -> void: hurt_shader.hide()

func save_button(num):
	if !delete_mode:
		SaveSystem.set_file(num)
		if !SaveSystem.load_game(): SaveSystem.create_empty()
	else: SaveSystem.delete_save(num)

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
