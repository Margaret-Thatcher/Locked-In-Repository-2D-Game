extends Area3D

# name shown above the product, also what the shopping list checks
@export var item_name = ""
# path to the product model on the shelf that disappears when picked up
@export var product_path = NodePath()

@onready var grab_sound = $AudioStreamPlayer3D

var near = false


func _ready():
	add_to_group("items")
	$Label3D.text = item_name


# called by the level when the player has held E long enough
func take():
	grab_sound.play()
	grab_sound.finished.connect(_on_sound_finished)
	var product = get_node_or_null(product_path)
	if product != null:
		product.queue_free()
#	queue_free()

func _on_sound_finished():
	var product = get_node_or_null(product_path)
	if product != null:
		product.queue_free()

		queue_free()
		


func _on_body_entered(body):
	if body.is_in_group("player"):
		near = true


func _on_body_exited(body):
	if body.is_in_group("player"):
		near = false
