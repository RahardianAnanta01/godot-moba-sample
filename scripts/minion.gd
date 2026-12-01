extends CharacterBody2D
class_name Minion

## Lane minion. Walks toward the enemy base, stops to attack enemies in range.
## NOTE: setup() must be called before add_child(), so _ready() assigns the
## minion to the correct team group.

const SPEED := 70.0
const AGGRO_RANGE := 130.0
const ATTACK_RANGE := 26.0
const ATTACK_COOLDOWN := 0.9
const DAMAGE := 12.0

var max_hp := 90.0
var hp := 90.0
var team := "player"
var target_base: Node2D = null
var attack_timer := 0.0
var _color := Color(0.35, 0.65, 1.0)

func setup(p_team: String, p_target_base: Node2D, p_color: Color) -> void:
	team = p_team
	target_base = p_target_base
	_color = p_color

func _ready() -> void:
	if team == "player":
		add_to_group("player_team")
	else:
		add_to_group("enemy_team")

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var enemy_group := "enemy_team" if team == "player" else "player_team"
	var enemy := Combat.nearest_enemy(self, enemy_group, AGGRO_RANGE)
	if enemy != null:
		var d := global_position.distance_to(enemy.global_position)
		if d <= ATTACK_RANGE:
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				attack_timer = ATTACK_COOLDOWN
				if enemy.has_method("take_damage"):
					enemy.take_damage(DAMAGE)
		else:
			velocity = (enemy.global_position - global_position).normalized() * SPEED
	elif target_base != null and is_instance_valid(target_base):
		var to_base := target_base.global_position - global_position
		if to_base.length() < 40.0:
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				attack_timer = ATTACK_COOLDOWN
				if target_base.has_method("take_damage"):
					target_base.take_damage(DAMAGE)
		else:
			velocity = to_base.normalized() * SPEED
	else:
		velocity = Vector2.ZERO
	move_and_slide()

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
	draw_circle(Vector2.ZERO, 11.0, _color)
	draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 24, Color(0, 0, 0, 0.5), 1.5)
	var w := 28.0
	var ratio := clampf(hp / max_hp, 0.0, 1.0)
	draw_rect(Rect2(-w / 2.0, -22.0, w, 5.0), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-w / 2.0, -22.0, w * ratio, 5.0), Color(0.2, 0.9, 0.3))
