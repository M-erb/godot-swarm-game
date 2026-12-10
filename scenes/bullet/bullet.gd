class_name Bullet extends AnimatableBody2D

@export var speed := 300
@export var dmg := 25

@onready var isVisibleNode: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

func _ready() -> void:
	isVisibleNode.screen_exited.connect(distroy)

func _physics_process(delta: float) -> void:
	var direction := Vector2.from_angle(self.rotation)
	var collition := move_and_collide(direction * speed * delta)
	
	if collition != null:
		print('collided!: ', collition)

func distroy() -> void:
	self.queue_free()
