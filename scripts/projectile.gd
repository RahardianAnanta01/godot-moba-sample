extends Node2D
class_name Projectile

## Simple homing projectile. Moves toward its target and deals damage on
## arrival. Frees itself when the target dies or becomes invalid.

var target: Node2D = null
var damage := 10.0
var speed := 500.0
var color := Color(1.0, 1.0, 1.0)

func setup(p_target: Node2D, p_damage: float, p_speed: float, p_color: Color) -> void:
	target = p_target
	damage = p_damage
	speed = p_speed
	color = p_color

func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		queue_free()
		return
	if target.has_method("is_alive") and not target.is_alive():
		queue_free()
		return
	var to_target := target.global_position - global_position
	var dist := to_target.length()
	if dist < 14.0:
		if target.has_method("take_damage"):
			target.take_damage(damage)
		queue_free()
		return
	global_position += to_target.normalized() * speed * delta

func _draw() -> void:
	draw_circle(Vector2.ZERO, 6.0, color)
	draw_arc(Vector2.ZERO, 6.0, 0.0, TAU, 16, Color(0, 0, 0, 0.4), 1.5)
