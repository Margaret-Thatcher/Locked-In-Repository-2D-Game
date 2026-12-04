extends Area3D


func _on_body_entered(body):
	if body.is_in_group("player"):
		var level = get_tree().current_scene
		if level.all_collected():
			level.win()
		else:
			level.show_message("You still need: " + level.still_needed())
