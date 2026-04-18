extends Character
class_name PlatformerCharacter
##The character class used for a platformer system.

##Emitted when the character jumps.
signal jumped(character:PlatformerCharacter)
##Emitted when the character touches the ground.
signal touched_ground(character:PlatformerCharacter)

##The strength of gravity.
@export var gravity:float
##If [code]true[/code], enables the character to jump.
@export var can_jump:bool
##The character's jump strength.
@export var jump_strength:float
##The default amount of times the character can jump.
@export var default_jump_amount:int = 1:
	set(x): default_jump_amount = max(0,x)
##The amount of times the character can jump. Replenishes to default whenever the character touches the ground.
var jump_amount:int:
	set(x): jump_amount = max(0,x)
##If the character's on the ground, this is [code]true[/code].
var on_ground:bool:
	set(x):
		if x and not on_ground:
			touched_ground.emit(self)
		on_ground = true
		if on_ground:
			jump_amount = min(jump_amount, default_jump_amount)

func _physics_process(delta: float) -> void:
	super(delta)
	velocity.y += gravity * delta

##Makes the character jump
func jump() -> void:
	if can_jump and jump_amount:
		jump_amount -= 1
		velocity.y -= jump_strength
		jumped.emit()
