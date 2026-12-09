class_name NPC
extends MeshInstance3D

#dialougue texts
@export_file var Dialogues: Array[String]
@export var current_dialogue = 0
var test_file = "res://Txt/Dialougue.txt"

@onready var talking_zone: Area3D = $TalkingZone
var player
var chatbox
var text_queue: Array[String]

var scene_started = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = get_parent().get_node("Player")
	chatbox = player.get_node("UI/CanvasLayer/Chatbox")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if talking_zone.has_overlapping_bodies(): player.npc = self

func dialogue(delta):
	if !scene_started: #Only runs when scene starts
		if !Dialogues.is_empty(): chatbox.set_dialogue(Dialogues[current_dialogue])
		scene_started = true
	if !chatbox.dialogue(delta): chatbox.hide_textbox()
