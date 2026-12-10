class_name Pistol extends Sprite2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func action() -> void:
	animation_player.play('action')
