extends StaticBody2D
class_name TeamBase

## Team base (Nexus). Minions and the hero attack it. Destroying the enemy
## base wins the game.
## NOTE: setup() must be called before add_child(), so _ready() assigns the
## base to the correct team group.

var max_hp := 600.0
var hp := 600.0
var team := "player"
var _color := Color(0.25, 0.55, 1.0)

func setup(p_team: String, p_color: Color) -> void:
	team = p_team
	_color = p_color

func _ready() -> void:
	if team == "player":
		add_to_group("player_team")
	else:
		add_to_group("enemy_team")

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
	var main := get_tree().current_scene
	if main != null and main.has_method("on_base_destroyed"):
		main.on_base_destroyed(team)
	queue_free()

func _draw() -> void:
	draw_rect(Rect2(-45, -45, 90, 90), _color)
	draw_rect(Rect2(-45, -45, 90, 90), Color(0, 0, 0, 0.5), false, 3.0)
	var w := 90.0
	var ratio := clampf(hp / max_hp, 0.0, 1.0)
	draw_rect(Rect2(-w / 2.0, -58.0, w, 7.0), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-w / 2.0, -58.0, w * ratio, 7.0), Color(0.2, 0.9, 0.3))
