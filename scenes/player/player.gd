class_name Player extends CharacterBody2D

signal shoot(direction: Vector2, position: Vector2)
signal dead

enum States {Idle, Walk, Hurt, Dying, Won}

@export_category('Stats')
@export var state:States = States.Idle
@export var expCollected:int = 0
@export var health:int = 27
@export var debug:= false
@export_category('Modifiers')
@export var maxHealth:int = 100
@export var actionSpeedMod:float = 1.0
@export var speed:int = 50
@export var magnetStrength := 20.0
@export var minDmgModifier := 0.5
@export var maxDmgModifier := 1.1
@export var splashDmgModifier := 0.3
@export_category('nodes')
@export var armNode: Node2D
@export var weapon: Pistol
@export var bodySprite: Sprite2D
@export var aniPlayer: AnimationPlayer
@export var actionTimer: Timer
@export var muzzle: Node2D

@onready var magnetArea: Area2D = $MagnetArea
@onready var magnetSphere: CollisionShape2D = $MagnetArea/MagnetSphere
@onready var hurtArea: Area2D = $HurtArea

func _ready() -> void:
	actionTimer.timeout.connect(action)
	magnetSphere.shape.radius = magnetStrength
	# health = maxHealth

func _process(_delta: float) -> void:
	actionTimer.wait_time = 1 / actionSpeedMod

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if state == States.Won:
		return
	
	if state != States.Dying and state != States.Won:
		pointWeapon()
		attractExp(delta)
		detectEnemies()
		
		velocity = direction * speed
		move_and_slide()
	
	if !direction.is_zero_approx() and state != States.Hurt and state != States.Dying:
		state = States.Walk
		aniPlayer.play('walk')
	
	if direction.is_zero_approx() and state != States.Hurt and state != States.Dying:
		state = States.Idle
		aniPlayer.play('idle')

func detectEnemies() -> void:
	var bodies := hurtArea.get_overlapping_bodies()
	for body in bodies:
		if body is Enemy:
			var enemy:Enemy = body
			var dmg := enemy.determineDmg()
			takeDmg(dmg)

func takeDmg(dmg: int) -> void:
	if state == States.Dying or health <= 0:
		state = States.Dying
		return
	
	if state == States.Hurt:
		return
	
	health = max(0 , health - dmg)
	
	if health <= 0:
		handleDying()
		return
	else:
		state = States.Hurt
	
	aniPlayer.play('hurt')
	await aniPlayer.animation_finished
	
	state = States.Idle

func handleDying() -> void:
	state = States.Dying
	actionTimer.stop()
	dead.emit()
	aniPlayer.play('idle')

func handleWon() -> void:
	state = States.Won
	actionTimer.stop()
	aniPlayer.play('idle')

func attractExp(delta: float) -> void:
	for area: Area2D in magnetArea.get_overlapping_areas():
		if area is Exp:
			var exp:Exp = area
			var direction := exp.position.direction_to(position)
			exp.position += direction * magnetStrength * delta

func aimAt() -> Dictionary[String, Vector2]:
	var target := get_global_mouse_position()
	var direction := armNode.global_position.direction_to(target)
	return {
		'target': target,
		'direction': direction
	}

func pointWeapon() -> void:
	var aim := aimAt()
	armNode.rotation = aim['direction'].angle()
	
	# flip weapon when pointing left
	if aim['target'].x < self.global_position.x:
		armNode.scale.y = -1
		bodySprite.flip_h = true
	else:
		armNode.scale.y = 1
		bodySprite.flip_h = false

func action() -> void:
	weapon.action()
	var aim := aimAt()
	shoot.emit(aim['direction'], muzzle.global_position)

func dmgModifier() -> float:
	return randf_range(self.minDmgModifier, self.maxDmgModifier)

func collectExp(amount: int) -> void:
	expCollected += amount
	print('exp: %d', % expCollected)
