class_name Player
extends CharacterBody3D
#region Variables
#region Combat
@onready var combat: Node = $Combat
#Health
var damaged = false
var hurt_time = 3.0
func got_hurt():
	if !damaged:
		damaged = true
		await get_tree().create_timer(hurt_time).timeout
		damaged = false
	else:
		Global.GameOver = true
#endregion

#region Audio
#Audio
@onready var running: AudioStreamPlayer = %Running
@onready var jump_audio: AudioStreamPlayer = %Jump
@onready var jump_land: AudioStreamPlayer = %JumpLand
@onready var slide: AudioStreamPlayer = %Slide
@onready var slide_start_audio: AudioStreamPlayer = %SlideStart
#endregion

#region Speed Vars
#Base Speed
const SPEED = 8.0
var knockback_velocity:Vector3

#Flexible Speed
@export var in_hub = false
var base_speed
var max_speed = 17.0
var og_max = max_speed
var accel = 0.04
var deccel = .25
#endregion

#region Slides and Collisions
#Crouch/Slide
@export var slide_curve:Curve
var slide_deccel = .03
@export var slide_threshold = 8.5
var is_sliding = false
var is_crouching = false
var slide_start = false
var set_speed:float
var curve_x = 0.0
var max_slide_speed:float
var slide_jump = 1.5

#Collisions
@onready var normal_collision: CollisionShape3D = $NormalCollision
@onready var slide_collision: CollisionShape3D = $SlideCollision

#floor check
@onready var floor_checker: Area3D = $FloorChecker
var on_ice = true
#endregion

#region NPC Systems
#NPC systems
var near_npc = false
var npc
@onready var npc_checker: Area3D = $NPCChecker
#endregion

#region Movement Functions

func set_collision():
	if is_sliding:
		normal_collision.disabled = true
		#slide_collision.disabled = false
		normal_collision.hide()
		slide_collision.show()
	else:
		#slide_collision.disabled = true
		normal_collision.disabled = false
		normal_collision.show()
		slide_collision.hide()

func check_floor():
	if floor_checker.has_overlapping_bodies():
		var bodies = floor_checker.get_overlapping_bodies()
		for body in bodies:
			if body.is_in_group("Ice"):on_ice = true
			else: on_ice = false

func check_npc():
	if npc_checker.has_overlapping_areas(): near_npc = true
	else: near_npc = false

func slide_lerp():
	
	if slide_start:
		#print("slide start")
		slide_start = false
		curve_x = 0.0
		set_speed = base_speed
		#at start of slide, sets the height of the slide curve to fit with additional speed
		#does this by moving the last point down according to the difference between speed and threshold
		var set_diff = set_speed - (slide_threshold - 0.1)
		slide_curve.set_point_value(2,-set_diff)
		slide_start_audio.play()
	if slide_curve.max_domain > curve_x: curve_x += .01;#print("x:"+str(curve_x) + "slide" + str(Input.is_action_pressed("Slide")) + 
	#"is_slide: " + str(is_sliding))
	else:return
	if base_speed < set_speed +5.0: 
		#print("rise")
		base_speed = slide_curve.sample(curve_x) + set_speed
	elif base_speed >= slide_threshold: 
		#print("slow")
		base_speed = slide_curve.sample(curve_x) + set_speed
	
#endregion
#endregion

@onready var jumping: Node = $Jumping
@onready var camera: Node = $Camera
func dev_commands():
	if Input.is_action_just_pressed("DevScene1"):get_tree().change_scene_to_file("res://Scenes/Zones/Zone1/Arenas/arena_3.tscn")
	if Input.is_action_just_pressed("DevScene2"):get_tree().change_scene_to_file("res://Scenes/Zones/Zone1/Halls/hall_1.tscn")

	#QUIT GAME COMMAND/CTRL X
	if Input.is_action_just_pressed("DevQuit"):get_tree().quit()
	#RESTART SCENE
	if Input.is_action_just_pressed("Restart"):get_tree().reload_current_scene();Global.reset_all()
	
