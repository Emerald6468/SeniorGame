extends Node
@onready var player: Player = $".."
@onready var player_audio: Node = %PlayerAudio
const JUMP_VELOCITY = 6.0
var cur_jump

#region Collisions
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

func gravity(delta):
	# Add the gravity.
	if not player.is_on_floor():
		#increase fall with shift
		var mod = 1.0
		var wall_mod = 1.0
		if Input.is_action_pressed("Slide") and !player.is_sliding: mod += 2.0
		if player.is_on_wall(): wall_mod = wall_run_mod 
		player.velocity += player.get_gravity() * delta * mod * wall_mod
		#allow roadrunner time
		r_available = true

func jump_manager():
	cur_jump = JUMP_VELOCITY * ItemManager.jump_height_mod
	# Handle jump.
	if player.is_on_floor(): 
		if was_on_ground: player.jump_audio.play()
		roadrunner_time()
		coyote_time_available = true
		was_on_ground = true
		c_start = false
		block_walls = false
	elif coyote_time_available and was_on_ground : 
		coyote_time()
		was_on_ground = false
	else: was_on_ground = false
	if player.get_slide_collision_count() > 0: 
		last_collision = player.get_last_slide_collision().get_collider()
	if Input.is_action_just_pressed("Jump") and (player.is_on_floor() or coyote_time_available):
		normal_jump(cur_jump)
	elif Input.is_action_just_pressed("Jump") and player.is_on_wall_only():
		wall_jump(cur_jump)

func normal_jump(jump):
	coyote_time_available = false
	player.jump_audio.play()
	#if is_sliding: jump *= slide_jump
	player.velocity.y = jump

func wall_jump(jump):
	if last_wall_jumped != last_collision or !block_walls:
				block_walls = true
				last_wall_jumped = last_collision
				player.jump_audio.play()
				player.velocity.y = jump
#endregion

func jumping(delta: float) -> void:
	gravity(delta)
	jump_manager()
	
