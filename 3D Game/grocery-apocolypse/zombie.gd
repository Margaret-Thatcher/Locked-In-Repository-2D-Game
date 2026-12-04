extends CharacterBody3D

@export var speed = 3.0

var state = "idle"
var player = null


func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

	match state:
		"idle":
			velocity.x = 0
			velocity.z = 0
		"chasing":
			$NavigationAgent3D.target_position = player.global_position
			var next_position = $NavigationAgent3D.get_next_path_position()
			var direction = next_position - global_position
			direction.y = 0
			direction = direction.normalized()
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed

	# turn the zombie the way it is walking
	if Vector2(velocity.x, velocity.z).length() > 0.1:
		$Model.rotation.y = atan2(-velocity.x, -velocity.z)

	move_and_slide()


func _on_vision_body_entered(body):
	if body.is_in_group("player"):
		player = body
		state = "chasing"
		$AnimationPlayer.play("walk")


func _on_vision_body_exited(body):
	if body.is_in_group("player"):
		state = "idle"
		$AnimationPlayer.stop()
		$Model.rotation.x = 0
		$Model.rotation.z = 0
		$Model.position.y = 0


func _on_hitbox_body_entered(body):
	if body.is_in_group("player"):
		get_tree().current_scene.lose()
