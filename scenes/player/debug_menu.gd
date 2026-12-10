class_name DebugMenu extends Control

@onready var player: Player = $"../.."
@onready var player_state_label: Label = $VBoxContainer/PlayerStateLabel

func _ready() -> void:
	if !player.debug:
		self.queue_free()

func _process(delta: float) -> void:
	player_state_label.text = player.States.keys()[player.state]
