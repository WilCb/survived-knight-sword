class_name MobSpawner
extends Node2D

@export var creatures: Array[PackedScene]

@onready var path_follow_2d: PathFollow2D = %PathFollow2D

var cooldown: float = 0.0
var mob_per_minute: float = 60.0

func _process(delta: float) -> void:
	if GameManager.is_game_over: return
	
	# Temporizador (cooldown)
	cooldown -= delta
	if cooldown > 0: return
	
	# Frequência: Monstros por minuto
	var inteval = 60.0 / mob_per_minute
	cooldown = inteval
	
	# Chegar se o ponto é válido
	var point: Vector2 = get_point()
	var max_results: int = 1
	var world_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = point
	var result = world_state.intersect_point(parameters, max_results)
	if not result.is_empty(): return
	
	# Instanciar uma criatura aleatória
	var index = randi_range(0, creatures.size() - 1)
	var creature_scene = creatures[index]
	var creature = creature_scene.instantiate()
	creature.global_position = point
	get_parent().add_child(creature)


func get_point() -> Vector2:
	path_follow_2d.progress_ratio = randf()
	
	return path_follow_2d.global_position
