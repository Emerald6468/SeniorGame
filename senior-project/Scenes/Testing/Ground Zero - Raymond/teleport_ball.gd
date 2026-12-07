extends Area2D

@export var score = 0


@onready var score_label = $"../Score"




func _ready() -> void:
	score_label.text = "Score: " + str(score)
	


func _on_body_entered(body: Node2D) -> void:
	score += 1
	score_label.text = "Score: " + str(score)
	body.call_deferred("_set_teleport")
	
	
	
