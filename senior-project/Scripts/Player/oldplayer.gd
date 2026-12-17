class_name OldPlayer
extends CharacterBody3D

#region Speed Vars
#Base Speed
const SPEED = 8.0
const JUMP_VELOCITY = 6.0
var knockback_velocity:Vector3

#Flexible Speed
@export var in_hub = false
var base_speed
var max_speed = 17.0
var og_max = max_speed
var accel = 0.04
var deccel = .25
var cur_jump
#endregion

#region Coyote/RoadRunner
#Coyote time
var was_on_ground = false
var coyote_time_available = false
var c_start = false
@export var c_time = .2

#roadrunner time
var r_available = false
@export var r_time = .1
var deccel_pause = false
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

#Wall Jumping
var last_collision
var last_wall_jumped
var block_walls = false

#wall_run
var on_wall = false
@export var wall_run_mod = .6
#endregion

#region Camera Vars
#Camera
var mouse_sensitivity = 0.4
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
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

#region NPC Systems
#NPC systems
var near_npc = false
var npc
@onready var npc_checker: Area3D = $NPCChecker
#endregion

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
@onready var running: AudioStreamPlayer = $Running
@onready var jump_audio: AudioStreamPlayer = $Jump
@onready var jump_land: AudioStreamPlayer = $JumpLand
@onready var slide: AudioStreamPlayer = $Slide
@onready var slide_start_audio: AudioStreamPlayer = $SlideStart
#endregion

#region Camera Sauce

func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_FREQ) * BOB_AMP
	return pos

func headtilt(tilt:String):
	var air_mod = 1.0 
	if !is_on_floor(): air_mod = 0.7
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
	cur_camera_fov = camera_fov + (base_speed *.6)
	camera.fov = cur_camera_fov
	get_node("UI").toggle_speedlines(is_sliding)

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

func coyote_time():
	if !c_start:
		c_start = true
		await get_tree().create_timer(c_time).timeout
		coyote_time_available = false

func roadrunner_time():
	if r_available:
		r_available = false
		deccel_pause = true
		await get_tree().create_timer(r_time).timeout
		deccel_pause = false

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

#region Jumps

func gravity(delta):
	# Add the gravity.
	if not is_on_floor():
		#increase fall with shift
		var mod = 1.0
		var wall_mod = 1.0
		if Input.is_action_pressed("Slide") and !is_sliding: mod += 2.0
		if is_on_wall(): wall_mod = wall_run_mod 
		velocity += get_gravity() * delta * mod * wall_mod
		#allow roadrunner time
		r_available = true

func jump_manager():
	# Handle jump.
	if is_on_floor(): 
		if !was_on_ground: jump_land.play()
		roadrunner_time()
		coyote_time_available = true
		was_on_ground = true
		c_start = false
		block_walls = false
	elif coyote_time_available and was_on_ground : 
		coyote_time()
		was_on_ground = false
	else: was_on_ground = false
	if get_slide_collision_count() > 0: 
		last_collision = get_last_slide_collision().get_collider()
	if Input.is_action_just_pressed("Jump") and (is_on_floor() or coyote_time_available):
		normal_jump(cur_jump)
	elif Input.is_action_just_pressed("Jump") and is_on_wall_only():
		wall_jump(cur_jump)

func normal_jump(jump):
	coyote_time_available = false
	jump_audio.play()
	if is_sliding: jump *= slide_jump
	velocity.y = jump

func wall_jump(jump):
	if last_wall_jumped != last_collision or !block_walls:
				block_walls = true
				last_wall_jumped = last_collision
				jump_audio.play()
				velocity.y = jump
#endregion

func dev_commands():
	if Input.is_action_just_pressed("DevScene1"):get_tree().change_scene_to_file("res://Scenes/Zones/Zone1/Arenas/arena_3.tscn")
	if Input.is_action_just_pressed("DevScene2"):get_tree().change_scene_to_file("res://Scenes/Zones/Zone1/Halls/hall_1.tscn")

	#QUIT GAME COMMAND/CTRL X
	if Input.is_action_just_pressed("DevQuit"):get_tree().quit()
	#RESTART SCENE
	if Input.is_action_just_pressed("Restart"):get_tree().reload_current_scene();Global.reset_all()
	
