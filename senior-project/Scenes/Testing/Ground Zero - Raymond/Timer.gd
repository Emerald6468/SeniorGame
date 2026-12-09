extends Control

@onready var timer = $"TeleportTimer"



func _on_teleport_timer_timeout() -> void:
	if Global.CurrentBall != null:
		Global.CurrentBall.call_deferred("_set_teleport")
		Global.CurrentBall = null
