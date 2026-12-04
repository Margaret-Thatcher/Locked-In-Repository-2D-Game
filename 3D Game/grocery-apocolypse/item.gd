extends Area3D

# name shown above the product, also what the shopping list checks
@export var item_name = ""
# the product model on the shelf that disappears when picked up
@export var product : Node3D

var near = false


func _ready():
	$Label3D.text = item_name


func _physics_process(delta):
	if not near:
		return
	var level = get_tree().current_scene
	if item_name in level.collected:
		$Label3D.text = item_name
		return
	if Input.is_key_pressed(KEY_E):
		if level.collect(item_name):
			if product != null:
				product.queue_free()
			queue_free()


func _on_body_entered(body):
	if body.is_in_group("player"):
		near = true
		var level = get_tree().current_scene
		if not item_name in level.collected:
			$Label3D.text = "Press E to collect " + item_name


func _on_body_exited(body):
	if body.is_in_group("player"):
		near = false
		$Label3D.text = item_name
