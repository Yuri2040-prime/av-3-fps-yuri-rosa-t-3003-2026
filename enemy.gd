extends CharacterBody3D

@export var speed: float = 3.0
@export var attack_distance: float = 1.5
@export var damage: int = 1

var health = 5
var dead = false
@onready var mesh = $CSGBox3D

var can_attack = true

var player

func _ready():
	add_to_group("Enemy")
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("Player")
	print("Player encontrado:", player)

func _physics_process(delta):
	# 🔒 NÃO EXECUTA SE MORREU OU NÃO ESTÁ NA CENA
	if dead or !is_inside_tree():
		return
	
	if player == null:
		return
	
	# 🌍 gravidade
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var direction = (player.global_position - global_position)
	var distance = direction.length()
	direction = direction.normalized()
	
	# 🧟 movimento
	if distance > attack_distance:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0
		velocity.z = 0
		attack()
	
	# 🧷 proteção TOTAL antes de mover
	if dead:
		return

	if !is_inside_tree():
		return

	move_and_slide()

# 💥 ATAQUE
func attack():
	if !can_attack:
		return
	
	if !is_inside_tree():
		return
	
	can_attack = false
	
	if player and player.has_method("take_damage"):
		player.take_damage(damage)
	
	# 🔒 proteção contra erro
	if is_inside_tree():
		$Timer.start()

# 🔴 DANO
func take_damage(amount):
	health -= amount
	
	var mat: StandardMaterial3D = mesh.material
	if mat == null:
		mat = StandardMaterial3D.new()
		mesh.material = mat
	
	mat.albedo_color = Color(1, 0, 0)
	
	# efeito simples sem await
	await get_tree().process_frame
	await get_tree().process_frame
	
	mat.albedo_color = Color(1, 1, 1)
	
	if health <= 0:
		die()

func die():
	if dead:
		return
	
	dead = true # 🔥 PARA TUDO
	
	remove_from_group("Enemy")
	velocity = Vector3.ZERO
	
	# desativa colisão (evita bugs físicos)
	$CollisionShape3D.disabled = true
	
	await get_tree().process_frame
	
	queue_free()

func _on_timer_timeout():
	if dead:
		return
	
	can_attack = true
