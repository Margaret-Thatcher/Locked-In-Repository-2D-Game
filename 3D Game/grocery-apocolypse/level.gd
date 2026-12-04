extends Node3D

var shopping_list = ["Apple", "Bread", "Chocolate", "Ice Cream"]
var collected = []
var finished = false

@onready var player = $NavigationRegion3D/Store/MainPlayer/CharacterBody3D


func _ready():
	player.add_to_group("player")
	update_list()
	show_message("Press E near an item to collect it, then go to the register!")


func collect(item_name):
	if item_name in shopping_list and not item_name in collected:
		collected.append(item_name)
		update_list()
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


func lose():
	if finished:
		return
	finished = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().call_deferred("change_scene_to_file", "res://lose_screen.tscn")
