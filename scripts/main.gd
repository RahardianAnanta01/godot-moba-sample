extends Node3D

## MOBA sample (3D): builds the map, spawns the hero, one enemy tower,
## two bases, and minion waves. An angled top-down camera follows the hero.

const HERO_SCENE: PackedScene = preload("res://scenes/hero.tscn")
const TOWER_SCENE: PackedScene = preload("res://scenes/tower.tscn")
const MINION_SCENE: PackedScene = preload("res://scenes/minion.tscn")
const BASE_SCENE: PackedScene = preload("res://scenes/base.tscn")

const PLAYER_BASE_POS := Vector3(-24, 0, 14)
const ENEMY_BASE_POS := Vector3(24, 0, -14)
const HERO_SPAWN := Vector3(-20, 0, 11)
const TOWER_POS := Vector3(12, 0, -7)
const WAVE_INTERVAL := 12.0
const MINIONS_PER_WAVE := 3
const LANE_ANGLE := 0.529
const CAMERA_OFFSET := Vector3(0, 20, 13)

var player_base: TeamBase = null
var enemy_base: TeamBase = null
var hero: Hero = null
var wave_timer := 0.0
var game_over := false

@onready var hud_label: Label = $HUD/Label
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	_build_world()
	# Player base (bottom-left, blue).
	player_base = BASE_SCENE.instantiate() as TeamBase
	player_base.setup("player", Color(0.25, 0.55, 1.0))
	add_child(player_base)
	player_base.global_position = PLAYER_BASE_POS
	# Enemy base (top-right, red).
	enemy_base = BASE_SCENE.instantiate() as TeamBase
	enemy_base.setup("enemy", Color(0.9, 0.25, 0.2))
	add_child(enemy_base)
	enemy_base.global_position = ENEMY_BASE_POS
	# Enemy tower on the lane.
	var tower := TOWER_SCENE.instantiate() as Tower
	add_child(tower)
	tower.global_position = TOWER_POS
	# Player hero.
	hero = HERO_SCENE.instantiate() as Hero
	add_child(hero)
	hero.global_position = HERO_SPAWN
	if _is_demo_mode():
		hero.demo = true
		hero.demo_target = TOWER_POS
	# First wave right away, then on a timer.
	_spawn_wave()
	wave_timer = WAVE_INTERVAL
	_update_hud("Destroy the red base! WASD / click to move. Your hero auto-attacks.")
	# Snap the camera to the hero immediately.
	if camera != null and hero != null:
		camera.global_position = hero.global_position + CAMERA_OFFSET
		camera.look_at(hero.global_position + Vector3(0, 1, 0), Vector3.UP)

func _process(delta: float) -> void:
	if camera != null and hero != null and is_instance_valid(hero):
		var target := hero.global_position + CAMERA_OFFSET
		camera.global_position = camera.global_position.lerp(target, minf(1.0, delta * 4.0))
		camera.look_at(hero.global_position + Vector3(0, 1, 0), Vector3.UP)
	if game_over:
		return
	wave_timer -= delta
	if wave_timer <= 0.0:
		wave_timer = WAVE_INTERVAL
		_spawn_wave()

func _spawn_wave() -> void:
	for i in range(MINIONS_PER_WAVE):
		var offset := Vector3(0, 0, float(i) * 1.6 - 1.6)
		# Player minions (blue) march toward the enemy base.
		var pm := MINION_SCENE.instantiate() as Minion
		pm.setup("player", enemy_base, Color(0.35, 0.65, 1.0))
		add_child(pm)
		pm.global_position = PLAYER_BASE_POS + Vector3(4.5, 0, -2.5) + offset
		# Enemy minions (red) march toward the player base.
		var em := MINION_SCENE.instantiate() as Minion
		em.setup("enemy", player_base, Color(1.0, 0.4, 0.35))
		add_child(em)
		em.global_position = ENEMY_BASE_POS + Vector3(-4.5, 0, 2.5) + offset

func on_base_destroyed(team: String) -> void:
	if game_over:
		return
	game_over = true
	if team == "enemy":
		_update_hud("VICTORY! Enemy base destroyed. (Press R to restart)")
	else:
		_update_hud("DEFEAT! Your base was destroyed. (Press R to restart)")

func _update_hud(text: String) -> void:
	if hud_label != null:
		hud_label.text = text

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and k.keycode == KEY_R and game_over:
			get_tree().reload_current_scene()

func _is_demo_mode() -> bool:
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	return "--demo" in args

# ---------------------------------------------------------------- map build

