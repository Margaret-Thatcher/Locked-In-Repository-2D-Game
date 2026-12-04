extends Area3D

# name shown above the product, also what the shopping list checks
@export var item_name = ""
# the product model on the shelf that disappears when picked up
@export var product : Node3D


func _ready():
	$Label3D.text = item_name


func _on_body_entered(body):
	if body.is_in_group("player"):
		var level = get_tree().current_scene
		if level.collect(item_name):
			if product != null:
				product.queue_free()
			queue_free()
