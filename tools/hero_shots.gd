extends Node3D

## Hero model preview tool. Renders the hero from several angles and saves
## still PNGs into res://preview/ for visual verification, then quits.
## Run it (NOT headless — it needs a real render) under a virtual display:
##   xvfb-run -a godot --path . tools/hero_preview.tscn
## Output: preview/hero_front.png, hero_side.png, hero_back.png,
##         hero_closeup.png (1280x720 each).

const HERO_SCENE: PackedScene = preload("res://scenes/hero.tscn")

# [file name, camera position, look-at target]
const SHOTS := [
	["front", Vector3(2.1, 2.0, -2.9), Vector3(0, 1.0, 0)],
	["side", Vector3(3.4, 1.7, 0.0), Vector3(0, 1.0, 0)],
	["back", Vector3(-2.1, 2.2, 2.9), Vector3(0, 1.0, 0)],
	["closeup", Vector3(0.9, 1.95, -1.7), Vector3(0, 1.45, 0)],
]

func _ready() -> void:
	# Neutral ground.
	var ground_body := StaticBody3D.new()
	var ground_col := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(30, 1, 30)
	ground_col.shape = ground_shape
	ground_col.position = Vector3(0, -0.5, 0)
	ground_body.add_child(ground_col)
	add_child(ground_body)
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	ground_mesh.mesh = plane
	ground_mesh.material_override = ModelKit.mat(Color(0.30, 0.55, 0.25), 0.0, 0.95)
	add_child(ground_mesh)
	# A few soft background trees so the shots do not float in a void.
	var trunk := ModelKit.mat(Color(0.35, 0.24, 0.14), 0.0, 0.95)
	var leaf := ModelKit.mat(Color(0.16, 0.42, 0.18), 0.0, 0.9)
	for tp in [Vector3(-4, 0, -3), Vector3(4.5, 0, -2.5), Vector3(-5, 0, 3), Vector3(5, 0, 3.5)]:
		ModelKit.cyl(0.16, 0.22, 1.4, trunk, tp + Vector3(0, 0.7, 0), Vector3.ZERO, 10, self)
		ModelKit.sph(1.0, leaf, tp + Vector3(0, 2.0, 0), Vector3.ONE, self)
		ModelKit.sph(0.68, leaf, tp + Vector3(0, 2.8, 0), Vector3.ONE, self)
	# Sky + sun.
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.6, 0.95)
	sky_mat.sky_horizon_color = Color(0.75, 0.85, 0.95)
	sky_mat.ground_bottom_color = Color(0.2, 0.25, 0.2)
	sky_mat.ground_horizon_color = Color(0.75, 0.85, 0.95)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.7
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.6, 0)
	sun.light_color = Color(1, 0.96, 0.88)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	# The hero, standing at the origin facing -Z (camera front side).
	var hero := HERO_SCENE.instantiate() as Hero
	add_child(hero)
	hero.global_position = Vector3.ZERO
	# Camera used for all shots.
	var cam := Camera3D.new()
	cam.fov = 45.0
	cam.current = true
	add_child(cam)
	await _shoot_all(cam)
	get_tree().quit()

func _shoot_all(cam: Camera3D) -> void:
	for shot in SHOTS:
		var shot_name: String = shot[0]
		var pos: Vector3 = shot[1]
		var target: Vector3 = shot[2]
		cam.global_position = pos
		cam.look_at(target, Vector3.UP)
		# Let the frame render before capturing.
		for i in range(4):
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		var path := "res://preview/hero_" + shot_name + ".png"
		var err := img.save_png(path)
		print("hero shot ", shot_name, " -> ", path, " err=", err)
