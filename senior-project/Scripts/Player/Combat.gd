extends Node
#nodes
@export_category("NODES")
@export_node_path var UI_path
var UI
#MANA
@export_category("MANA")
@export var max_mana:float = 100.0
@export var cur_mana:float
@export var mana_gain_mod:float = 1.0
var can_cast = true
var infinite_mana = false

#Spells
@export_category("SPELLS")
@onready var right_spell_spawn: Marker3D = %Right_Spell_Spawn
@onready var left_spell_spawn: Marker3D = %Left_Spell_Spawn
const BASIC_SPELL = preload("uid://cyik10fgpnsng")
var spell_array:Array[String] = ["GreenOrb","RedOrb","Fireball"]
enum SPELLTYPE{
	GreenOrb,
	RedOrb,
	Fireball,
	IceDart
}
@export var left_spell_type: SPELLTYPE
@export var right_spell_type: SPELLTYPE
var left_spell:String
var right_spell:String
var can_cast_left = true
var can_cast_right = true

#Attacks
@onready var aim_assist: RayCast3D = %AimAssist
var target_pos:Vector3

#Audio
@onready var wrong: AudioStreamPlayer = %Wrong
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	UI = get_node(str(UI_path))
	set_spell_type()
	cur_mana = max_mana

#region spells
func set_spell_type():
	match left_spell_type:
		SPELLTYPE.GreenOrb: left_spell = "GreenOrb"
		SPELLTYPE.RedOrb: left_spell = "RedOrb"
		SPELLTYPE.Fireball: left_spell = "Fireball"
		SPELLTYPE.IceDart: left_spell = "IceDart"
	match right_spell_type:
		SPELLTYPE.GreenOrb: right_spell = "GreenOrb"
		SPELLTYPE.RedOrb: right_spell = "RedOrb"
		SPELLTYPE.Fireball: right_spell = "Fireball"
		SPELLTYPE.IceDart: right_spell = "IceDart"

func left_spell_cooldown(left_cd):
	can_cast_left = false
	await get_tree().create_timer(left_cd,false,true).timeout
	can_cast_left = true

func right_spell_cooldown(right_cd):
	can_cast_right = false
	await get_tree().create_timer(right_cd,false,true).timeout
	can_cast_right = true

func mana_tracker(spell):
	if cur_mana > 0:
		can_cast = true
		if spell != null:
			var mana_cost = spell.spell_cost; cur_mana -= mana_cost
	else: can_cast = false

func mana_recharge(p_speed):
	var speed_mod = 1.0
	if p_speed > 15.0: speed_mod = 2.0
	cur_mana += (p_speed * mana_gain_mod * speed_mod)/60
	if cur_mana > max_mana: cur_mana = max_mana

func cast_left(assist):
	UI.wand_animation("left","LCast_Spell")
	var basic_spell = BASIC_SPELL.instantiate()
	basic_spell.setspell(left_spell)
	get_parent().add_sibling(basic_spell)
	#var left_cd = basic_spell.get_cooldown()
	#left_spell_cooldown(left_cd)
	mana_tracker(basic_spell)
	basic_spell.global_position = left_spell_spawn.global_position
	basic_spell.global_rotation = left_spell_spawn.global_rotation
	if assist:basic_spell.look_at(target_pos)

func cast_right(assist):
	UI.wand_animation("right","Cast_Spell")
	var basic_spell = BASIC_SPELL.instantiate()
	basic_spell.setspell(right_spell)
	get_parent().add_sibling(basic_spell)
	#var right_cd = basic_spell.get_cooldown()
	#right_spell_cooldown(right_cd)
	mana_tracker(basic_spell)
	basic_spell.global_position = right_spell_spawn.global_position
	basic_spell.global_rotation = right_spell_spawn.global_rotation
	if assist:basic_spell.look_at(target_pos)


func cant_cast():
	mana_tracker(null)
	if Input.is_action_just_pressed("Fire_Right") or Input.is_action_just_pressed("Fire_Left"):
		wrong.play()
#endregion

@warning_ignore("unused_parameter")
func combat(delta):
	#region Combat
	#Combat
	#Mana
	if Input.is_action_just_pressed("InfiniteMana"):infinite_mana = !infinite_mana
	if infinite_mana: cur_mana = max_mana
	UI.cur_mana = cur_mana
	#Attacks
	var assist = false
	if aim_assist.collide_with_bodies and str(aim_assist.get_collider())!="<Object#null>":
		target_pos = aim_assist.get_collision_point();assist = true
	var left = Input.is_action_just_pressed("Fire_Left")
	var right = Input.is_action_just_pressed("Fire_Right")
	if left and right and can_cast and can_cast_left and can_cast_right:
		cast_left(assist)
		cast_right(assist)
	elif left and can_cast and can_cast_left:
		cast_left(assist)
	elif right and can_cast and can_cast_right:
		cast_right(assist)
	else:cant_cast()
#endregion
