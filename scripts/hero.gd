extends CharacterBody3D
class_name Hero

## Player-controlled hero (3D). WASD / arrow keys to move, left-click to
## move. Auto-attacks the nearest enemy in range when idle. Respawns at the
## player base 3 seconds after dying.
##
## The model is a layered knight built from primitives: helm with visor and
## plume, pauldrons, chest plate with emblem, tabard, shield, sword, cape.

const SPEED := 7.0
const ATTACK_RANGE := 6.0
const ATTACK_COOLDOWN := 0.55
const DAMAGE := 30.0
const PROJECTILE_SPEED := 16.0
const RESPAWN_TIME := 3.0
const GRAVITY := 20.0
const SPAWN_POS := Vector3(-20, 0, 11)
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

var max_hp := 320.0
var hp := 320.0
var team := "player"
var move_target := Vector3.ZERO
var has_move_target := false
var attack_timer := 0.0
var dead := false
# Demo / autoplay mode (for recording a gameplay preview): when true, the
# hero walks toward demo_target on its own and auto-attacks when close.
var demo := false
var demo_target := Vector3.ZERO

var _model: Node3D = null
var _health_bar: HealthBar3D = null

func _ready() -> void:
	add_to_group("player_team")
	_build_model()

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var dir := Vector3.ZERO
	if demo and not dead:
		var to_demo := demo_target - global_position
		to_demo.y = 0.0
		if to_demo.length() > 5.0:
			dir = to_demo.normalized()
		# Close enough: stay still so auto-attack fires.
	else:
		dir = _input_direction()
	var moving := false
	if dir != Vector3.ZERO:
		has_move_target = false
		velocity.x = dir.x * SPEED
		velocity.z = dir.z * SPEED
		moving = true
		_face_direction(dir)
	elif has_move_target:
		var to_target := move_target - global_position
		to_target.y = 0.0
		if to_target.length() < 0.25:
			has_move_target = false
			velocity.x = 0.0
			velocity.z = 0.0
		else:
			var d := to_target.normalized()
			velocity.x = d.x * SPEED
			velocity.z = d.z * SPEED
			moving = true
			_face_direction(d)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
	if not moving:
		_try_attack()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var cam := get_viewport().get_camera_3d()
			if cam == null:
				return
			var from := cam.project_ray_origin(mb.position)
			var ray_dir := cam.project_ray_normal(mb.position)
			if absf(ray_dir.y) < 0.0001:
				return
			var t := -from.y / ray_dir.y
			if t <= 0.0:
				return
			move_target = from + ray_dir * t
			move_target.y = 0.0
			has_move_target = true

func _input_direction() -> Vector3:
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.z += 1.0
	return dir.normalized()

func _face_direction(dir: Vector3) -> void:
	if _model == null:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	_model.rotation.y = lerp_angle(_model.rotation.y, target_yaw, 0.35)

func _try_attack() -> void:
	if attack_timer > 0.0:
		return
	var enemy := Combat.nearest_enemy(self, "enemy_team", ATTACK_RANGE)
	if enemy == null:
		return
	attack_timer = ATTACK_COOLDOWN
	# Face the target while attacking.
	var to_enemy := (enemy as Node3D).global_position - global_position
	to_enemy.y = 0.0
	if to_enemy.length() > 0.01:
		_face_direction(to_enemy.normalized())
	var p := PROJECTILE_SCENE.instantiate() as Projectile
	p.setup(enemy, DAMAGE, PROJECTILE_SPEED, Color(0.4, 0.8, 1.0))
	get_tree().current_scene.add_child(p)
	p.global_position = global_position + Vector3(0, 1.3, 0)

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
	return hp > 0.0 and not dead

func die() -> void:
	if dead:
		return
	dead = true
	visible = false
	set_physics_process(false)
	$CollisionShape3D.set_deferred("disabled", true)
	get_tree().create_timer(RESPAWN_TIME).timeout.connect(_respawn)

func _respawn() -> void:
	hp = max_hp
	dead = false
	visible = true
	set_physics_process(true)
	$CollisionShape3D.set_deferred("disabled", false)
	global_position = SPAWN_POS
	has_move_target = false
	if _health_bar != null:
		_health_bar.set_ratio(1.0)

