extends CharacterBody2D
class_name Hero

## Player-controlled hero. WASD / arrow keys to move, left-click to move.
## Auto-attacks the nearest enemy in range when idle. Respawns at the
## player base 3 seconds after dying.

const SPEED := 230.0
const ATTACK_RANGE := 190.0
const ATTACK_COOLDOWN := 0.55
const DAMAGE := 30.0
const PROJECTILE_SPEED := 520.0
const RESPAWN_TIME := 3.0
const SPAWN_POS := Vector2(200, 560)
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectile.tscn")

var max_hp := 320.0
var hp := 320.0
var team := "player"
var move_target := Vector2.ZERO
var has_move_target := false
var attack_timer := 0.0
var dead := false
# Demo / autoplay mode (for recording a gameplay preview): when true, the
# hero walks toward demo_target on its own and auto-attacks when close.
var demo := false
var demo_target := Vector2.ZERO

func _ready() -> void:
	add_to_group("player_team")

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	var dir := Vector2.ZERO
	if demo and not dead:
		var to_demo := demo_target - global_position
		if to_demo.length() > 170.0:
			dir = to_demo.normalized()
		# Close enough: stay still so auto-attack fires.
	else:
		dir = _input_direction()
	var moving := false
	if dir != Vector2.ZERO:
		has_move_target = false
		velocity = dir * SPEED
		moving = true
	elif has_move_target:
		var to_target := move_target - global_position
		if to_target.length() < 6.0:
			has_move_target = false
			velocity = Vector2.ZERO
		else:
			velocity = to_target.normalized() * SPEED
			moving = true
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if not moving:
		_try_attack()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			move_target = get_global_mouse_position()
			has_move_target = true

func _input_direction() -> Vector2:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1.0
	return dir.normalized()

func _try_attack() -> void:
	if attack_timer > 0.0:
		return
	var enemy := Combat.nearest_enemy(self, "enemy_team", ATTACK_RANGE)
	if enemy == null:
		return
	attack_timer = ATTACK_COOLDOWN
	var p := PROJECTILE_SCENE.instantiate() as Projectile
	p.setup(enemy, DAMAGE, PROJECTILE_SPEED, Color(0.4, 0.8, 1.0))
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
	return hp > 0.0 and not dead

func die() -> void:
	if dead:
		return
	dead = true
	visible = false
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	get_tree().create_timer(RESPAWN_TIME).timeout.connect(_respawn)

func _respawn() -> void:
	hp = max_hp
	dead = false
	visible = true
	set_physics_process(true)
	$CollisionShape2D.set_deferred("disabled", false)
	global_position = SPAWN_POS
	has_move_target = false
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 18.0, Color(0.25, 0.55, 1.0))
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 32, Color(0.1, 0.2, 0.5), 2.0)
	var w := 40.0
	var ratio := clampf(hp / max_hp, 0.0, 1.0)
	draw_rect(Rect2(-w / 2.0, -30.0, w, 6.0), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-w / 2.0, -30.0, w * ratio, 6.0), Color(0.2, 0.9, 0.3))
