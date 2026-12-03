extends Node2D

@export var hud_panel: CanvasLayer
@export var game_over_ui_template: PackedScene

func _ready() -> void:
	GameManager.game_over.connect(trigger_game_over)

func trigger_game_over():
	# Deletar HUD
	if hud_panel:
		hud_panel.queue_free()
		hud_panel = null
	
	# Criar GameOverUI
	if game_over_ui_template:
		var game_over_ui: GameOverUI = game_over_ui_template.instantiate()
		add_child(game_over_ui)
