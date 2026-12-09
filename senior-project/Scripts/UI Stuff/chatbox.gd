extends Control

@onready var dialogue_box: Control = %DialogueBox
@onready var dialogue_label: RichTextLabel = %DialogueLabel
@onready var name_label: Label = %NameLabel
@onready var dialogue_library: DialogueLibrary = $DialogueLibrary

enum {
	READY,
	READING,
	FINISHED
}

var current = []
var on_switch = false
const CHAR_READ_RATE = .02
var state = READY
var time = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide_textbox()
	state = READY
	
#region Simple Functions

func set_color(color: Color):
	print(str(color))
	name_label.add_theme_color_override("font_color",color)

func set_to_ready():
	if state == FINISHED: state = READY

func name_character(name):
	name_label.text = name

func hide_textbox():
	dialogue_label.text = ""
	dialogue_box.hide()

func show_textbox():
	dialogue_box.show()
	
#endregion
	
func add_text(text):
	if(state == READY):
		var tween = get_tree().create_tween()
		state = READING
		time = len(text) * CHAR_READ_RATE
		dialogue_label.visible_ratio = 0.0
		dialogue_label.text = text
		show_textbox()
		tween.tween_property(dialogue_label,"visible_ratio",1.0,time)
		await get_tree().create_timer(time).timeout
		state = FINISHED
	
