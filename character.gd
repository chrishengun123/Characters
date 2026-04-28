extends CharacterBody2D
class_name Character
##The base class for all characters. [Player] and [Enemy] have this class as their default. To use specialized character classes, change their export class.

##Emitted when the character's health changes.
signal health_changed(character:Character, amount:int)
##Emitted when the character takes damage.
signal damaged(character:Character, amount:int)
##Emitted when the character dies.
signal death(character:Character)
##Emitted when the character moves.
signal moved(character:Character)
##Emitted when the character stops moving.
signal stopped(character:Character)

##The node group [Character] gets added to.
static var character_group_name:String = "characters"

##The list of characters.
var characters:Array[Character]:
	get:
		#arr is needed cause godot can't directly turn Array[Node] from the enemy group into Array[Character].
		var arr:Array[Character]
		arr.append_array(get_tree().get_nodes_in_group(character_group_name))
		return arr
##The player node. Used by Enemies and other NPCs. Remove if the [Player] class isn't used.
var player:Player:
	get:
		return get_tree().get_first_node_in_group(Player.player_group_name)
##The list of player characters. Used by Enemies and other NPCs. Remove if the [Player] class isn't used.
var players:Array[Player]:
	get:
		#arr is needed cause godot can't directly turn Array[Node] from the player group into Array[Player].
		var arr:Array[Player]
		arr.append_array(get_tree().get_nodes_in_group(Player.player_group_name))
		return arr
##The list of enemies. Remove if the [Enemy] class isn't used.
var enemies:Array[Enemy]:
	get:
		#arr is needed cause godot can't directly turn Array[Node] from the enemy group into Array[Enemy].
		var arr:Array[Enemy]
		arr.append_array(get_tree().get_nodes_in_group(Enemy.enemy_group_name))
		return arr

@export_category("Child Nodes")
##The character's collision shape.
@export var collision:CollisionShape2D
##The character's area. Used to detect collision.
@export var area:Area2D
@export_group("Timers")
##A timer for a hit flash. Set it's [member Timer.wait_time] to control how long the flash stays.
@export var hit_flash_timer:Timer
##A timer for invincibility after taking damage. Set it's [member Timer.wait_time] to control how long the character's invincible.
@export var invincibility_timer:Timer

@export_category("Properties")
@export_group("Health")
##Enables the health system.
@export var health_system_enabled:bool = true
##The character's max health.
@export_range(0, 100, 1, "or_greater") var max_health:int = 100:
	set(x):
		if !health_system_enabled:
			return
		max_health = max(0, x)
		health = health
##The character's health.
@export_range(0, 100, 1, "or_greater") var health:int = 100:
	set(x):
		if !health_system_enabled:
			return
		if hit_flash_timer:
			if x > health:
				modulate = Color.GREEN
				hit_flash_timer.start()
			elif x < health:
				modulate = Color.RED
				hit_flash_timer.start()
			else:
				modulate = Color.YELLOW
				hit_flash_timer.start()
		var delta:int = x - health
		health = clamp(x, 0, max_health)
		health_changed.emit(self, delta)
		if health <= 0:
			die()

@export_group("Basic Movement")
##The character's movement speed.
@export var speed:float
##If the character is moving, this is [code]true[/code].
var moving:bool:
	set(x):
		if x != moving:
			moving = x
			if moving: moved.emit(self)
			else: stopped.emit(self)

@export_group("Attack and Defence")
##The base amount of damage.
@export var attack:int
##Reduces damage taken. If negative, causes the player to take more damage.
@export var defence:int
##A percentage form of defence.
@export_range(0, 1, 0.01, "or_less") var defence_percent:float
##Blocks damage.
@export var block:int:
	set(x):
		block = max(0, x)

func _ready() -> void:
	if hit_flash_timer:
		hit_flash_timer.timeout.connect(end_hit_flash)
	add_to_group(character_group_name)

func _physics_process(delta: float) -> void:
	move_and_slide()

##Ends the hit flash effect.
func end_hit_flash() -> void:
	modulate = Color.WHITE

##Kills the character.
func die() -> void:
	death.emit(self)
	remove_from_group(character_group_name)
	queue_free()

##Damages the character. If [param pierce] is [code]true[/code], ignores block. If [param true_damage] is [code]true[/code], ignores defence.
func damage(amount:int, pierce:bool = false, true_damage:bool = false) -> void:
	if invincibility_timer:
		if invincibility_timer.time_left:
			return
	if not true_damage:
		amount = max(0, attack-defence-(attack*defence_percent))
	damaged.emit(self, amount)
	if block > 0 and not pierce:
		amount = max(0, amount - block)
		block -= amount
	health -= amount
