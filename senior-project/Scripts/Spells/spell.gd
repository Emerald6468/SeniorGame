extends RigidBody3D
var facing

@onready var monitor: Area3D = $Monitor
@onready var aplayer: AnimationPlayer = $AnimationPlayer
var exploding = false
var s_done = false
var found_collisions = false

@onready var cast: AudioStreamPlayer = $Cast
@onready var pop: AudioStreamPlayer = $Pop
@onready var mesh: MeshInstance3D = $Mesh

#Audio
const energy_pop = "res://Assets/Audio/SFX/sfx_spell_energy_hit.wav"
const fire_pop = "res://Assets/Audio/SFX/sfx_spell_fire_hit.wav"
const ice_pop = "res://Assets/Audio/SFX/sfx_spell_ice_disperse.wav"

#Creates
const EXPLOSION = preload("uid://c6f0gnsuxx2c6")
const ICE_CIRCLE = preload("uid://ca2gqkttwwbrx")

#materials
const GREEN_ORB = preload("uid://cw7bcghcy0sgq")
const RED_ORB = preload("uid://cev8xw6mbfnqq")

#spell speeds
@export_category("Spell Speeds:")
@export var green_orb_speed: float = 1.0
@export var red_orb_speed: float = 1.0
@export var fireball_speed: float = 1.0
@export var icedart_speed: float = 1.0

#casting times
@export_category("Casting Times:")
@export var green_orb_CT: float = 1.0
@export var red_orb_CT: float = 1.0
@export var fireball_CT: float = 1.0
@export var icedart_CT: float = 1.0

#spell damages
@export_category("Spell Damages:")
@export var green_orb_damage: float = 1.0
@export var red_orb_damage: float = 1.0
@export var fireball_damage: float = 1.0
@export var icedart_damage: float = 1.0

#spell costs
@export_category("Spell Costs:")
@export var green_orb_cost: float = 20.0
@export var red_orb_cost: float = 20.0
@export var fireball_cost: float = 20.0
@export var icedart_cost: float = 20.0

#spell arrays
@export_category("Cosmetic:")
@export var all_meshes: Array[Mesh]
@export var all_materials: Array[Material]
var all_speeds: Array[float]
var all_CT: Array[float]
var all_damage: Array[float]
var all_costs: Array[float]
var all_pops: Array = [energy_pop,energy_pop,fire_pop,ice_pop]

#spell variables
var spell_num:int 
var spell_name:String
var spell_mesh: Mesh
var spell_material: Material
var spell_speed:float
var cast_time:float
var spell_damage:float
var spell_cost:float
var spell_pop

#spell tags
var explodes:bool = false
var burns:bool = false
var freezes:bool = false
var creates_circles: bool = false
var size_modifier: float = 1.0

#item tags
#var bignslow:bool = false

func setspell(spell:String):
	all_speeds = [green_orb_speed,red_orb_speed,fireball_speed,icedart_speed]
	all_CT = [green_orb_CT,red_orb_CT,fireball_CT,icedart_CT]
	all_damage = [green_orb_damage,red_orb_damage,fireball_damage,icedart_damage]
	all_costs =[green_orb_cost,red_orb_cost,fireball_cost,icedart_cost]
	match spell:
		"GreenOrb":
			spell_num = 0
		"RedOrb":
			spell_num = 1
		"Fireball":
			spell_num = 2
			explodes = true
			burns = true
		"IceDart":
			spell_num = 3
			freezes = true
			creates_circles = true
	#Setting Spells variables
	spell_name = spell
	spell_mesh = all_meshes[spell_num]
	spell_material = all_materials[spell_num]
	spell_speed = all_speeds[spell_num]
	cast_time = all_CT[spell_num]
	spell_damage = all_damage[spell_num]
	spell_cost = all_costs[spell_num]
	spell_pop = all_pops[spell_num]
	
	#item modifiers
	if ItemManager.bignslow: 
		print("test")
		size_modifier = ItemManager.size_modifier
		spell_speed = 5

func get_cooldown():
	return cast_time

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pop.stream = ResourceLoader.load(spell_pop)
	cast.play()
	facing = global_rotation
	apply_central_impulse(facing)
	mesh.set_mesh(spell_mesh)
	mesh.set_surface_override_material(0,spell_material)
	mesh.scale.x *= size_modifier; mesh.scale.y *= size_modifier; mesh.scale.z *= size_modifier
	#if spell_name == "IceDart": 
	mesh.rotate_x(deg_to_rad(-90))

func dissapear():
	if explodes and !exploding:
		exploding = true
		if explodes:
			var explosion = EXPLOSION.instantiate()
			add_sibling(explosion)
			explosion.global_position = global_position
			explosion.scale.x *= size_modifier; explosion.scale.y *= size_modifier; explosion.scale.z *= size_modifier
		if !aplayer.is_playing(): 
			pop.play()
			aplayer.play("explode")
			var e_time = aplayer.get_section_end_time()
			await get_tree().create_timer(e_time).timeout
			s_done = true
		print("hit")
	else:
		pop.play()
		await get_tree().create_timer(1).timeout
		s_done = true
		

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !found_collisions:
		var forward_dir = -global_transform.basis.z.normalized()
		var speed = (forward_dir) * spell_speed * delta
		#print("Spell: " + spell_name + " speed " + str(spell_speed) + " at " + str(speed))
		global_translate(speed)
	#Collision
	if monitor.has_overlapping_bodies() and !exploding and !found_collisions:
		#print(str(monitor.get_overlapping_bodies()))
		var collisions = monitor.get_overlapping_bodies()
		for collision in collisions:
			if collision.is_in_group("Collidable_enviroment"):
				if creates_circles and collision.is_in_group("Floor"): 
					var ice_circle = ICE_CIRCLE.instantiate()
					add_sibling(ice_circle)
					#rint("spell_pos")
					ice_circle.global_position = global_position
					ice_circle.find_floor()
				elif str(collision).contains("Bell"):
					collision.get_child(1).play()
				dissapear()
			elif collision is Enemy:
				print("enemy")
				if burns: collision.on_fire = true;collision.b_timer = true
				if freezes: collision.froze = true;collision.f_timer = true
				dissapear()
				collision.got_hit(spell_name,spell_damage)
		found_collisions = true
	if s_done:
		queue_free()
		
		
