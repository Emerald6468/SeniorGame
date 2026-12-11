extends Node3D

#const HUB = preload("res://Scenes/Zones/Hub/hub_blockout_v2.tscn")
#const ZONE_1_MANAGER = preload("res://Scenes/Zones/Zone1/Zone1Manager.tscn")

var HUB
var ZONE_1_MANAGER


@export_node_path var CurrentZone
@export_enum("Hub", "Zone1", "Tutorial") var Destination: String

@onready var teleport_collision: Area3D = $TeleportCollision
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	HUB = load("res://Scenes/Zones/Hub/hub_blockout_v2.tscn")
	ZONE_1_MANAGER = load("res://Scenes/Zones/Zone1/Zone1Manager.tscn")
	print("IM HERE")
	if get_node(CurrentZone) is Level:
		CurrentZone = find_zone()
		print("ZONE" + str(CurrentZone))
	else: CurrentZone = get_node(CurrentZone)


# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	if teleport_collision.has_overlapping_bodies():
		var body_list = teleport_collision.get_overlapping_bodies()
		for body in body_list:
			if body is Player:
				teleport()

func find_zone():
	var zone = get_node(CurrentZone).get_parent()
	#zone = zone.name
	return zone
func teleport():
	match Destination:
		"Hub":
			var hub = HUB.instantiate()
			CurrentZone.add_sibling(hub)
			print("heading to hub")
			CurrentZone.queue_free()
		"Zone1":
			var zone1 = ZONE_1_MANAGER.instantiate()
			CurrentZone.add_sibling(zone1)
			print("heading to zone1")
			CurrentZone.queue_free()
		"Tutorial":
			pass