func _build_world() -> void:
	# Ground: walkable collider + green grass plane.
	var ground_body := StaticBody3D.new()
	ground_body.name = "GroundBody"
	var ground_col := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(70, 1, 50)
	ground_col.shape = ground_shape
	ground_col.position = Vector3(0, -0.5, 0)
	ground_body.add_child(ground_col)
	add_child(ground_body)
	var grass := ModelKit.mat(Color(0.30, 0.55, 0.25), 0.0, 0.95)
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(70, 50)
	ground_mesh.mesh = plane
	ground_mesh.material_override = grass
	add_child(ground_mesh)
	# Dirt lane along the diagonal, with stone edges.
	var dirt := ModelKit.mat(Color(0.62, 0.48, 0.30), 0.0, 0.95)
	var lane := MeshInstance3D.new()
	var lane_box := BoxMesh.new()
	lane_box.size = Vector3(56, 0.06, 6)
	lane.mesh = lane_box
	lane.material_override = dirt
	lane.position = Vector3(0, 0.03, 0)
	lane.rotation.y = LANE_ANGLE
	add_child(lane)
	var edge_mat := ModelKit.mat(Color(0.75, 0.73, 0.68), 0.0, 0.9)
	for side in [-1.0, 1.0]:
		var edge := MeshInstance3D.new()
		var edge_box := BoxMesh.new()
		edge_box.size = Vector3(56, 0.1, 0.4)
		edge.mesh = edge_box
		edge.material_override = edge_mat
		edge.position = Vector3(side * 1.61, 0.05, side * 2.76)
		edge.rotation.y = LANE_ANGLE
		add_child(edge)
	# Decorations, kept off the lane and away from bases / tower / spawn.
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261201
	_place_trees(rng, 12)
	_place_rocks(rng, 8)
	_place_grass(rng, 26)
	_place_flowers(rng, 10)

func _lane_dist(p: Vector3) -> float:
	# Distance from p to the lane segment (player base -> enemy base), XZ only.
	var a := Vector2(PLAYER_BASE_POS.x, PLAYER_BASE_POS.z)
	var b := Vector2(ENEMY_BASE_POS.x, ENEMY_BASE_POS.z)
	var pt := Vector2(p.x, p.z)
	var ab := b - a
	var t := clampf((pt - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return pt.distance_to(a + ab * t)

func _is_clear(p: Vector3, lane_clear: float = 5.5) -> bool:
	if _lane_dist(p) < lane_clear:
		return false
	for keep in [PLAYER_BASE_POS, ENEMY_BASE_POS, TOWER_POS, HERO_SPAWN]:
		var d := Vector2(p.x - keep.x, p.z - keep.z).length()
		if d < 4.5:
			return false
	return true

func _random_spot(rng: RandomNumberGenerator) -> Vector3:
	return Vector3(rng.randf_range(-32, 32), 0, rng.randf_range(-22, 22))

func _place_trees(rng: RandomNumberGenerator, count: int) -> void:
	var trunk := ModelKit.mat(Color(0.35, 0.24, 0.14), 0.0, 0.95)
	var leaf := ModelKit.mat(Color(0.16, 0.42, 0.18), 0.0, 0.9)
	var leaf_light := ModelKit.mat(Color(0.25, 0.55, 0.22), 0.0, 0.9)
	var placed := 0
	var tries := 0
	while placed < count and tries < 200:
		tries += 1
		var p := _random_spot(rng)
		if not _is_clear(p):
			continue
		var s := rng.randf_range(0.85, 1.35)
		var tree := Node3D.new()
		tree.position = p
		tree.rotation.y = rng.randf() * TAU
		tree.scale = Vector3(s, s, s)
		add_child(tree)
		ModelKit.cyl(0.16, 0.22, 1.4, trunk, Vector3(0, 0.7, 0), Vector3.ZERO, 10, tree)
		ModelKit.sph(1.0, leaf, Vector3(0, 2.0, 0), Vector3.ONE, tree)
		ModelKit.sph(0.68, leaf_light, Vector3(0, 2.8, 0), Vector3.ONE, tree)
		placed += 1

func _place_rocks(rng: RandomNumberGenerator, count: int) -> void:
	var rock := ModelKit.mat(Color(0.55, 0.55, 0.55), 0.05, 0.9)
	var placed := 0
	var tries := 0
	while placed < count and tries < 200:
		tries += 1
		var p := _random_spot(rng)
		if not _is_clear(p):
			continue
		var s := rng.randf_range(0.5, 1.1)
		ModelKit.sph(0.7, rock, p + Vector3(0, 0.2, 0), Vector3(s, s * 0.55, s * 0.8), self).rotation.y = rng.randf() * TAU
		placed += 1

func _place_grass(rng: RandomNumberGenerator, count: int) -> void:
	var tuft := ModelKit.mat(Color(0.20, 0.48, 0.18), 0.0, 0.95)
	var placed := 0
	var tries := 0
	while placed < count and tries < 300:
		tries += 1
		var p := _random_spot(rng)
		if not _is_clear(p, 4.0):
			continue
		var s := rng.randf_range(0.7, 1.4)
		ModelKit.cone(0.14, 0.55, tuft, p + Vector3(0, 0.28, 0), Vector3(0, rng.randf() * TAU, 0), self).scale = Vector3(s, s, s)
		placed += 1

func _place_flowers(rng: RandomNumberGenerator, count: int) -> void:
	var stem := ModelKit.mat(Color(0.2, 0.5, 0.2), 0.0, 0.9)
	var petals := [
		ModelKit.mat(Color(0.95, 0.5, 0.65), 0.0, 0.7),
		ModelKit.mat(Color(0.95, 0.85, 0.3), 0.0, 0.7),
		ModelKit.mat(Color(0.95, 0.95, 0.95), 0.0, 0.7),
	]
	var placed := 0
	var tries := 0
	while placed < count and tries < 300:
		tries += 1
		var p := _random_spot(rng)
		if not _is_clear(p, 4.0):
			continue
		ModelKit.cyl(0.03, 0.03, 0.4, stem, p + Vector3(0, 0.2, 0), Vector3.ZERO, 6, self)
		ModelKit.sph(0.09, petals[placed % petals.size()], p + Vector3(0, 0.45, 0), Vector3.ONE, self)
		placed += 1
