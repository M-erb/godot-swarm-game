class_name ExpIndicator extends Node2D

@onready var label: Label = $Label

var amt := 0

func _ready() -> void:
	showDmg()

func showDmg() -> void:
	label.text = str(amt)
	label.modulate.a = 1.0
	
	var tween = create_tween().set_parallel(true)
	
	tween.tween_property(label, 'position', Vector2(-6, -10), 0.5) \
		.from(Vector2(-6, -2)) \
		.set_trans(Tween.TRANS_ELASTIC) \
		.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(label, 'modulate:a', 0.5, 1) \
		.from(1.0) \
		.set_ease(Tween.EASE_OUT)
	
	await tween.finished
	
	self.queue_free()
