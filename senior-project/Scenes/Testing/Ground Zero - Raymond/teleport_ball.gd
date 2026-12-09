extends Area2D

@export var points = 0

var ball


@onready var score_label = $"../../Score"
@onready var timer = $"../../TeleportTimer"




func _ready() -> void:
	score_label.text = "Score: " + str(Global.Score)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ball":
		Global.CurrentBall = body
		Global.Score += points
		score_label.text = "Score: " + str(Global.Score)
		timer.start()
