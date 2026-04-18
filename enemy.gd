extends Character
class_name Enemy
##An enemy.

##The node group [Enemy] gets added to.
static var enemy_group_name:String = "enemies"

func _ready() -> void:
	super()
	add_to_group(enemy_group_name)

func _physics_process(delta: float) -> void:
	chase_player()

##Kills the enemy.
func die() -> void:
	remove_from_group(enemy_group_name)
	super()

##Makes the enemy chase the player.
func chase_player() -> void:
	if player:
		velocity = position.direction_to(player.velocity).normalized() * speed
		#platformer alternative
		#velocity.x = position.direction_to(player.velocity).normalized().x * speed
		moving = true
	else:
		velocity = Vector2.ZERO
		moving = false
	move_and_slide()
