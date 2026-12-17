class_name World extends Node2D

@export var bulletSpawner: BulletSpawner
@export var enemySpawner: EnemySpawner
@export var player: Player
@export var enemyTimer: Timer

@onready var mainUi: MainUi = $UI
@onready var playerSpawnPoint: Node2D = $playerSpawnPoint

var playerRes := preload('res://scenes/player/player.tscn')
var mainUI := preload('res://scenes/ui/main_ui.tscn')
var isGameOver := false

func _ready() -> void:
	genGameAssets()

func spawnBatch() -> void:
	if !isGameOver:
		enemySpawner.spawnEnemys(20)

func winGame() -> void:
	print('you won!')
	isGameOver = true
	enemySpawner.killAll()
	if player:
		print('found player, set them to Won state')
		player.state = player.States.Won
		player.handleWon()

func handleGameOver() -> void:
	print('world game over')
	isGameOver = true

func handleResetGame() -> void:
	enemySpawner.clearWorld()
	isGameOver = false
	
	print('free player and ui')

	if mainUi and !mainUi.is_queued_for_deletion():
		mainUi.queue_free()
	
	if player and !player.is_queued_for_deletion():
		player.queue_free()
	
	genGameAssets.call_deferred()

func genGameAssets() -> void:
	player = playerRes.instantiate()
	mainUi = mainUI.instantiate()
	mainUi.player = player
	add_child(player)
	add_child(mainUi)
	player.global_position = playerSpawnPoint.global_position
	enemySpawner.player = player
	
	# connect signals
	player.shoot.connect(bulletSpawner.handleShot)
	enemySpawner.spawnEnemys(20, 200)
	enemyTimer.timeout.connect(spawnBatch)
	mainUi.timesUp.connect(winGame)
	mainUi.gameOver.connect(handleGameOver)
	mainUi.resetGame.connect(handleResetGame)
