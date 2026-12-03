extends Node2D


@export var damage_amount: int = 1

@onready var hitbox: Area2D = $Hitbox


func deal_damage() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body is Enemy:
			body.take_damage(damage_amount)
