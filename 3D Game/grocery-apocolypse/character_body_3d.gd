extends CharacterBody3D


const SPEED = 5.0
const SPRINT_SPEED = 7.0
const JUMP_VELOCITY = 6
const BOB_FREQ = 3
const BOB_AMP = 0.05
#for head bobble

@export var mouse_sensitivity := 0.005
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
#for head bobble
var bob_time = 0.0
var head_start_y = 0.0
#for head bobble

@onready var anim = $AnimationPlayer

func _input(event):
	if event.is_action_pressed("ui_select"):
		anim.play("Shopping cart push")
		
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	head_start_y = head.position.y
	#for head bobble
	
func _process(delta):
	if is_on_floor() and velocity.length() > 0.1:
		bob_time += delta * velocity.length() * BOB_FREQ

		head.position.y = head_start_y + sin(bob_time) * BOB_AMP
	else:
		head.position.y = lerp(
		head.position.y,
		head_start_y,
		delta * 10.0
		)
		
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var current_speed = SPEED
	if Input.is_action_pressed("sprint"):
			current_speed = SPRINT_SPEED
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()
	
func _on_cart_hitbox_body_entered(body):
	if body.is_in_group("zombie"):
		var direction = (body.global_position - global_position).normalized()

		body.apply_knockback(direction, 12.0)
