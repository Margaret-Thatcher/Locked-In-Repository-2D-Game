extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
enum State {
	IDLE,
	CHASE,
	ATTACK,
	RAGDOLL
}
var current_state: State = State.IDLE


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
