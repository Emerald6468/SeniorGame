@tool
extends Node

@export_tool_button("Hello","Callable") var button = hello

func hello():
	print("Hello World")
	print(items_size)

var items_size
@export var test = items_size
var dict_variable_key = "KEY"
var dict_variable_value = "VALUE"
var another_dict = {
	dict_variable_key: dict_variable_value,
}
@export var items:Dictionary

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		items = ItemManager.item_amounts 
		#print("test")
