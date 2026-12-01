class_name HealthBar3D
extends Node3D

## A small floating health bar that always faces the camera (billboard).
## Attach as a child of any combat entity and call set_ratio() on damage.

var _fg: MeshInstance3D = null
var _width := 1.0

func setup(width: float, y: float) -> void:
	_width = width
	position = Vector3(0, y, 0)
	var bg_mat := StandardMaterial3D.new()
	bg_mat.albedo_color = Color(0.05, 0.05, 0.05, 1.0)
	bg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var bg := MeshInstance3D.new()
	var bg_quad := QuadMesh.new()
	bg_quad.size = Vector2(width + 0.06, 0.16)
	bg.mesh = bg_quad
	bg.material_override = bg_mat
	add_child(bg)
	var fg_mat := StandardMaterial3D.new()
	fg_mat.albedo_color = Color(0.25, 0.9, 0.3)
	fg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Always draw the green fill on top of the dark backing, from any angle.
	fg_mat.no_depth_test = true
	var fg := MeshInstance3D.new()
	var fg_quad := QuadMesh.new()
	fg_quad.size = Vector2(width, 0.11)
	fg.mesh = fg_quad
	fg.material_override = fg_mat
	fg.position.z = 0.02
	add_child(fg)
	_fg = fg

func set_ratio(r: float) -> void:
	r = clampf(r, 0.0, 1.0)
	if _fg == null:
		return
	_fg.scale.x = r
	_fg.position.x = -_width * (1.0 - r) * 0.5