func _ready() -> void:
	camera.fov = camera_fov
	set_collision()
	
	base_speed = SPEED
	
	max_slide_speed = max_speed + 5.0
	head_level = $Head.position.y
	crouch_level = head_level - crouch_diff
	slide_level = head_level - slide_diff

func _physics_process(delta: float) -> void:
	dev_commands()
	#controlls mouse
	if !Global.InsideMenu: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.make_current()
#region Gravity and Jumping
	gravity(delta)
	jump_manager()
#endregion

#region Movement
	if in_hub: base_speed = SPEED
	
	#controls colision
	set_collision()
	check_floor()

	#keeps minimum speed
	if base_speed < SPEED: base_speed = SPEED
	cur_jump = JUMP_VELOCITY * ItemManager.jump_height_mod
	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#camera rotation for tilting
	if input_dir.x != 0:
		#tilt left
		if input_dir.x > 0:
			if rad_to_deg(camera.rotation.z) <= -tilt_degrees: tilt_finished = true
			else: tilt_finished = false
			headtilt("left")
		#tilt right
		if input_dir.x < 0:
			if rad_to_deg(camera.rotation.z) >= tilt_degrees: tilt_finished = true
			else: tilt_finished = false 
			headtilt("right")
	else: 
		headtilt("center")
		tilt_finished = false
	if direction:
		velocity.x = direction.x * base_speed * ItemManager.rSpeedMod
		velocity.z = direction.z * base_speed * ItemManager.rSpeedMod
		#mana recharge
		combat.mana_recharge(base_speed)
		
		if is_on_floor():
			var speed_diff = base_speed - max_speed
			if base_speed > max_speed and !slide_start and !deccel_pause and !on_ice:
				base_speed = move_toward(base_speed,max_speed,speed_diff/5)
				#print("test" + str(on_ice))
			#else:print(str(on_ice))
			if !running.playing:running.play()
			#increase speed normally
			if on_ice: max_speed = 100
			else: max_speed = og_max
			if !is_crouching and !is_sliding: base_speed = move_toward(base_speed,max_speed,accel)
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
					$Head.position.y = move_toward(slide_level,$Head.position.y,.03)
					if !slide.playing: slide.play()
			elif is_crouching:
				slide.stop()
				$Head.position.y = move_toward(crouch_level,$Head.position.y,.05)
			else: 
				$Head.position.y = move_toward(head_level,$Head.position.y,.2)
				slide.stop()
		
	else:
		running.stop()
		slide.stop()
		base_speed = move_toward(base_speed,SPEED,deccel)
		velocity.x = move_toward(velocity.x, 0, abs(velocity.x)/5 + deccel/2)
		velocity.z = move_toward(velocity.z, 0, abs(velocity.z)/5 + deccel/2)
	if !is_on_floor():
		base_speed = move_toward(base_speed,SPEED,deccel/500)
		curve_x = 0.0
		set_speed = base_speed
		is_sliding = false
		is_crouching = false
		$Head.position.y = move_toward(head_level,$Head.position.y,.2)
		slide.stop()
		running.stop()
	#Head bob
	t_bob += delta * velocity.length() * float(is_on_floor()) * float(!is_sliding)
	camera.transform.origin = _headbob(t_bob)
		
	move_and_slide()
#endregion

#COMBAT
	combat.combat(delta)


#Spells interactions on player
	#fireball knockback
	velocity += knockback_velocity

#region NPC interactions
	check_npc()
	if Input.is_action_just_pressed("Interact"):
		if near_npc: npc.dialogue(delta)
	
#endregion

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * mouse_sensitivity
		head.rotation_degrees.x -= event.relative.y * mouse_sensitivity
		head.rotation_degrees.x = clampf(head.rotation_degrees.x,-70,90)
