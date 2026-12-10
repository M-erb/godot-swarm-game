class_name BulletSpawner extends Node2D

var bulletRes := preload("res://scenes/bullet/bullet.tscn")

func handleShot(direction: Vector2, pos: Vector2) -> void:
	#print('handleShot')
	var bullet := bulletRes.instantiate()
	add_child(bullet)
	bullet.rotation = direction.angle()
	bullet.global_position = pos
