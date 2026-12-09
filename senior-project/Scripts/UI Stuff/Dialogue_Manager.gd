extends Control


#CHATBOX MANAGER
@onready var dialogue_box: Control = %DialogueBox
@onready var dialogue_label: RichTextLabel = %DialogueLabel
@onready var name_label: Label = %NameLabel

enum {
	READY,
	READING,
	FINISHED
}

const CHAR_READ_RATE = 2
var state = READY
var time = 0.0
var tween


#Dialogue Reader and scene construction
var file = "res://Txt/NewTextDialogue.txt"
var next_scene = null
var text_array = null
var finished = false


var text_queue: Array[String]
var character_name: String
@export var test = false

func _ready() -> void:
	#CHATBOX
	hide_textbox()
	state = READY
	#Dialougue Library
	if text_array == null:
		text_array = get_text_array(file)
	text_queue =  Array(Array(text_array), TYPE_STRING, "", null )
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Enter"):
		dialogue(delta)
		if Global.TextboxOpen:
			if text_queue.is_empty():
				hide_textbox()
				print("empty")
	
#region Chatbox Functions

func set_color(color: Color):
	print(str(color))
	name_label.add_theme_color_override("font_color",color)

func hide_textbox():
	dialogue_label.text = ""
	dialogue_box.hide()


func add_text(text,delta):
	if(state == READY):
		tween = get_tree().create_tween()
		state = READING
		time = len(text) * (CHAR_READ_RATE * delta)
		print(str(delta) + " " + str(time))
		dialogue_label.visible_ratio = 0.0
		dialogue_label.text = text
		dialogue_box.show()
		tween.tween_property(dialogue_label,"visible_ratio",1.0,time)
		await get_tree().create_timer(time).timeout
		state = FINISHED

func skip_to_end():
	if(state == READING):
		if tween: tween.kill()
		dialogue_label.visible_ratio = 1.0
		state = FINISHED
#endregion

#region Dialogue Library Functions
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

func dialogue(delta):
	print("one run")
	match state:
		READY:
			print("start")
			dialogue_box.show()
			#runs if there is another line to go
			if !text_queue.is_empty() and text_queue[0] != "": 
				#NAME TAG CHECK
				if text_queue[0].contains("<Name>"):
					var temp_array = text_queue[0].split(">")
					character_name = temp_array[1]
					name_label.text = character_name
					get_color(character_name)
					text_queue.pop_front()
				#NORMAL DIALOUGUE
				add_text(text_queue[0],delta);text_queue.pop_front()
				print(text_queue)
				return true
			else: #If at end of scene
				finished = true
				return false 
		READING:
			print("going")
			skip_to_end()
			return true
		FINISHED:
			print("end")
			state = READY
			return dialogue(delta)
	

func get_color(name):
	match name:
				"Jeremy": set_color(Color("Red"))
				"Judge":
					set_color(Color("DARK_GRAY"))
				"Uncle Sam":
					set_color(Color("RED"))
				"Cartographer":
					set_color(Color("YELLOW"))
				"Gadget":
					set_color(Color.LIGHT_BLUE)
				"Gunner":
					set_color(Color.LIGHT_GREEN)
				"Baba":
					set_color(Color.LAVENDER)
				"Nuncle Sam":
					set_color(Color.BLUE)

#endregion
