extends Character
class_name Player
##The player.

##The node group [Player] gets added to.
static var player_group_name:String = "player"

func _ready() -> void:
	super()
	add_to_group(player_group_name)

func _physics_process(delta: float) -> void:
	velocity = Input.get_vector("left", "right", "up", "down") * speed
	#platformer alternative
	#velocity.x = Input.get_axis("left", "right") * speed
	#if Input.is_action_just_pressed("jump"):
		#jump()
	if Input.get_vector("left", "right", "up", "down"):
		moving = true
	else:
		moving = false
	move_and_slide()

##Kills the player.
func die() -> void:
	remove_from_group(player_group_name)
	super()
