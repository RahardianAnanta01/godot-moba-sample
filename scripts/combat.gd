class_name Combat
extends RefCounted

## Static helpers shared by combat entities (3D version).

## Returns the nearest alive node in [param enemy_group] within [param max_range]
## of [param from], or null when there is none.
static func nearest_enemy(from: Node3D, enemy_group: String, max_range: float) -> Node3D:
	var best: Node3D = null
	var best_d := max_range
	for n in from.get_tree().get_nodes_in_group(enemy_group):
		if not is_instance_valid(n):
			continue
		if n == from:
			continue
		if not (n is Node3D):
			continue
		if n.has_method("is_alive") and not n.is_alive():
			continue
		var d := from.global_position.distance_to((n as Node3D).global_position)
		if d < best_d:
			best_d = d
			best = n
	return best
