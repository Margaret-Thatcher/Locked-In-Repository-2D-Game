extends Node3D

@export var apple_model: PackedScene
@export var bread_model: PackedScene
@export var chocolate_model: PackedScene
@export var ice_cream_model: PackedScene

var collected_items: Array[String] = []

# Called when the node enters the scene tree for the first time.
func add_item(item_name: String):
	item_name = item_name.to_lower()
	
	if item_name in collected_items:
		return
	
	var model: PackedScene
	var slot: Marker3D
	
	match item_name:
		"apple":
			model = apple_model
			slot = $AppleSlot
		"bread":
			model = bread_model
			slot = $BreadSlot
		"chocolate":
			model = chocolate_model
			slot = $ChocolateSlot
		"ice cream":
			model = ice_cream_model
			slot = $IceCreamSlot
		_:
			return
		
	if model == null:
		return
	
	var item = model.instantiate()
	slot.add_child(item)
	item.position = Vector3.ZERO
	match item_name:
		"apple":
			item.scale *= 100.0
		"bread":
			item.scale *= 120.0
		"chocolate":
			item.scale *= 40.0
		"ice cream":
			item.scale *= 60.0

	collected_items.append(item_name)
