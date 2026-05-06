extends Area3D

@export var speed = 40
@export var damage = 1

var direction = Vector3.ZERO

func _physics_process(delta):
	global_position += direction * speed * delta

func _on_body_entered(body):
	# 🧟 INIMIGO
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
		return
	
	# 🔥 RAYCAST
	var space = get_world_3d().direct_space_state
	
	var from = global_position
	var to = global_position + (direction.normalized() * 2)
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	
	var result = space.intersect_ray(query)
	
	if result:
		var pos = result.position
		var normal = result.normal
		
		# 🧱 DECAL
		var hole = preload("res://decal.tscn").instantiate()
		get_tree().current_scene.add_child(hole)
		
		hole.global_position = pos + normal * 0.05
		
		# 🔥 CORREÇÃO DO LOOK_AT (evita bug de rotação)
		var up = Vector3.UP
		if abs(normal.dot(up)) > 0.99:
			up = Vector3.FORWARD
		
		hole.look_at(pos + normal, up)
		
		# 🔄 rotação aleatória (fica mais realista)
		hole.rotate_object_local(Vector3(0, 0, 1), randf() * TAU)
		
		# 💥 IMPACTO
		var impact = preload("res://impact.tscn").instantiate()
		get_tree().current_scene.add_child(impact)
		impact.global_position = pos
	
	queue_free()

func _on_timer_timeout():
	queue_free()
