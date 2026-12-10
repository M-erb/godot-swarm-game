class_name Explosion extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var aniPlayer: AnimationPlayer = $AnimationPlayer

var dmg:int = 0

func _process(_delta: float) -> void:
	aniPlayer.play('explosion')
	splashDmg()
	
	await aniPlayer.animation_finished
	self.queue_free()

func splashDmg() -> void:
	for body: Node2D in self.get_overlapping_bodies():
		if body is Enemy:
			var enemy:Enemy = body
			
			if enemy.state != Enemy.STATES.Dying and dmg > 0:
				enemy.applyDmg(dmg)
