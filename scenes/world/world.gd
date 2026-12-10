class_name World extends Node2D

@export var bulletSpawner: BulletSpawner
@export var enemySpawner: EnemySpawner
@export var player: Player
@export var enemyTimer: Timer

@onready var mainUi: MainUi = $UI

func _ready() -> void:
	# gen bullets
	player.shoot.connect(bulletSpawner.handleShot)
	
	# first wave
	enemySpawner.spawnEnemys(20, 200)
	
	# get more waves
	enemyTimer.timeout.connect(spawnBatch)
	
	mainUi.timesUp.connect(winGame)

func spawnBatch() -> void:
	enemySpawner.spawnEnemys(20)

func winGame() -> void:
	print('you won!')