func _ready() -> void:
	set_collision()
	base_speed = SPEED
	max_slide_speed = max_speed + 5.0
	

#new movement code will be moved later
var acceleration = 0.0
var a_point = 0.0
var a_paused = false
var a_done = false
@export var acc_curve:Curve

var cur_speed


func curve(c:Curve,c_length,c_point,c_paused):
	if c_point < c_length:
		if !c_paused:
			c_point += 1.0/60
			print(c_point)
			c_paused = true
			await get_tree().create_timer(1.0/60).timeout
			c_paused = false
	else: c_point = 0.0;print("reset");return true
	match c:
		acc_curve:acceleration = acc_curve.sample(c_point); a_point = c_point
	

func _physics_process(delta: float) -> void:
	dev_commands()
	#controlls mouse
	if !Global.InsideMenu: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	camera.camera_manager(delta)
	jumping.jumping(delta)

#region Movement
	if in_hub: base_speed = SPEED
	
	#controls colision
	set_collision()
	check_floor()

	#keeps minimum speed
	if base_speed < SPEED: base_speed = SPEED
	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#camera rotation for tilting
	if input_dir.x != 0: camera.headtilt_manager(input_dir.x)
	
	if direction:
		print(str(SPEED + acceleration))
		velocity.x = direction.x * ((SPEED + acceleration) * ItemManager.rSpeedMod)
		velocity.z = direction.z * ((SPEED + acceleration) * ItemManager.rSpeedMod)
		#mana recharge
		combat.mana_recharge(base_speed)
		
		if is_on_floor():
			var speed_diff = base_speed - max_speed
			if base_speed > max_speed and !slide_start and !jumping.deccel_pause and !on_ice:
				base_speed = move_toward(base_speed,max_speed,speed_diff/5)
				#print("test" + str(on_ice))
			#else:print(str(on_ice))
			if !running.playing:running.play()
			#increase speed normally
			if on_ice: max_speed = 100
			else: max_speed = og_max
			if !is_crouching and !is_sliding and !a_done: 
				if await curve(acc_curve,1.5,a_point,a_paused): a_done = true
			if Input.is_action_pressed("Slide"): #chooses slide or crouch
				if base_speed >= slide_threshold: is_sliding = true
				else: is_crouching = true
			else: is_sliding = false;is_crouching = false
			if Input.is_action_just_pressed("Slide"):
				slide_start = true
			if is_sliding: 
				if base_speed < slide_threshold: 
					is_sliding = false
					is_crouching = true
				else:
					slide_lerp()
					#$Head.position.y = move_toward(slide_level,$Head.position.y,.03)
					if !slide.playing: slide.play()
			elif is_crouching:
				slide.stop()
				#$Head.position.y = move_toward(crouch_level,$Head.position.y,.05)
			else: 
				camera.head.position.y = move_toward(camera.head_level,camera.head.position.y,.2)
				slide.stop()
		
	else: #DECCELERATION ZONE
		running.stop()
		slide.stop()
		acceleration = move_toward(acceleration, 0, deccel)
		a_point = move_toward(a_point, 0, deccel/10)
		a_done = false
		velocity.x = move_toward(velocity.x, 0, abs(velocity.x)/5 + deccel/2)
		velocity.z = move_toward(velocity.z, 0, abs(velocity.z)/5 + deccel/2)
	if !is_on_floor():
		base_speed = move_toward(base_speed,SPEED,deccel/500)
		curve_x = 0.0
		set_speed = base_speed
		is_sliding = false
		is_crouching = false
		camera.head.position.y = move_toward(camera.head_level,camera.head.position.y,.2)
		slide.stop()
		running.stop()
	
	
	velocity += knockback_velocity
	cur_speed = SPEED + acceleration 
	move_and_slide()
#endregion

#COMBAT
	combat.combat(delta)
#Spells interactions on player
	#fireball knockback


#region NPC interactions
	check_npc()
	if Input.is_action_just_pressed("Interact"):
		if near_npc: npc.dialogue(delta)
	
#endregion
