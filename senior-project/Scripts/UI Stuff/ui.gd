extends Control

@onready var speed: Label = $CanvasLayer/Speed

@onready var right_hand: AnimationPlayer = $RightHand
@onready var left_hand: AnimationPlayer = $LeftHand

var right_casting = false
var left_casting = false


@onready var mana: TextureProgressBar = $CanvasLayer/Mana
var cur_mana:float
# Called when the node enters the scene tree for the first time.
@onready var speed_lines_shader: ColorRect = $CanvasLayer/SpeedLinesShader
@onready var hurt_shader: ColorRect = $CanvasLayer/HurtShader

func toggle_speedlines(slide):
	if slide:
		speed_lines_shader.show()
	else:
		speed_lines_shader.hide()

func _ready() -> void:
	hurt_shader.hide()
	pass # Replace with function body.

func wand_animation(hand,s_name):
	match hand:
		"right":
			if !right_hand.is_playing(): right_hand.play(str(s_name))
		"left":
			if !left_hand.is_playing(): left_hand.play(str(s_name))
# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void: 
	#print(str(cur_mana))
	#mana bar
	mana.value = cur_mana
	var rounded = snappedf(get_parent().base_speed,0.01)
	speed.text = "Speed: " + str(rounded)
	if right_hand.is_playing():right_casting = true
	else: right_casting = false
	if left_hand.is_playing():left_casting = true
	else: left_casting = false
	var damaged
	damaged = get_parent().damaged
	if damaged: hurt_shader.show()
	else: hurt_shader.hide()
