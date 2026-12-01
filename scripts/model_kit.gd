class_name ModelKit
extends RefCounted

## Shared helpers to build good-looking 3D models from Godot primitives.
## Every visual is a MeshInstance3D with a StandardMaterial3D — no external
## assets, so the project stays fully self-contained.

static func mat(color: Color, metallic: float = 0.0, roughness: float = 0.8, emission: Color = Color(0, 0, 0), emission_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	if emission != Color(0, 0, 0):
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	return m

static func transparent_mat(color: Color, alpha: float, metallic: float = 0.0, roughness: float = 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var c := color
	c.a = alpha
	m.albedo_color = c
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.metallic = metallic
	m.roughness = roughness
	return m

static func box(size: Vector3, material: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	if parent != null:
		parent.add_child(mi)
	return mi

static func cyl(top_r: float, bottom_r: float, height: float, material: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, segments: int = 20, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bottom_r
	mesh.height = height
	mesh.radial_segments = segments
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	if parent != null:
		parent.add_child(mi)
	return mi

static func sph(radius: float, material: Material, pos: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.scale = scl
	if parent != null:
		parent.add_child(mi)
	return mi

static func capsule(radius: float, height: float, material: Material, pos: Vector3 = Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 8
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	if parent != null:
		parent.add_child(mi)
	return mi

static func cone(radius: float, height: float, material: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	if parent != null:
		parent.add_child(mi)
	return mi

static func prism_crystal(bottom_r: float, height: float, material: Material, pos: Vector3 = Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	# A 4-sided tapered spike — reads as a crystal.
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = bottom_r * 0.08
	mesh.bottom_radius = bottom_r
	mesh.height = height
	mesh.radial_segments = 4
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.rotation.y = PI / 4.0
	if parent != null:
		parent.add_child(mi)
	return mi
