extends Node
@onready var player: Player = $".."


#region Camera Vars
#Camera
var mouse_sensitivity = 0.4
@onready var head: Node3D = %Head
@onready var camera: Camera3D = %Camera3D
var camera_fov = 75.0
var cur_camera_fov = camera_fov

#camera tilt
@export var tilt_degrees = 2.0
var tilt_time = 0.2
var tilting = false
var tilt_finished = false

#Headbob
var BOB_FREQ: float = 3
var BOB_AMP: float = 0.03
var t_bob:float = 0.0

#Camera heights
var head_level:float
var crouch_level:float
var slide_level:float
var crouch_diff = .25
var slide_diff = .70
#endregion


#region Camera Sauce

func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_FREQ) * BOB_AMP
	return pos

func headtilt(tilt:String):
	var air_mod = 1.0 
	if !player.is_on_floor(): air_mod = 0.7
	var tilt_move = tilt_degrees / 30 * air_mod
	var return_move = tilt_move * 6
	if !tilt_finished:
		match tilt:
			"left":
				camera.rotate_z(deg_to_rad(-tilt_move))
			"right":
				camera.rotate_z(deg_to_rad(tilt_move))
			"center":
				if camera.rotation.z > 0 : camera.rotate_z(deg_to_rad(-return_move)) #left
				if camera.rotation.z < 0 : camera.rotate_z(deg_to_rad(return_move)) #right

func camera_update():
	#FOV
	cur_camera_fov = camera_fov + (player.velocity.length() *.6)
	camera.fov = cur_camera_fov
	get_node("UI").toggle_speedlines(player.is_sliding)

#endregion

func _ready() -> void:
	camera.fov = camera_fov
	head_level = head.position.y
	crouch_level = head_level - crouch_diff
	slide_level = head_level - slide_diff

func headtilt_manager(x_dir:float):
	#tilt left
	if x_dir > 0:
		if rad_to_deg(camera.rotation.z) <= -tilt_degrees: tilt_finished = true
		else: tilt_finished = false
		headtilt("left")
	#tilt right
		if x_dir < 0:
			if rad_to_deg(camera.rotation.z) >= tilt_degrees: tilt_finished = true
			else: tilt_finished = false 
			headtilt("right")
	#tilt reset
	else: 
		headtilt("center")
		tilt_finished = false

func camera_manager(delta):
	camera.make_current()
	#Head bob
	t_bob += delta * player.velocity.length() * float(player.is_on_floor()) * float(!player.is_sliding)
	camera.transform.origin = _headbob(t_bob)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		player.rotation_degrees.y -= event.relative.x * mouse_sensitivity
		head.rotation_degrees.x -= event.relative.y * mouse_sensitivity
		head.rotation_degrees.x = clampf(head.rotation_degrees.x,-70,90)
