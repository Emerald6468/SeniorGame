
extends Node3D

var timer = false
var time = 1
var cur_time:int
var cur_slot = SaveSystem.current_file
@onready var item_selector: Node = $ItemSelector

@export_enum("Hub","Hall1") var start_scene_name = "Hub"
var start_scene_path
var STARTING_SCENE

func set_scene(name):
	match name:
		"Hub":  start_scene_path = ("res://Scenes/Zones/Hub/hub_blockout_v2.tscn")
		"Hall1": start_scene_path = ("res://Scenes/Zones/Zone1/Halls/hall_1.tscn")
	STARTING_SCENE = load(start_scene_path)
	var starting_scene = STARTING_SCENE.instantiate()
	add_child(starting_scene)

# Called when the node enters the scene tree for the first time.
func _ready() -> void: 
	set_scene(start_scene_name)
	print("final"+str(SaveSystem.load_game()["current_items"]))
	item_effects()
			

func item_effects():
	var item_amounts = item_selector.cur_items
	SaveSystem.alter_save(cur_slot,"ItemDictionary",item_amounts)
	for item in item_amounts:
		match item:
			"SpeedBoost":for i in range(item_amounts[item]):
				ItemManager.rSpeedMod += .5
			"BigNSlow":for i in range(item_amounts[item]):
				if ItemManager.sSpeedMod > .3:  ItemManager.sSpeedMod -= .2
				ItemManager.size_modifier += 3
			"JumpTime":for i in range(item_amounts[item]):
				ItemManager.jump_height_mod += .3
	

func game_clock():
	if !timer:
		timer = true
		await get_tree().create_timer(time).timeout
		cur_time = SaveSystem.load_game()["TimePlayed"]
		cur_time += time
		SaveSystem.alter_save(cur_slot,"TimePlayed",cur_time)
		timer = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if SaveSystem.came_from_save:game_clock()
