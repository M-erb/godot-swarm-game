class_name Exp extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

signal indicator(amt: int, pos: Vector2)

enum TYPES {Bronze, Jade, Diamon, Sapphire}
var type := TYPES.Bronze

const expAmts := {
	TYPES.Bronze: {
		'value': 100,
		'skin': 0
	},
	TYPES.Jade: {
		'value': 300,
		'skin': 1
	},
	TYPES.Diamon: {
		'value': 700,
		'skin': 2
	},
	TYPES.Sapphire: {
		'value': 900,
		'skin': 3
	}
}

func _ready() -> void:
	self.body_entered.connect(handlePlayerCollect)

func _process(_delta: float) -> void:
	sprite.frame = expAmts[type]['skin']

func handlePlayerCollect(body: Node2D) -> void:
	if body is Player:
		var player : Player = body
		player.expCollected += expAmts[type]['value']
		
		handleRemove()

func handleRemove() -> void:
	#TODO: add sound and maybe an animation
	
	indicator.emit(expAmts[type]['value'], global_position)
	queue_free()
