extends CharacterBody3D
class_name Minion

## Lane minion (3D). Walks toward the enemy base, stops to attack enemies
## in range. Small but built like a real unit: body, head, spear.
## NOTE: setup() must be called before add_child(), so _ready() assigns the
## minion to the correct team group.

const SPEED := 2.2
const AGGRO_RANGE := 4.5
const ATTACK_RANGE := 1.0
const ATTACK_COOLDOWN := 0.9
const DAMAGE := 12.0
const GRAVITY := 20.0

var max_hp := 90.0
var hp := 90.0
var team := "player"
var target_base: Node3D = null
var attack_timer := 0.0
var _color := Color(0.35, 0.65, 1.0)

var _model: Node3D = null
var _health_bar: HealthBar3D = null

func setup(p_team: String, p_target_base: Node3D, p_color: Color) -> void:
	team = p_team
	target_base = p_target_base
	_color = p_color

func _ready() -> void:
	if team == "player":
		add_to_group("player_team")
	else:
		add_to_group("enemy_team")
	_build_model()

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var enemy_group := "enemy_team" if team == "player" else "player_team"
	var enemy := Combat.nearest_enemy(self, enemy_group, AGGRO_RANGE)
	var dir := Vector3.ZERO
	if enemy != null:
		var to_enemy := (enemy as Node3D).global_position - global_position
		to_enemy.y = 0.0
		var d := to_enemy.length()
		if d <= ATTACK_RANGE:
			if attack_timer <= 0.0:
				attack_timer = ATTACK_COOLDOWN
				if enemy.has_method("take_damage"):
					enemy.take_damage(DAMAGE)
		else:
			dir = to_enemy.normalized()
	elif target_base != null and is_instance_valid(target_base):
		var to_base := target_base.global_position - global_position
		to_base.y = 0.0
		if to_base.length() < 2.2:
			if attack_timer <= 0.0:
				attack_timer = ATTACK_COOLDOWN
				if target_base.has_method("take_damage"):
					target_base.take_damage(DAMAGE)
		else:
			dir = to_base.normalized()
	if dir != Vector3.ZERO:
		velocity.x = dir.x * SPEED
		velocity.z = dir.z * SPEED
		_face_direction(dir)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()

func _face_direction(dir: Vector3) -> void:
	if _model == null:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	_model.rotation.y = lerp_angle(_model.rotation.y, target_yaw, 0.3)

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
	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)
	var m := _model
	var body_mat := ModelKit.mat(_color, 0.1, 0.8)
	var dark := ModelKit.mat(Color(0.25, 0.22, 0.20), 0.1, 0.9)
	var steel := ModelKit.mat(Color(0.70, 0.72, 0.76), 0.7, 0.4)
	var wood := ModelKit.mat(Color(0.45, 0.30, 0.15), 0.0, 0.9)
	# Body (small capsule), head, and a spear held forward.
	ModelKit.capsule(0.22, 0.75, body_mat, Vector3(0, 0.45, 0), m)
	ModelKit.sph(0.16, body_mat, Vector3(0, 0.92, 0), Vector3.ONE, m)
	ModelKit.sph(0.17, dark, Vector3(0, 0.98, 0), Vector3(1, 0.6, 1), m)
	# Spear: shaft + steel tip, angled forward (-Z).
	ModelKit.cyl(0.03, 0.03, 1.1, wood, Vector3(0.28, 0.55, -0.15), Vector3(-0.5, 0, 0), 8, m)
	ModelKit.cone(0.06, 0.22, steel, Vector3(0.28, 1.05, -0.42), Vector3(-0.5, 0, 0), m)
	# Tiny health bar.
	_health_bar = HealthBar3D.new()
	_health_bar.setup(0.6, 1.25)
	add_child(_health_bar)
