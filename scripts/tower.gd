extends StaticBody3D
class_name Tower

## Enemy tower (3D). A stone tower with a red crystal on top. Fires
## projectiles at the nearest player-team unit in range.

const ATTACK_RANGE := 8.0
const ATTACK_COOLDOWN := 1.2
const DAMAGE := 24.0
const PROJECTILE_SPEED := 14.0
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

var max_hp := 450.0
var hp := 450.0
var team := "enemy"
var attack_timer := 0.0

var _health_bar: HealthBar3D = null

func _ready() -> void:
	add_to_group("enemy_team")
	_build_model()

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
	p.global_position = global_position + Vector3(0, 3.9, 0)

func take_damage(amount: float) -> void:
	if not is_alive():
		return
	hp -= amount
	if _health_bar != null:
		_health_bar.set_ratio(hp / max_hp)
	if hp <= 0.0:
		hp = 0.0
		die()

func is_alive() -> bool:
	return hp > 0.0

func die() -> void:
	queue_free()

func _build_model() -> void:
	var stone := ModelKit.mat(Color(0.62, 0.60, 0.55), 0.05, 0.9)
	var stone_dark := ModelKit.mat(Color(0.42, 0.40, 0.36), 0.05, 0.9)
	var gold := ModelKit.mat(Color(0.85, 0.65, 0.25), 0.9, 0.3)
	var red := ModelKit.mat(Color(0.85, 0.20, 0.18), 0.1, 0.5)
	var crystal := ModelKit.mat(Color(0.9, 0.15, 0.15), 0.2, 0.25, Color(0.9, 0.1, 0.1), 1.2)
	# Wide stone base and tapered body.
	ModelKit.cyl(1.25, 1.45, 0.8, stone_dark, Vector3(0, 0.4, 0), Vector3.ZERO, 20, self)
	ModelKit.cyl(0.95, 1.15, 2.6, stone, Vector3(0, 2.1, 0), Vector3.ZERO, 20, self)
	# Gold trim rings.
	ModelKit.cyl(1.18, 1.18, 0.14, gold, Vector3(0, 1.05, 0), Vector3.ZERO, 20, self)
	ModelKit.cyl(1.02, 1.02, 0.14, gold, Vector3(0, 3.25, 0), Vector3.ZERO, 20, self)
	# Top platform and crenellations.
	ModelKit.cyl(1.15, 1.15, 0.3, stone_dark, Vector3(0, 3.55, 0), Vector3.ZERO, 20, self)
	for i in range(6):
		var a := TAU * float(i) / 6.0
		var pos := Vector3(cos(a) * 1.0, 3.85, sin(a) * 1.0)
		ModelKit.box(Vector3(0.32, 0.3, 0.32), stone, pos, Vector3.ZERO, self)
	# Red crystal spike on top.
	ModelKit.prism_crystal(0.42, 1.0, crystal, Vector3(0, 4.2, 0), self)
	# Red banner facing the lane (toward the player base, -X/+Z side).
	ModelKit.box(Vector3(0.06, 1.1, 0.7), red, Vector3(-0.95, 2.2, 0.55), Vector3.ZERO, self)
	# Health bar above.
	_health_bar = HealthBar3D.new()
	_health_bar.setup(1.6, 5.3)
	add_child(_health_bar)
