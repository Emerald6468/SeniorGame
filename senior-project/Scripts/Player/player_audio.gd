extends Node

@onready var running: AudioStreamPlayer = %Running
@onready var jump: AudioStreamPlayer = %Jump
@onready var jump_land: AudioStreamPlayer = %JumpLand
@onready var slide: AudioStreamPlayer = %Slide
@onready var slide_start: AudioStreamPlayer = %SlideStart
@onready var wrong: AudioStreamPlayer = %Wrong

func playz(Name:String):
	var audio:AudioStreamPlayer
	match Name:
		"running": audio = running
		"jump": audio = jump
		"jumpland": audio = jump_land
		"slide": audio = slide
		"slide_start": audio = slide_start
		"wrong": audio = wrong
		_:print("not correct name");return false
		
	if !audio.playing: audio.play();return true
	else:return false
		
