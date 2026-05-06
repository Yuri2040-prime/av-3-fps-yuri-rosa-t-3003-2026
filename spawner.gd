extends Node3D

@export var enemy_scene: PackedScene
@export var max_enemies := 5

@onready var enemies_node = $"../World/Enemies"
@onready var ground = $"../World/StaticObjects/Ground"

var arena_size: float
var spawn_margin := 3.0

func is_position_free(pos):
	for e in enemies_node.get_children():
		if pos.distance_to(e.global_position) < 4:
			return false
	return true

func _ready():
	arena_size = ground.size.x / 2
	
	for i in range(3): # spawn inicial
		spawn_enemy()

func spawn_enemy():
	print("Tentando spawnar...")
	
	var alive = enemies_node.get_child_count()
	print("Inimigos vivos:", alive)
	
	if alive >= max_enemies:
		print("Limite atingido")
		return
	
	var player = get_tree().get_first_node_in_group("Player")
	
	var pos = Vector3.ZERO
	var tentativas = 0

	# 🔥 LOOP CORRETO
	while tentativas < 50:
		var side = randi() % 4
		
		match side:
			0:
				pos.x = randf_range(-arena_size + spawn_margin, arena_size - spawn_margin)
				pos.z = -arena_size + spawn_margin
			
			1:
				pos.x = randf_range(-arena_size + spawn_margin, arena_size - spawn_margin)
				pos.z = arena_size - spawn_margin
			
			2:
				pos.x = -arena_size + spawn_margin
				pos.z = randf_range(-arena_size + spawn_margin, arena_size - spawn_margin)
			
			3:
				pos.x = arena_size - spawn_margin
				pos.z = randf_range(-arena_size + spawn_margin, arena_size - spawn_margin)
		
		pos.y = 1
		
		var longe_do_player = player == null or pos.distance_to(player.global_position) > 10
		var longe_dos_inimigos = is_position_free(pos)
		
		if longe_do_player and longe_dos_inimigos:
			break
		
		tentativas += 1

	# ⚠️ fallback (fora do loop!)
	if tentativas >= 50:
		print("⚠️ fallback usado")
		pos.x = randf_range(-arena_size + 5, arena_size - 5)
		pos.z = randf_range(-arena_size + 5, arena_size - 5)
		pos.y = 1
	
	# ✅ cria inimigo
	var enemy = enemy_scene.instantiate()
	enemies_node.add_child(enemy)
	enemy.global_position = pos

	# 🔍 DEBUG AQUI
	print("Player:", player.global_position)
	print("Enemy:", pos)

	print("Spawnado em:", pos)

func _on_timer_timeout() -> void:
	print("TIMER DISPAROU")
	print("Filhos em Enemies:", enemies_node.get_child_count())
	spawn_enemy()
