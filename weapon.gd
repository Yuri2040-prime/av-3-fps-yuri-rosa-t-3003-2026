extends Node3D

@export var bullet_scene: PackedScene
@onready var muzzle = $Muzzle
@onready var timer = $Timer
@onready var shoot_sound = $AudioStreamPlayer3D  # 🔥 NOVO
var can_shoot = true

func shoot():
	if !can_shoot:
		return
	
	can_shoot = false
	
	# 🔊 SOM DO TIRO
	if !shoot_sound.playing:
		shoot_sound.stop() # 🔥 força reinício
		shoot_sound.pitch_scale = randf_range(0.9, 1.1)
		shoot_sound.play()
	
	# 💥 BALA
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_transform = muzzle.global_transform
	bullet.direction = -muzzle.global_transform.basis.z.normalized()
	
	timer.start()

func _on_timer_timeout():
	can_shoot = true

func shoot_spread():
	if !can_shoot:
		return
	
	can_shoot = false
	
	for i in 3:
		var bullet = bullet_scene.instantiate()
		get_tree().current_scene.add_child(bullet)
		
		bullet.global_transform = muzzle.global_transform
		
		# 🎯 direção base
		var dir = -muzzle.global_transform.basis.z
		
		# 🎲 spread
		dir.x += randf_range(-0.1, 0.1)
		dir.y += randf_range(-0.1, 0.1)
		
		# ✅ ESSENCIAL
		bullet.direction = dir.normalized()
	
	timer.start()
