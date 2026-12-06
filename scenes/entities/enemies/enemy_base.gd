class_name Enemy
extends CharacterBody2D

@export_category("Life")
@export var death_prefab: PackedScene
@export var health: int = 10

@export_category("Drops")
@export var drop_chance: float = 0.1
@export var drop_items: Array[PackedScene]
@export var drop_chances: Array[float]

@onready var anim_enemy: AnimatedSprite2D = $AnimatedSprite2D
@onready var floating_damage_marker: Marker2D = $FloatingDamageMarker
@onready var hitbox: Area2D = %Hitbox

var damage: int = 1

var floating_damage_prefab: PackedScene

var hitbox_cooldown: float = 0.0

func _process(_delta: float) -> void:
	floating_damage_prefab = preload("res://scenes/UI/floating_damage.tscn")
	update_animations()
	deal_damage(_delta)


func deal_damage(_delta):
	# Temporizador
	hitbox_cooldown -= _delta
	if hitbox_cooldown > 0: return
	
	# Frequência (2x por segundo)
	hitbox_cooldown = 0.5
	
	# Hitbox
	for body in hitbox.get_overlapping_bodies():
		print(body)
		if body is Player:
			print("Player detectado")
			body.take_damage(damage)
			body.flash_damage()


func update_hurtbox_detection(delta: float) -> void:
	# Temporizador
	hitbox_cooldown -= delta
	#print(hitbox_cooldown)
	if hitbox_cooldown > 0: return
	
	# Frequência (2x por segundo)
	hitbox_cooldown = 0.5
	
	# Hurtbox
	for body in hitbox.get_overlapping_bodies():
		if body is Player:
			take_damage(body.damage)


func take_damage(amount: int) -> void:
	health -= amount
	
	if floating_damage_prefab:
		var floating_damage = floating_damage_prefab.instantiate()
		floating_damage.global_position = floating_damage_marker.global_position
		floating_damage.value = amount
		get_parent().add_child(floating_damage)
	
	modulate = Color.RED
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_QUINT)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
	
	# Processar morte
	if health <= 0:
		die()


func die() -> void:
	if death_prefab:
		var death_object = death_prefab.instantiate()
		death_object.global_position = global_position
		get_parent().add_child(death_object)
	
	# Drop
	if randf() <= drop_chance:
		drop_item()
	
	# Incrementar contador
	GameManager.mosters_defeated_counter += 1
	
	# Deletar node
	queue_free()


func drop_item() -> void:
	var drop = get_random_drop_item().instantiate()
	drop.global_position = global_position
	get_parent().add_child(drop)


func get_random_drop_item() -> PackedScene:
	print("Entrando na função")
	if drop_items.size() == 1:
		return drop_items[0]
	# Calcular chance máxima
	var max_chance: float = 0.0
	for drop_chance in drop_chances:
		max_chance += drop_chance
	
	# Jogar dado
	var random_value = randf() * max_chance
	
	# Girar roleta
	var needle: float = 0.0
	for i in drop_items.size():
		var drop_item = drop_items[i]
		var drop_chance = drop_chances[i] if i < drop_chances.size() else 1
		if random_value <= drop_chance + needle:
			return drop_item
		needle += drop_chance
	
	return drop_items[0]

func update_animations() -> void:
	
	if velocity.length() < 30.0:
		anim_enemy.play("idle")
	elif velocity.x != 0:
		# Simplificação do flip: se velocity.x for negativo, flip_h vira true
		anim_enemy.flip_h = velocity.x < 0
		anim_enemy.play("run")
	elif velocity.y != 0:
		anim_enemy.play("run")
