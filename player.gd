extends CharacterBody3D

# Movimento
const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY = 0.003

# Referências
@onready var health_bar = $"../CanvasLayer/HealthBar"
var health: int = 8
@onready var camera = $Camera3D
var target_fov: float = 75.0
var rotation_x = 0.0
var zoomed = false
var dead = false
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	add_to_group("Player")
# 🎯 MOUSE LOOK (ESSENCIAL)
func _input(event):
	# 🎯 Mouse look (mantém o seu)
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		rotation_x -= event.relative.y * MOUSE_SENSITIVITY
		rotation_x = clamp(rotation_x, deg_to_rad(-80), deg_to_rad(80))
		camera.rotation.x = rotation_x
	
	# 🔫 TIRO NORMAL
	if event.is_action_pressed("shoot"):
		$Camera3D/WeaponHolder/Weapon.shoot()
	
	# 🔫🔫🔫 TIRO TRIPLO
	if event.is_action_pressed("alt_shoot"):
		$Camera3D/WeaponHolder/Weapon.shoot_spread()
	
	# 🔍 ZOOM (AGORA CORRETO)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			target_fov = 40.0
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			target_fov = 75.0

# 🔍 FUNÇÃO DE ZOOM (FORA DO _input!)
func toggle_zoom():
	if zoomed:
		camera.fov = 75
	else:
		camera.fov = 40
	
	zoomed = !zoomed
# 🎮 MOVIMENTO
func _physics_process(delta):
	# Gravidade
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Pulo
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movimento WASD
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

# 🔫 TIRO (PLATINA READY)
func _process(delta):
	# tiro contínuo
	if Input.is_action_pressed("shoot"):
		$Camera3D/WeaponHolder/Weapon.shoot()
	
	# 🎥 zoom suave
	camera.fov = lerp(camera.fov, target_fov, 10 * delta)

func take_damage(amount):
	if dead:
		return
	
	health -= amount
	health_bar.value = health
	
	if health <= 0:
		die()

func die():
	if dead:
		return
	
	dead = true
	print("VOCÊ MORREU")
	call_deferred("_reload_scene")

func _reload_scene():
	get_tree().reload_current_scene()
