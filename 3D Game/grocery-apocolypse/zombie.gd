extends CharacterBody3D

@export var speed = 3.0
@export var attack_delay = 1.5
@export var knockback_resistance = 15.0

var state = "idle"
var player = null
<<<<<<< HEAD
var touching = false
var attack_wait = 0.0

# Knockback
var knockback_velocity := Vector3.ZERO


func apply_knockback(push_direction: Vector3, force: float):
	knockback_velocity = push_direction.normalized() * force
=======
>>>>>>> 0982936d078c160461dc392c7b3eae21795f877d


func _physics_process(delta):

	if not is_on_floor():
		velocity += get_gravity() * delta

	match state:
		"idle":
			velocity.x = 0
			velocity.z = 0

		"chasing":
			$NavigationAgent3D.target_position = player.global_position

<<<<<<< HEAD
			var next_position = $NavigationAgent3D.get_next_path_position()
			var move_direction = next_position - global_position

			move_direction.y = 0
			move_direction = move_direction.normalized()

			velocity.x = move_direction.x * speed
			velocity.z = move_direction.z * speed

	# Apply knockback on top of normal movement
	velocity.x += knockback_velocity.x
	velocity.z += knockback_velocity.z

	# Gradually reduce knockback
	knockback_velocity = knockback_velocity.move_toward(
		Vector3.ZERO,
		knockback_resistance * delta
	)

	# Turn zombie toward movement direction
	if Vector2(velocity.x, velocity.z).length() > 0.1:
		$Model.rotation.y = atan2(velocity.x, velocity.z)

	# Zombie attacks
	if touching:
		attack_wait -= delta

		if attack_wait <= 0:
			attack_wait = attack_delay
			get_tree().current_scene.hurt()
=======
	# turn the zombie the way it is walking
	if Vector2(velocity.x, velocity.z).length() > 0.1:
		$Model.rotation.y = atan2(-velocity.x, -velocity.z)
>>>>>>> 0982936d078c160461dc392c7b3eae21795f877d

	move_and_slide()


func _on_vision_body_entered(body):
	if body.is_in_group("player"):
		player = body
		state = "chasing"
		$AnimationPlayer.play("walk")


func _on_vision_body_exited(body):
	if body.is_in_group("player"):
		player = null
		state = "idle"
		$AnimationPlayer.stop()
		$Model.rotation.x = 0
		$Model.rotation.z = 0
		$Model.position.y = 0


func _on_hitbox_body_entered(body):
	if body.is_in_group("player"):
<<<<<<< HEAD
		touching = true
		attack_wait = 0.8


func _on_hitbox_body_exited(body):
	if body.is_in_group("player"):
		touching = false
		
func push_zombie(body):
	if body.is_in_group("zombies"):
		var push_direction = body.global_position - global_position
		push_direction.y = 0

		body.apply_knockback(push_direction, 12.0)
=======
		get_tree().current_scene.lose()
>>>>>>> 0982936d078c160461dc392c7b3eae21795f877d
