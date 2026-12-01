extends Node3D
class_name Projectile

## Simple homing projectile (3D). A glowing sphere that flies toward its
## target and deals damage on arrival. Frees itself when the target dies
## or becomes invalid.

var target: Node3D = null
var damage := 10.0
var speed := 15.0
var color := Color(1.0, 1.0, 1.0)

func setup(p_target: Node3D, p_damage: float, p_speed: float, p_color: Color) -> void:
	target = p_target
	damage = p_damage
	speed = p_speed
	color = p_color
	_build_model()

func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		queue_free()
		return
	if target.has_method("is_alive") and not target.is_alive():
		queue_free()
		return
	var aim := (target as Node3D).global_position + Vector3(0, 1.0, 0)
	var to_target := aim - global_position
	var dist := to_target.length()
	if dist < 0.7:
		if target.has_method("take_damage"):
			target.take_damage(damage)
		queue_free()
		return
	global_position += to_target.normalized() * speed * delta

func _build_model() -> void:
	var glow := ModelKit.mat(color, 0.0, 0.3, color, 1.6)
	ModelKit.sph(0.16, glow, Vector3.ZERO, Vector3.ONE, self)
	ModelKit.sph(0.09, ModelKit.mat(Color(1, 1, 1), 0.0, 0.2, Color(1, 1, 1), 2.0), Vector3.ZERO, Vector3.ONE, self)
