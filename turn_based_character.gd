@abstract extends Character
class_name TurnBasedCharacter
##The character class used for a turn-based system.

##The side's turn.
enum Turn {
	##The player's turn.
	PLAYER,
	##The enemy's turn.
	ENEMY
}

##The current side's turn.
static var turn:Turn = Turn.PLAYER
##If a character is in an extra turn, this is [code]true[/code].
var extra_turn:bool
##The order of characters to play in a turn.
static var order:Array[TurnBasedCharacter]
##The delay between actions.
static var delay:float

func _ready() -> void:
	super()
	order.append(self)

##Starts the character's turn.
func start() -> void:
	await pre_turn_effects()

##Ends the character's turn
func end() -> void:
	await post_turn_effects()
	start_next_character()

##Starts the next character's turn
func start_next_character() -> void:
	if order.has(self) and order.find(self)+1 < order.size():
		order[order.find(self)+1].start()
	else:
		#if self is Player:
			#turn = Turn.ENEMY
			#player.start()
		#elif self is Enemy:
			#turn = Turn.PLAYER
			#order[0].start()
		pass

##Activates effects that apply before the start of the character's turn.
@abstract func pre_turn_effects() -> void
##Activates effects that apply after the end of the character's turn.
@abstract func post_turn_effects() -> void
