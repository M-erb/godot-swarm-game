class_name EnemySpawner extends Node2D

var enemyRes := preload('res://scenes/enemies/enemy.tscn')
var explosionRes := preload('res://scenes/effects/explosion/explosion.tscn')
var expRes := preload('res://scenes/enemies/exp/experience.tscn')
var expIndicatorRes := preload('res://scenes/ui/exp_indicator.tscn')

# spawn arrays
var enemies:Array[Enemy] = []
var expList:Array[Exp] = []

@export var player: Player = null

func spawnEnemys(amount: int, distance:int = 300) -> void:
	for i in amount:
		var enemy:Enemy = enemyRes.instantiate()
		enemy.player = player
		add_child(enemy)
		enemy.global_position = enemy.getRandomSpawnPos(player, distance)
		enemy.reward = Exp.TYPES.values().pick_random()
		
		enemies.append(enemy)
		
		enemy.explode.connect(spawnExplosion)
		enemy.dropExp.connect(spawnExp)

func spawnExplosion(dmg: int, pos: Vector2) -> void:
	var explosion:Explosion = explosionRes.instantiate()
	add_child.call_deferred(explosion)

	var modifiedDmg:int = ceil(player.splashDmgModifier * dmg)
	explosion.dmg = modifiedDmg
	explosion.global_position = pos

func spawnExp(reward: Exp.TYPES, pos: Vector2) -> void:
	var expDrop:Exp = expRes.instantiate()
	add_child.call_deferred(expDrop)

	expList.append(expDrop)
	
	expDrop.type = reward
	expDrop.global_position = pos
	expDrop.indicator.connect(spawnExpIndicator)

func spawnExpIndicator(amt: int, pos: Vector2) -> void:
	var expIndicator:ExpIndicator = expIndicatorRes.instantiate()
	add_child.call_deferred(expIndicator)
	
	expIndicator.amt = amt
	expIndicator.global_position = pos

func killAll() -> void:
	for i in enemies:
		if i and !i.is_queued_for_deletion():
			i.applyDmg(i.health + 5)

func clearWorld() -> void:
	for i in enemies:
		if i and !i.is_queued_for_deletion():
			i.queue_free()
	
	enemies.clear()

	for i in expList:
		if i and !i.is_queued_for_deletion():
			i.queue_free()
	
	expList.clear()
