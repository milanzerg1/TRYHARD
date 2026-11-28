extends Node3D

const PLAYER_CONTROLLER := preload("res://scripts/player_controller.gd")

func _ready() -> void:
	_create_environment()
	_create_room()
	_create_player()
	_create_sample_item()


func _create_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#101820")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#8ba0ad")
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, -24.0, 0.0)
	key_light.light_energy = 0.8
	key_light.shadow_enabled = true
	add_child(key_light)

	var work_light := OmniLight3D.new()
	work_light.position = Vector3(0.0, 2.8, -0.7)
	work_light.light_color = Color("#b5e5e2")
	work_light.light_energy = 2.0
	work_light.omni_range = 5.5
	add_child(work_light)


func _create_room() -> void:
	var floor_material := _material(Color("#202a33"), 0.0, 0.85)
	var wall_material := _material(Color("#18232c"), 0.0, 0.9)
	var counter_material := _material(Color("#39434a"), 0.15, 0.55)
	var trim_material := _material(Color("#62717a"), 0.55, 0.35)

	_add_static_box("Floor", Vector3(9.0, 0.2, 9.0), Vector3(0.0, -0.1, 0.0), floor_material)
	_add_static_box("BackWall", Vector3(9.0, 3.6, 0.2), Vector3(0.0, 1.7, -4.4), wall_material)
	_add_static_box("LeftWall", Vector3(0.2, 3.6, 9.0), Vector3(-4.4, 1.7, 0.0), wall_material)
	_add_static_box("RightWall", Vector3(0.2, 3.6, 9.0), Vector3(4.4, 1.7, 0.0), wall_material)

	_add_static_box("WorkbenchTop", Vector3(3.4, 0.16, 1.8), Vector3(0.0, 0.95, -0.75), counter_material)
	for x in [-1.52, 1.52]:
		for z in [-1.48, -0.02]:
			_add_static_box(
				"WorkbenchLeg",
				Vector3(0.14, 0.95, 0.14),
				Vector3(x, 0.475, z),
				trim_material
			)

	_add_static_box("RearDisplayShelf", Vector3(3.0, 0.10, 0.42), Vector3(0.0, 1.85, -1.72), trim_material)


func _create_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "ShopkeeperView"
	player.position = Vector3(0.0, 0.0, 2.7)
	player.set_script(PLAYER_CONTROLLER)

	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0.0, 1.62, 0.0)
	camera.current = true
	camera.fov = 72.0
	player.add_child(camera)
	add_child(player)


func _create_sample_item() -> void:
	var item := RigidBody3D.new()
	item.name = "KestrelM9Terminal"
	item.add_to_group("grabbable")
	item.position = Vector3(0.2, 1.16, -0.75)
	item.mass = 0.7
	item.gravity_scale = 0.0
	item.freeze = true
	item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	item.set_meta("display_name", "Kestrel M-9 wrist terminal")

	var casing := MeshInstance3D.new()
	var casing_mesh := BoxMesh.new()
	casing_mesh.size = Vector3(0.42, 0.14, 0.58)
	casing.mesh = casing_mesh
	casing.material_override = _material(Color("#687d86"), 0.72, 0.3)
	item.add_child(casing)

	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.29, 0.012, 0.025)
	screen.mesh = screen_mesh
	screen.position = Vector3(0.0, 0.078, 0.18)
	screen.material_override = _material(Color("#193f48"), 0.35, 0.2)
	item.add_child(screen)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.44, 0.16, 0.60)
	collision.shape = shape
	item.add_child(collision)

	add_child(item)


func _add_static_box(
	box_name: String,
	size: Vector3,
	box_position: Vector3,
	box_material: Material
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = box_position

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = box_material
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	add_child(body)
	return body


func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	return result
