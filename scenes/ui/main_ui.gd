class_name MainUi extends CanvasLayer

signal timesUp
signal gameOver
signal gameWon
signal resetGame

@export var timeLimit := 20
@export var player: Player = null

@onready var timeleftLabel: Label = $TimeleftLabel
@onready var expLabel: Label = $ExpLabel
@onready var healthLabel: Label = $HealthLabel
@onready var gameOverPanel: TextureRect = $GameOverPanel
@onready var gameOverBtn: Button = $GameOverPanel/GameBtn
@onready var goTimeLabel: Label = $GameOverPanel/GOtimeLabel
@onready var winPanel: TextureRect = $WinPanel
@onready var expCollectedLabel: Label = $WinPanel/ExpCollectedLabel
@onready var wonResetBtn: Button = $WinPanel/GameBtn

var secondsSinceStart := 0.0
var timeLimitSec := timeLimit * 60
enum STATES {GameOver, GameWon, Resetting, Playing, Upgrade, Paused}
var state := STATES.Playing

func _ready() -> void:
	player.dead.connect(handleGameOver)
	gameOverPanel.visible = false
	winPanel.visible = false
	gameOverBtn.pressed.connect(handleReset)
	wonResetBtn.pressed.connect(handleReset)

func _process(delta: float) -> void:
	if state == STATES.Playing:
		if timeLimitSec <= secondsSinceStart:
			timesUp.emit()
			handleGameWon()
		else:
			secondsSinceStart += delta
		
		timeleftLabel.text = getTimeLeftStr()
		
		if player != null:
			expLabel.text = '%d' % player.expCollected
			healthLabel.text = '%d/%d' % [player.health, player.maxHealth]

func getTimeLeftStr() -> String:
	var secondsLeft := timeLimitSec - secondsSinceStart
	var mins:int = int(secondsLeft / 60)
	var secs:int = int(secondsLeft) % 60
	
	return '%02d:%02d' % [mins, secs]

func handleGameOver() -> void:
	if state == STATES.Playing:
		state = STATES.GameOver
		gameOver.emit()
		gameOverPanel.visible = true
		goTimeLabel.text = 'Time Left %s' % getTimeLeftStr()
		
		create_tween().tween_property(gameOverPanel, 'position', Vector2(72, 54.5), 1.0) \
			.from(Vector2(72, 0)) \
			.set_trans(Tween.TRANS_CUBIC) \
			.set_ease(Tween.EASE_OUT)

func handleGameWon() -> void:
	if state == STATES.Playing:
		state = STATES.GameWon
		gameWon.emit()
		winPanel.visible = true
		expCollectedLabel.text = 'exp: %d' % player.expCollected

		create_tween().tween_property(winPanel, 'position', Vector2(72, 54.5), 1.0) \
			.from(Vector2(72, 0)) \
			.set_trans(Tween.TRANS_CUBIC) \
			.set_ease(Tween.EASE_OUT)

func handleReset() -> void:
	if state == STATES.GameOver or state == STATES.GameWon:
		state = STATES.Resetting
		resetGame.emit()
		gameOverPanel.visible = false
		winPanel.visible = false
