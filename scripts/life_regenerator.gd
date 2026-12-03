extends Node2D


@export var regeneration_amount: int = 10


func _ready() -> void:
	$Area2D.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.heal(regeneration_amount)
		queue_free()