func _build_model() -> void:
	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)
	var m := _model
	# Materials.
	var steel := ModelKit.mat(Color(0.72, 0.75, 0.80), 0.85, 0.35)
	var steel_dark := ModelKit.mat(Color(0.45, 0.48, 0.55), 0.8, 0.45)
	var gold := ModelKit.mat(Color(0.85, 0.65, 0.25), 0.9, 0.3)
	var blue_cloth := ModelKit.mat(Color(0.15, 0.35, 0.85), 0.0, 0.9)
	var leather := ModelKit.mat(Color(0.25, 0.18, 0.12), 0.0, 0.9)
	var skin := ModelKit.mat(Color(0.95, 0.75, 0.60), 0.0, 0.6)
	var red := ModelKit.mat(Color(0.72, 0.15, 0.15), 0.0, 0.7)
	var cape_blue := ModelKit.mat(Color(0.12, 0.20, 0.55), 0.0, 0.85)
	var dark := ModelKit.mat(Color(0.08, 0.08, 0.10), 0.2, 0.6)
	var blade := ModelKit.mat(Color(0.92, 0.94, 0.96), 0.9, 0.15, Color(0.35, 0.45, 0.55), 0.5)
	var ring := ModelKit.transparent_mat(Color(0.25, 0.55, 1.0), 0.45)
	# Team ring on the ground.
	ModelKit.cyl(0.55, 0.55, 0.04, ring, Vector3(0, 0.03, 0), Vector3.ZERO, 32, m)
	# Boots.
	ModelKit.box(Vector3(0.22, 0.12, 0.34), steel_dark, Vector3(-0.14, 0.06, 0.02), Vector3.ZERO, m)
	ModelKit.box(Vector3(0.22, 0.12, 0.34), steel_dark, Vector3(0.14, 0.06, 0.02), Vector3.ZERO, m)
	# Greaves (legs) and cuisses (thigh plates).
	ModelKit.cyl(0.11, 0.11, 0.55, steel, Vector3(-0.14, 0.42, 0), Vector3.ZERO, 12, m)
	ModelKit.cyl(0.11, 0.11, 0.55, steel, Vector3(0.14, 0.42, 0), Vector3.ZERO, 12, m)
	ModelKit.cyl(0.13, 0.13, 0.22, steel_dark, Vector3(-0.14, 0.68, 0), Vector3.ZERO, 12, m)
	ModelKit.cyl(0.13, 0.13, 0.22, steel_dark, Vector3(0.14, 0.68, 0), Vector3.ZERO, 12, m)
	# Knee pads.
	ModelKit.sph(0.09, gold, Vector3(-0.14, 0.72, -0.06), Vector3.ONE, m)
	ModelKit.sph(0.09, gold, Vector3(0.14, 0.72, -0.06), Vector3.ONE, m)
	# Torso: chest plate + emblem + tabard + belt.
	ModelKit.cyl(0.30, 0.26, 0.55, steel, Vector3(0, 1.05, 0), Vector3.ZERO, 16, m)
	ModelKit.cyl(0.32, 0.30, 0.34, steel, Vector3(0, 1.14, 0), Vector3.ZERO, 16, m)
	ModelKit.box(Vector3(0.13, 0.13, 0.03), gold, Vector3(0, 1.16, -0.315), Vector3(0, 0, PI / 4.0), m)
	ModelKit.box(Vector3(0.36, 0.50, 0.05), blue_cloth, Vector3(0, 1.02, -0.30), Vector3.ZERO, m)
	ModelKit.cyl(0.31, 0.31, 0.09, leather, Vector3(0, 0.78, 0), Vector3.ZERO, 16, m)
	ModelKit.box(Vector3(0.12, 0.07, 0.04), gold, Vector3(0, 0.78, -0.31), Vector3.ZERO, m)
	# Gorget (neck).
	ModelKit.cyl(0.16, 0.16, 0.12, steel_dark, Vector3(0, 1.42, 0), Vector3.ZERO, 12, m)
	# Pauldrons + caps.
	ModelKit.sph(0.20, steel, Vector3(-0.38, 1.32, 0), Vector3(1, 0.75, 1), m)
	ModelKit.sph(0.20, steel, Vector3(0.38, 1.32, 0), Vector3(1, 0.75, 1), m)
	ModelKit.sph(0.09, blue_cloth, Vector3(-0.38, 1.46, 0), Vector3.ONE, m)
	ModelKit.sph(0.09, blue_cloth, Vector3(0.38, 1.46, 0), Vector3.ONE, m)
	# Arms: upper arm, forearm, bracer, hand.
	ModelKit.cyl(0.10, 0.10, 0.34, steel, Vector3(-0.45, 1.12, 0), Vector3(0, 0, 0.12), 12, m)
	ModelKit.cyl(0.10, 0.10, 0.34, steel, Vector3(0.45, 1.12, 0), Vector3(0, 0, -0.12), 12, m)
	ModelKit.cyl(0.08, 0.08, 0.30, steel, Vector3(-0.49, 0.82, 0), Vector3.ZERO, 12, m)
	ModelKit.cyl(0.08, 0.08, 0.30, steel, Vector3(0.49, 0.82, 0), Vector3.ZERO, 12, m)
	ModelKit.cyl(0.095, 0.095, 0.06, gold, Vector3(-0.49, 0.90, 0), Vector3.ZERO, 12, m)
	ModelKit.cyl(0.095, 0.095, 0.06, gold, Vector3(0.49, 0.90, 0), Vector3.ZERO, 12, m)
	ModelKit.sph(0.09, skin, Vector3(-0.49, 0.62, 0), Vector3.ONE, m)
	ModelKit.sph(0.09, skin, Vector3(0.49, 0.62, 0), Vector3.ONE, m)
	# Shield on the left forearm (flat face points outward, -X).
	ModelKit.cyl(0.30, 0.30, 0.05, gold, Vector3(-0.56, 0.88, 0.02), Vector3(0, 0, PI / 2.0), 24, m)
	ModelKit.cyl(0.27, 0.27, 0.06, blue_cloth, Vector3(-0.59, 0.88, 0.02), Vector3(0, 0, PI / 2.0), 24, m)
	ModelKit.sph(0.08, gold, Vector3(-0.63, 0.88, 0.02), Vector3.ONE, m)
	# Sword in the right hand, angled up and forward.
	var sword := Node3D.new()
	sword.name = "Sword"
	sword.position = Vector3(0.49, 0.66, -0.05)
	sword.rotation.x = -0.55
	m.add_child(sword)
	ModelKit.cyl(0.045, 0.045, 0.24, leather, Vector3(0, 0.02, 0), Vector3.ZERO, 10, sword)
	ModelKit.sph(0.06, gold, Vector3(0, -0.12, 0), Vector3.ONE, sword)
	ModelKit.box(Vector3(0.24, 0.05, 0.06), gold, Vector3(0, 0.16, 0), Vector3.ZERO, sword)
	ModelKit.box(Vector3(0.07, 0.95, 0.025), blade, Vector3(0, 0.68, 0), Vector3.ZERO, sword)
	ModelKit.cyl(0.0, 0.05, 0.14, blade, Vector3(0, 1.22, 0), Vector3.ZERO, 4, sword)
	# Helm: steel dome, gold circlet, visor slit, nose guard, red plume.
	ModelKit.sph(0.21, steel, Vector3(0, 1.62, 0), Vector3(1, 1.05, 1), m)
	ModelKit.cyl(0.215, 0.215, 0.05, gold, Vector3(0, 1.70, 0), Vector3.ZERO, 20, m)
	ModelKit.box(Vector3(0.24, 0.07, 0.04), dark, Vector3(0, 1.60, -0.19), Vector3.ZERO, m)
	ModelKit.box(Vector3(0.04, 0.14, 0.04), dark, Vector3(0, 1.54, -0.20), Vector3.ZERO, m)
	ModelKit.box(Vector3(0.05, 0.16, 0.34), red, Vector3(0, 1.88, 0.02), Vector3.ZERO, m)
	# Cape behind, tilted slightly outward at the bottom.
	ModelKit.box(Vector3(0.55, 0.85, 0.04), cape_blue, Vector3(0, 1.02, 0.30), Vector3(0.12, 0, 0), m)
	# Health bar above the head.
	_health_bar = HealthBar3D.new()
	_health_bar.setup(0.9, 2.15)
	add_child(_health_bar)
