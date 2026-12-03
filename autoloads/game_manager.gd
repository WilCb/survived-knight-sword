extends Node

signal game_over

var player : Player
var player_position : Vector2
var is_game_over : bool = false

var time_elapsed: float = 0.0
var time_elapsed_string: String
var meat_counter: int = 0
var mosters_defeated_counter : int = 0


func _process(delta: float) -> void:
	time_elapsed += delta
	
	# Transformando em segundos
	var time_elapsed_in_seconds: int = floori(time_elapsed)
	
	# Pegar somente os minutos
	var minutes: int = time_elapsed_in_seconds / 60
	
	# Pegar somente os segundos
	var seconds: int = time_elapsed_in_seconds % 60
	
	
	time_elapsed_string = "%02d:%02d" % [minutes, seconds]


func end_game():
	if is_game_over: return
	is_game_over = true
	game_over.emit()

func reset():
	player = null
	player_position = Vector2.ZERO
	is_game_over = false
	
	time_elapsed = 0.0
	time_elapsed_string = "00:00"
	meat_counter = 0
	mosters_defeated_counter = 0
	
	for connection in game_over.get_connections():
		game_over.disconnect(connection.callable)
