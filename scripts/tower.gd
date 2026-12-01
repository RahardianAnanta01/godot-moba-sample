extends StaticBody2D
class_name Tower

## Enemy tower. Fires projectiles at the nearest player-team unit in range.

const ATTACK_RANGE := 240.0
const ATTACK_COOLDOWN := 1.2
const DAMAGE := 24.0
const PROJECTILE_SPEED := 420.0
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

var max_hp := 450.0
var hp := 450.0
var team := "enemy"
var attack_timer := 0.0

func _ready() -> void:
	add_to_group("enemy_team")

func _process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	if attack_timer > 0.0:
		return
	var enemy := Combat.nearest_enemy(self, "player_team", ATTACK_RANGE)
	if enemy == null:
		return
	attack_timer = ATTACK_COOLDOWN
	var p := PROJECTILE_SCENE.instantiate() as Projectile
	p.setup(enemy, DAMAGE, PROJECTILE_SPEED, Color(1.0, 0.45, 0.3))
	get_tree().current_scene.add_child(p)
	p.global_position = global_position

func take_damage(amount: float) -> void:
	if not is_alive():
		return
	hp -= amount
	queue_redraw()
	if hp <= 0.0:
		hp = 0.0
		die()

func is_alive() -> bool:
	return hp > 0.0

func die() -> void:
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 30.0, Color(0.85, 0.2, 0.2))
	draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 48, Color(0.4, 0.05, 0.05), 3.0)
	draw_circle(Vector2.ZERO, 12.0, Color(0.5, 0.05, 0.05))
	var w := 64.0
	var ratio := clampf(hp / max_hp, 0.0, 1.0)
	draw_rect(Rect2(-w / 2.0, -46.0, w, 7.0), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-w / 2.0, -46.0, w * ratio, 7.0), Color(0.9, 0.2, 0.2))
