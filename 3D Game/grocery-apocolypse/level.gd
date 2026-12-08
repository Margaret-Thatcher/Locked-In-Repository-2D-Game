extends Node3D

var shopping_list = ["Apple", "Bread", "Chocolate", "Ice Cream"]
var collected = []
var finished = false
var hold = 0.0
var last_target = null
var hits = 0
var max_hits = 3

# seconds the player has to hold E to collect an item
@export var hold_time = 1.0

@onready var player = $NavigationRegion3D/Store/MainPlayer/CharacterBody3D
@onready var cart_items = player.get_node("Head/ShoppingCart/CartItems")
@onready var list_paper = player.get_node("Head/ListPaper")

func _ready():
	player.add_to_group("player")
	update_list()
	show_message("Hold E next to an item to collect it, then go to the register!")


func _physics_process(delta):
	if finished:
		$HUD/Prompt.hide()
		return

	# find the closest item the player is standing next to
	var target = null
	var best = 1000.0
	for item in get_tree().get_nodes_in_group("items"):
		if item.near and not item.item_name in collected:
			var d = item.global_position.distance_to(player.global_position)
			if d < best:
				best = d
				target = item

	if target == null:
		hold = 0.0
		last_target = null
		$HUD/Prompt.hide()
		return

	if target != last_target:
		hold = 0.0
		last_target = target
		$HUD/Prompt/Row/Text/Name.text = target.item_name

	$HUD/Prompt.show()
	if Input.is_key_pressed(KEY_E):
		hold += delta
	else:
		hold = 0.0
	$HUD/Prompt/Row/Ring.value = hold / hold_time * 100

	if hold >= hold_time:
		hold = 0.0
		last_target = null
		collect(target.item_name)
		target.take()


func collect(item_name):
	if item_name in shopping_list and not item_name in collected:
		collected.append(item_name)
		update_list()
		cart_items.add_item(item_name)
		# hide the name tags of any other copy of the same item
		for item in get_tree().get_nodes_in_group("items"):
			if item.item_name == item_name:
				item.get_node("Label3D").hide()
		return true
	return false


func update_list():
	var text = "SHOPPING LIST\n"
	for item in shopping_list:
		if item in collected:
			text += "[x] " + item + "\n"
		else:
			text += "[ ] " + item + "\n"
	$HUD/ListLabel.text = text
	list_paper.text = text


func all_collected():
	return collected.size() == shopping_list.size()


func still_needed():
	var needed = []
	for item in shopping_list:
		if not item in collected:
			needed.append(item)
	return ", ".join(needed)


func show_message(text):
	$HUD/Message.text = text
	$HUD/Message.show()
	$MessageTimer.start()


func _on_message_timer_timeout():
	$HUD/Message.hide()


func win():
	if finished:
		return
	finished = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().call_deferred("change_scene_to_file", "res://win_screen.tscn")


func hurt():
	if finished:
		return
	hits += 1
	if hits >= max_hits:
		lose()
	else:
		show_message("A zombie hit you! " + str(max_hits - hits) + " hits left")


func lose():
	if finished:
		return
	finished = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().call_deferred("change_scene_to_file", "res://lose_screen.tscn")
