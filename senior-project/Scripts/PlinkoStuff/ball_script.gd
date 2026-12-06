extends RigidBody2D

var dragging = false
var of = Vector2(0,0).x

var inside = true

var teleport_position = Vector2(964,67)


@onready var area_size = $"../BallMoveArea/CollisionShape2D"
@onready var area_shape = area_size.shape
@onready var half_width = area_shape.size.x / 2
@onready var half_height = area_shape.size.y / 2


func _ready() -> void:
	freeze =  true

func _checkball():
	var top_boundary = area_size.global_position.y - half_height
	var bottom_boundary = area_size.global_position.y + half_height
	if get_global_position().y > top_boundary and get_global_position().y < bottom_boundary:\
		inside = true
		
	else:
		inside = false	

func _set_teleport():
	dragging = false
	freeze = true
	global_position = teleport_position
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0


func _process(_delta):
	
	_checkball()
	
	
	var left_boundary = area_size.global_position.x - half_width
	var right_boundary = area_size.global_position.x + half_width
	var ballx = get_global_mouse_position().x - of
	var ball_side_move = clamp(ballx,left_boundary,right_boundary)
	
	
	if dragging and inside:
		global_position.x = ball_side_move

func _on_ball_button_down() -> void:
	if inside:
		dragging = true
		of = get_global_mouse_position().x - global_position.x
	


func _on_ball_button_up() -> void:
	dragging = false
	freeze = false
