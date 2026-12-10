class_name DmgIndicator extends Node2D

@onready var dmgLabel: Label = $DmgLabel

var dmg := 0

func _ready() -> void:
	showDmg()

func showDmg() -> void:
	dmgLabel.text = str(dmg)
	dmgLabel.modulate.a = 1.0
	
	var tween = create_tween().set_parallel(true)
	
	tween.tween_property(dmgLabel, 'position', Vector2(-6, -10), 0.5) \
		.from(Vector2(-6, -2)) \
		.set_trans(Tween.TRANS_ELASTIC) \
		.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(dmgLabel, 'modulate:a', 0.5, 1) \
		.from(1.0) \
		.set_ease(Tween.EASE_OUT)
	
	await tween.finished
	
	self.queue_free()
