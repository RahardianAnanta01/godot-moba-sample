extends Node2D

## MOBA sample: spawns the hero, one enemy tower, two bases, and minion waves.

const HERO_SCENE: PackedScene = preload("res://scenes/hero.tscn")
const TOWER_SCENE: PackedScene = preload("res://scenes/tower.tscn")
const MINION_SCENE: PackedScene = preload("res://scenes/minion.tscn")
const BASE_SCENE: PackedScene = preload("res://scenes/base.tscn")

const PLAYER_BASE_POS := Vector2(100, 620)
const ENEMY_BASE_POS := Vector2(1180, 100)
const HERO_SPAWN := Vector2(200, 560)
const TOWER_POS := Vector2(910, 230)
const WAVE_INTERVAL := 12.0
const MINIONS_PER_WAVE := 3

var player_base: TeamBase = null
var enemy_base: TeamBase = null
var wave_timer := 0.0
var game_over := false

@onready var hud_label: Label = $HUD/Label

func _ready() -> void:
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
	var hero := HERO_SCENE.instantiate() as Hero
	add_child(hero)
	hero.global_position = HERO_SPAWN
	if _is_demo_mode():
		hero.demo = true
		hero.demo_target = TOWER_POS
	# First wave right away, then on a timer.
	_spawn_wave()
	wave_timer = WAVE_INTERVAL
	_update_hud("Destroy the red base! WASD / click to move. Your hero auto-attacks.")

func _process(delta: float) -> void:
	if game_over:
		return
	wave_timer -= delta
	if wave_timer <= 0.0:
		wave_timer = WAVE_INTERVAL
		_spawn_wave()

func _spawn_wave() -> void:
	for i in range(MINIONS_PER_WAVE):
		var offset := Vector2(0, i * 28 - 28)
		# Player minions (blue) march toward the enemy base.
		var pm := MINION_SCENE.instantiate() as Minion
		pm.setup("player", enemy_base, Color(0.35, 0.65, 1.0))
		add_child(pm)
		pm.global_position = PLAYER_BASE_POS + Vector2(70, -40) + offset
		# Enemy minions (red) march toward the player base.
		var em := MINION_SCENE.instantiate() as Minion
		em.setup("enemy", player_base, Color(1.0, 0.4, 0.35))
		add_child(em)
		em.global_position = ENEMY_BASE_POS + Vector2(-70, 40) + offset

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
