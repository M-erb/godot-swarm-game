class_name MainUi extends CanvasLayer

signal timesUp

@export var gameDuration := 20
@export var player: Player = null

@onready var timeleftLabel: Label = $TimeleftLabel
@onready var expLabel: Label = $ExpLabel
@onready var healthLabel: Label = $HealthLabel

var secondsSinceStart := 0.0
var gameDurationSecs := gameDuration * 60

func _ready() -> void:
	player.dead.connect(handleGameOver)

func _process(delta: float) -> void:
	if gameDurationSecs >= secondsSinceStart:
		timesUp.emit()
	
	secondsSinceStart += delta
	
	timeleftLabel.text = getTimeLeftStr()
	
	if player != null:
		expLabel.text = '%d' % player.expCollected
		healthLabel.text = '%d/%d' % [player.health, player.maxHealth]

func getTimeLeftStr() -> String:
	var secondsLeft := gameDurationSecs - secondsSinceStart
	var mins:int = int(secondsLeft) / 60
	var secs:int = int(secondsLeft) % 60
	
	return '%02d:%02d' % [mins, secs]

func handleGameOver() -> void:
	print('game over!')
