extends Node

@export var speed: float = 1.0

var player: Player
var enemy: Enemy

@export var stop_radius: float = 50.0


func _ready() -> void:
	enemy = get_parent()


func _physics_process(_delta: float) -> void:
	if GameManager.is_game_over:
		enemy.velocity = Vector2.ZERO
		enemy.anim_enemy.play("idle")
		return
	
	var player_position = GameManager.player_position
	var difference = player_position - enemy.global_position
	var distance = difference.length()
	
	# Só persegue se estiver fora do raio de segurança
	if distance > stop_radius:
		var input_vector = difference.normalized()
		enemy.velocity = input_vector * speed * 100.0
	else:
		enemy.velocity = Vector2.ZERO
		enemy.anim_enemy.play("idle")
	
	enemy.move_and_slide()
