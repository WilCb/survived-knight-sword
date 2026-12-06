class_name Player
extends CharacterBody2D


@export_category("Ritual")
@export var ritual_damage: int = 1
@export var ritual_interval: float = 30
@export var ritual_scene: PackedScene

@export_category("Life")
@export var max_health: int = 100
@export var death_prefab: PackedScene

@export_category("Movement")
@export var speed: float = 3.0
@export var acceleration: float = 15

@export_category("Sword")
@export var sword_damage: int = 2

@onready var sprite: Sprite2D = $Sprite
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var hitbox: Area2D = $Hitbox
@onready var hurtbox: Area2D = $Hurtbox
@onready var health_progress_bar = $HealthProgressBar

# Atributos
var health: int

# Estado do jogador
var is_attacking: bool = false
var attack_cooldown: float = 0.0
var hurtbox_cooldown: float = 0.0
var ritual_cooldown: float = 0.0

signal meat_collected( value: int )

func _ready() -> void:
	health = max_health
	GameManager.player = self
	meat_collected.connect(
		func( value: int ): GameManager.meat_counter += 1
	)
	
	print("Vida: ", health, "/", max_health)

func _process(delta: float) -> void:
	if health >= 0:
		GameManager.player_position = global_position
	
	update_cooldowns(delta)
	update_animations()
	
	# Processar dano
	update_hurtbox_detection(delta)
	
	# Processar ritual
	update_ritual_cooldwon(delta)
	
	# Atualizar barra de progresso
	health_progress_bar.max_value = max_health
	health_progress_bar.value = health
	


func _physics_process(delta):
	handle_movement(delta)
	move_and_slide()


# Captura de inputs de ação de forma orientada a eventos
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		perform_attack()


func handle_movement(delta: float) -> void:
	# Bloqueia o movimento e zera a velocidade enquanto ataca
	if is_attacking:
		velocity = Vector2.ZERO
		return
	
	var input_direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity = input_direction * speed * 100.0
	
	# Interpolação baseada no delta para manter consistência independente do FPS
	velocity = velocity.lerp(target_velocity, acceleration * delta)


## Aplica [member sword_damage] aos inimigos dentro da área de ataque ([member hitbox])
## que estejam dentro do cone frontal do personagem.
func deal_damage() -> void:
	var attack_direction := Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	
	for body in hitbox.get_overlapping_bodies():
		if body is Enemy:
			var direction_to_enemy := global_position.direction_to(body.global_position)
			var dot_product := direction_to_enemy.dot(attack_direction)
			
			# 0.3 equivale a um cone de ~72.5° para cada lado (evita acertar inimigos às costas)
			if dot_product >= 0.3:
				body.take_damage(sword_damage)


func update_hurtbox_detection(delta: float) -> void:
	# Temporizador
	hurtbox_cooldown -= delta
	#print(hurtbox_cooldown)
	if hurtbox_cooldown > 0: return
	
	# Frequência (2x por segundo)
	hurtbox_cooldown = 0.5
	
	# Hurtbox
	for body in hurtbox.get_overlapping_bodies():
		if body is Enemy:
			take_damage(body.damage)


func update_ritual_cooldwon(delta) -> void:
	ritual_cooldown -= delta
	if ritual_cooldown > 0: return
	ritual_cooldown = ritual_interval
	
	# Criar ritual
	var ritual = ritual_scene.instantiate()
	ritual.damage_amount = ritual_damage
	add_child(ritual)
	

func take_damage(amount: int) -> void:
	health -= amount
	
	if health <= 0:
		health = 0 # Evita exibir HP negativo na UI, se houver
		die()
		return
	
	sprite.self_modulate = Color.RED
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(sprite, "self_modulate", Color.WHITE, 0.3)


func die() -> void:
	GameManager.end_game()
	
	if death_prefab:
		var death_object = death_prefab.instantiate()
		death_object.global_position = global_position
		get_parent().add_child(death_object)
	queue_free()


func perform_attack() -> void:
	if is_attacking:
		return
	
	is_attacking = true
	
	# Configurar temporizador
	attack_cooldown = 0.6
	anim_player.play("attack_side_1")


func update_cooldowns(delta: float) -> void:
	if is_attacking:
		attack_cooldown -= delta
		if attack_cooldown <= 0.0:
			is_attacking = false


func update_animations() -> void:
	if is_attacking:
		return
	
	if velocity.length() < 30.0:
		anim_player.play("idle")
	elif velocity.x != 0:
		# Simplificação do flip: se velocity.x for negativo, flip_h vira true
		sprite.flip_h = velocity.x < 0
		anim_player.play("run")
	elif velocity.y != 0:
		anim_player.play("run")


func heal(amount: int) -> int:
	meat_collected.emit(amount)
	
	health += amount
	if health > max_health:
		health = max_health
		
	print("Recebeu cura: ", amount, ", vida atual: ", health, "/", max_health)
	return health
