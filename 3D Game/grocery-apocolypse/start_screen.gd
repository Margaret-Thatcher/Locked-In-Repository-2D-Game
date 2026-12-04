extends Control


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_start_button_down():
	get_tree().change_scene_to_file("res://level.tscn")


func _on_how_to_play_button_down():
	$Main.hide()
	$HowToPlay.show()


func _on_back_button_down():
	$Main.show()
	$HowToPlay.hide()
