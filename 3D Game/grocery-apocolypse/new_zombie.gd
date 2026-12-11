extends CharacterBody3D

# -------------------------
# STATES
# -------------------------

enum State {
	IDLE,
	CHASE,
	ATTACK,
	RAGDOLL
}

var current_state: State = State.IDLE

# -------------------------
# SETTINGS
# -------------------------

@export var speed: float = 3.5
@export var attack_distance: float = 2.0
@export var ragdoll_time: float = 3.0
@export var gravity: float = 9.8

# -------------------------
# VARIABLES
# -------------------------

var player: Node3D = null
var ragdoll_timer: float = 0.0

# -------------------------
# NODE REFERENCES
# -------------------------

@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D

@onready var physical_bone_simulator: PhysicalBoneSimulator3D = $Model/Skeleton3D/PhysicalBoneSimulator3D

func face_player(delta: float):

	if not is_instance_valid(player):
		return

	var target_position = player.global_position

	# Ignore vertical differences
	target_position.y = global_position.y

	# Calculate direction
	var direction = target_position - global_position

	if direction.length_squared() < 0.001:
		return

	# Calculate desired rotation
	var target_rotation = atan2(direction.x, direction.z)

	# Correct for model facing backwards
	target_rotation += PI

	# Smoothly rotate toward player
	rotation.y = lerp_angle(
		rotation.y,
		target_rotation,
		8.0 * delta
	)

# -------------------------
# READY
# -------------------------

func _ready():

	animation_player.animation_finished.connect(_on_animation_finished)

	animation_player.play("Zombie_Idle")

	print("Zombie initialized!")
	print("Animations: ", animation_player.get_animation_list())


# -------------------------
# STATE MACHINE
# -------------------------

func change_state(new_state: State):

	if current_state == new_state:
		return

	current_state = new_state

	match current_state:

		State.IDLE:
			velocity = Vector3.ZERO
			animation_player.play("Zombie_Idle")
	
		State.CHASE:
			animation_player.play("Zombie_Walk")

		State.ATTACK:
			velocity.x = 0
			velocity.z = 0
			animation_player.play("Zombie_Scratch")

		State.RAGDOLL:
			velocity = Vector3.ZERO
			animation_player.stop()
			physical_bone_simulator.physical_bones_start_simulation()


# -------------------------
# PHYSICS PROCESS
# -------------------------

func _physics_process(delta):

	match current_state:

		State.IDLE:
			idle_state()

		State.CHASE:
			chase_state(delta)

		State.ATTACK:
			attack_state()

		State.RAGDOLL:
			ragdoll_state(delta)


# -------------------------
# IDLE
# -------------------------

func idle_state():

	if is_instance_valid(player):
		change_state(State.CHASE)


# -------------------------
# CHASE
# -------------------------

func chase_state(delta):

	if not is_instance_valid(player):
		player = null
		change_state(State.IDLE)
		return

	# Check distance to player
	var distance = global_position.distance_to(player.global_position)

	# Enter attack state
	if distance <= attack_distance:
		velocity.x = 0
		velocity.z = 0
		change_state(State.ATTACK)
		return

	# Tell navigation agent where player is
	navigation_agent.target_position = player.global_position

	# Get next position on navigation path
	var next_position = navigation_agent.get_next_path_position()

	# Calculate direction
	var direction = global_position.direction_to(next_position)

	# Move zombie
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	face_player(delta)
	
	# Rotate zombie toward player
	if direction.length_squared() > 0.001:
		look_at(
			Vector3(
				player.global_position.x,
				global_position.y,
				player.global_position.z
			),
			Vector3.UP
		)
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0

	move_and_slide()


# -------------------------
# ATTACK
# -------------------------

func attack_state():

	if not is_instance_valid(player):
		player = null
		change_state(State.IDLE)
		return

	face_player(get_physics_process_delta_time())

	var distance = global_position.distance_to(player.global_position)

	if distance > attack_distance * 1.3:
		change_state(State.CHASE)


# -------------------------
# ATTACK ANIMATION FINISHED
# -------------------------

func _on_animation_finished(anim_name: StringName):

	if current_state == State.ATTACK and anim_name == "Zombie_Scratch":

		if is_instance_valid(player):

			var distance = global_position.distance_to(player.global_position)

			if distance <= attack_distance:
				animation_player.play("Zombie_Scratch")
			else:
				change_state(State.CHASE)

		else:
			change_state(State.IDLE)


# -------------------------
# DETECTION
# -------------------------

func _on_detection_area_body_entered(body):

	if body.is_in_group("player"):

		player = body

		if current_state == State.IDLE:
			change_state(State.CHASE)


func _on_detection_area_body_exited(body):

	if body == player:

		player = null

		if current_state != State.RAGDOLL:
			change_state(State.IDLE)


# -------------------------
# RAGDOLL
# -------------------------

func take_impact():

	if current_state == State.RAGDOLL:
		return

	ragdoll_timer = ragdoll_time

	change_state(State.RAGDOLL)


func ragdoll_state(delta):

	ragdoll_timer -= delta

	if ragdoll_timer <= 0:
		recover_from_ragdoll()


func recover_from_ragdoll():

	physical_bone_simulator.physical_bones_stop_simulation()

	if is_instance_valid(player):
		change_state(State.CHASE)
	else:
		change_state(State.IDLE)
