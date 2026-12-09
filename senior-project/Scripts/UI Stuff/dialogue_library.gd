class_name DialogueLibrary
extends Node


#dialougue texts


var file = "res://Txt/NewTextDialogue.txt"
var next_scene = null
var text_array = null
var finished = false


var chatbox
var text_queue: Array[String]
var character_name: String
@export var test = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	chatbox = self.get_parent()
	if text_array == null:
		text_array = get_text_array(file)
	text_queue =  Array(Array(text_array), TYPE_STRING, "", null )
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Enter"):
		chatbox.set_to_ready()
		dialogue()
		if Global.TextboxOpen:
			if text_queue.is_empty():
				chatbox.hide_textbox()
				print("empty")

func move_next_scene(scene):
	get_tree().change_scene_to_file(scene)
				
func set_dialogue(speaker):
	finished = false
	file = speaker
	text_array = get_text_array(file)
	text_queue =  Array(Array(text_array), TYPE_STRING, "", null )
	
func add_to_queue(text):
	text_queue.append(text)

func get_text_array(res):
	var text_res = res
	var file = FileAccess.open(text_res,FileAccess.READ)
	var text = file.get_as_text()
	#seperates lines of dialougue
	var all_text_array = text.split("\n")
	return all_text_array

func dialogue():
	#if !Global.TextboxOpen:chatbox.set_to_ready()
	if !text_queue.is_empty() and text_queue[0] != "": 
		#NAME TAG CHECK
		if text_queue[0].contains("<Name>"):
			var temp_array = text_queue[0].split(">")
			character_name = temp_array[1]
			chatbox.name_character(character_name)
			match character_name:
				"Jeremy": chatbox.set_color(Color("Red"))
				"Judge":
					chatbox.set_color(Color("DARK_GRAY"))
				"Uncle Sam":
					chatbox.set_color(Color("RED"))
				"Cartographer":
					chatbox.set_color(Color("YELLOW"))
				"Gadget":
					chatbox.set_color(Color.LIGHT_BLUE)
				"Gunner":
					chatbox.set_color(Color.LIGHT_GREEN)
				"Baba":
					chatbox.set_color(Color.LAVENDER)
				"Nuncle Sam":
					chatbox.set_color(Color.BLUE)
					
			text_queue.pop_front()
		#NORMAL DIALOUGUE
		chatbox.add_text(text_queue[0]);text_queue.pop_front();print(str(text_queue))
		return true
	else:
		finished = true
		return false # use if !dialougue in the code to see you need to get a new file 
	
