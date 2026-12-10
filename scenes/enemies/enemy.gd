class_name Enemy extends CharacterBody2D

signal explode(dmg: int, pos: Vector2)
signal dropExp(reward: Exp.TYPES, pos: Vector2)

enum STATES {Walk, Hurt, Dying}
var state := STATES.Walk

@onready var aniPlayer: AnimationPlayer = $AnimationPlayer
@onready var timer: Timer = $Timer
@onready var bodySprite: Sprite2D = $BodySprite
@onready var bulletDetectArea: Area2D = $BulletDetectArea

@export var player: Player = null
@export var debug:= false
@export_category('Parameters:')
@export var speed:= 10.0
@export var maxHealth:= 50
@export var reward: Exp.TYPES = Exp.TYPES.Bronze
@export var minAttack:= 10
@export var maxAttack:= 20

var health:= 100

var dmgIndicatorRes := preload('res://scenes/ui/dmg_indicator/dmg_indicator.tscn')

func _ready() -> void:
	health = maxHealth
	timer.timeout.connect(handleWalk)
	timer.start(randf_range(0.0, 0.6))
	
	bulletDetectArea.body_entered.connect(handleBulletDetect)

func _physics_process(_delta: float) -> void:
	if player != null && state == STATES.Walk:
		handleWalk()
		var direction := position.direction_to(player.position)
		velocity = direction * speed
		
		# flip sprite when pointing left
		bodySprite.flip_h = player.global_position.x < self.global_position.x
	
	if state == STATES.Hurt:
		velocity = Vector2.ZERO
		handleHurt()
	
	if state == STATES.Dying:
		velocity = Vector2.ZERO
		queue_free()
	
	move_and_slide()

func handleWalk() -> void:
	state = STATES.Walk
	aniPlayer.play('walk')

func handleHurt() -> void:
	state = STATES.Hurt
	
	if self.health <= 0:
		handleDying()
		return
	
	aniPlayer.play('hurt')
	await aniPlayer.animation_finished
	state = STATES.Walk

func handleDying() -> void:
	state = STATES.Dying
	
	dropExp.emit(reward, global_position)

func handleBulletDetect(body: Node2D) -> void:
	if body is Bullet:
		var bullet: Bullet = body
		
		var modifier := player.dmgModifier() if player and player.dmgModifier else 1.0
		var dmgResult:int = ceil(bullet.dmg * modifier)
		applyDmg(dmgResult)
		bullet.queue_free()

func determineDmg() -> int:
	var dmg = randi_range(minAttack, maxAttack)
	return dmg

func applyDmg(amount: int) -> void:
	if (state == STATES.Dying):
		return
	
	showDmg(amount)
	
	var extraDmg := amount - self.health
	if debug: print('extraDmg: ', extraDmg)
	health -= clamp(amount, 0, maxHealth)
	
	if health <= 0:
		explode.emit(extraDmg, global_position)
	
	handleHurt()

func showDmg(dmg:int) -> void:
	var dmgIndicator: DmgIndicator = dmgIndicatorRes.instantiate()
	dmgIndicator.dmg = dmg
	add_child(dmgIndicator)
	dmgIndicator.position = Vector2(0, -10)

func getRandomSpawnPos(playerRef: Player, distance: int = 300) -> Vector2:
	var randomAngle := randf_range(0, TAU)
	return playerRef.position + Vector2.from_angle(randomAngle) * distance
