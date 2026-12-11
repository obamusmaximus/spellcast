class_name BodyInput
extends RefCounted
## The body's reading of the movement and jump actions, in one place so a loadout can take the keyboard away from
## it (`Player.set_body_input_locked`): while a loadout types into its own console, WASD and Space are letters, not
## movement. Locked, it reads as no keys held. Owned by Player and handed to the parts that read input.

var locked: bool = false


## WASD as a vector (x right, y back), as `Input.get_vector` gives it.
func move_vector() -> Vector2:
	if locked:
		return Vector2.ZERO
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")


func jump_pressed() -> bool:
	return not locked and Input.is_action_just_pressed("jump")


func jump_released() -> bool:
	return not locked and Input.is_action_just_released("jump")


func jump_held() -> bool:
	return not locked and Input.is_action_pressed("jump")


func forward_held() -> bool:
	return not locked and Input.is_action_pressed("move_forward")
