extends Node3D

@onready var sprite = $AnimatedSprite3D

var animations = [
	"ImpactBlue",
	"ImpactCyan",
	"ImpactPurple",
	"ImpactRed"
]

func _ready():
	var anim = animations[randi() % animations.size()]
	sprite.play(anim)

	# destrói automaticamente após um tempo (fallback seguro)
	await get_tree().create_timer(0.5).timeout
	queue_free()
