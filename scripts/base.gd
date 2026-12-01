extends StaticBody3D
class_name TeamBase

## Team base (Nexus, 3D). A stone platform with a large glowing team
## crystal. Minions and the hero attack it. Destroying the enemy base wins.
## NOTE: setup() must be called before add_child(), so _ready() assigns the
## base to the correct team group.

var max_hp := 600.0
var hp := 600.0
var team := "player"
var _color := Color(0.25, 0.55, 1.0)

var _health_bar: HealthBar3D = null

func setup(p_team: String, p_color: Color) -> void:
	team = p_team
	_color = p_color

func _ready() -> void:
	if team == "player":
		add_to_group("player_team")
	else:
		add_to_group("enemy_team")
	_build_model()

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
	var main := get_tree().current_scene
	if main != null and main.has_method("on_base_destroyed"):
		main.on_base_destroyed(team)
	queue_free()

func _build_model() -> void:
	var stone := ModelKit.mat(Color(0.60, 0.58, 0.53), 0.05, 0.9)
	var stone_dark := ModelKit.mat(Color(0.40, 0.38, 0.34), 0.05, 0.9)
	var gold := ModelKit.mat(Color(0.85, 0.65, 0.25), 0.9, 0.3)
	var crystal_mat := ModelKit.mat(_color, 0.2, 0.25, _color, 1.5)
	# Stepped stone platform.
	ModelKit.cyl(2.6, 2.8, 0.5, stone_dark, Vector3(0, 0.25, 0), Vector3.ZERO, 24, self)
	ModelKit.cyl(2.2, 2.4, 0.3, stone, Vector3(0, 0.65, 0), Vector3.ZERO, 24, self)
	ModelKit.cyl(1.8, 2.0, 0.3, stone, Vector3(0, 0.95, 0), Vector3.ZERO, 24, self)
	# Pedestal and the big glowing team crystal.
	ModelKit.cyl(0.75, 0.9, 0.5, stone_dark, Vector3(0, 1.35, 0), Vector3.ZERO, 16, self)
	ModelKit.prism_crystal(0.95, 2.6, crystal_mat, Vector3(0, 2.9, 0), self)
	# Four corner pillars with gold tops.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var p := Vector3(sx * 2.1, 0, sz * 2.1)
			ModelKit.cyl(0.16, 0.20, 1.6, stone, p + Vector3(0, 0.8, 0), Vector3.ZERO, 10, self)
			ModelKit.sph(0.20, gold, p + Vector3(0, 1.75, 0), Vector3.ONE, self)
	# Team banners on two sides.
	ModelKit.box(Vector3(0.06, 1.2, 0.8), ModelKit.mat(_color, 0.0, 0.9), Vector3(-2.35, 1.6, 0), Vector3.ZERO, self)
	ModelKit.box(Vector3(0.8, 1.2, 0.06), ModelKit.mat(_color, 0.0, 0.9), Vector3(0, 1.6, -2.35), Vector3.ZERO, self)
	# Health bar above.
	_health_bar = HealthBar3D.new()
	_health_bar.setup(2.2, 4.6)
	add_child(_health_bar)
