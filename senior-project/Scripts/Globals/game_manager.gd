extends Node3D

var timer = false
var time = 1
var cur_time:int
var cur_slot = SaveSystem.current_file
@export_enum("Splitshot","BigNSlow") var character_items: Array[int]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(len(character_items)):
		match character_items[i]:
			0: print("0000")
			1:ItemManager.speed_modifier = 0.2; ItemManager.size_modifier += 2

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
	game_clock()
