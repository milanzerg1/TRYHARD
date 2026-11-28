extends Node3D

const PLAYER_CONTROLLER := preload("res://scripts/player_controller.gd")
const PIXEL_SHADER := preload("res://shaders/pixel_crisp.gdshader")
const DATA := preload("res://data/game_content.gd")

const DAY_START_HOUR := 9
const DAY_END_HOUR := 18

var day_number := 1
var day_minute := 0.0
var day_closed := false
var next_customer_index := 0
var inspector_processed := false
var current_customer: Dictionary = {}
var current_item: Dictionary = {}
var current_item_node: RigidBody3D
var waiting_customers: Array[Dictionary] = []
var shop_inventory: Array[Dictionary] = []
var discovered: Dictionary = {}
var cash := 5000
var counter_offer := 0
var status_message := "Ломбард открывается. Первый посетитель придёт в 09:05."

var npc_visual: Node3D
var inspector_visual: Node3D
var ui_root: Control
var day_label: Label
var clock_label: Label
var cash_label: Label
var queue_label: Label
var customer_name_label: Label
var customer_job_label: Label
var customer_traits_label: Label
var customer_motive_label: Label
var customer_dialogue_label: Label
var customer_ask_label: Label
var item_name_label: Label
var value_label: Label
var risk_label: Label
var evidence_label: RichTextLabel
var status_label: Label
var stash_info_label: Label
var offer_spin: SpinBox
var counter_button: Button
var inventory_option: OptionButton
var stash_button: Button
var retrieve_button: Button
var next_day_button: Button
var tool_buttons: Dictionary = {}


func _ready() -> void:
	randomize()
	_create_environment()
	_create_room()
	_create_physical_tools()
	_create_player()
	_create_pixel_pass()
	_create_ui()
	_update_all_ui()


func _process(delta: float) -> void:
	if day_closed:
		return

	day_minute = minf(day_minute + delta * DATA.GAME_MINUTES_PER_REAL_SECOND, DATA.DAY_LENGTH_MINUTES)

	while next_customer_index < DATA.CUSTOMERS.size():
		var customer: Dictionary = DATA.CUSTOMERS[next_customer_index]
		if day_minute < float(customer["arrival_minute"]):
			break
		_arrive_customer(customer.duplicate(true))
		next_customer_index += 1

	if not inspector_processed and day_minute >= DATA.INSPECTOR_ARRIVAL_MINUTE:
		_run_inspection()

	_update_time_ui()

	if day_minute >= DATA.DAY_LENGTH_MINUTES:
		_close_day()



func _create_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#0a1119")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#91aab5")
	environment.ambient_light_energy = 0.42
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_enabled = true
	environment.glow_intensity = 0.55
	environment.glow_strength = 0.7
	environment.glow_bloom = 0.06
	world.environment = environment
	add_child(world)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, -24.0, 0.0)
	key_light.light_color = Color("#b6c8c8")
	key_light.light_energy = 0.62
	key_light.shadow_enabled = true
	add_child(key_light)

	var work_light := OmniLight3D.new()
	work_light.position = Vector3(0.0, 2.8, -0.7)
	work_light.light_color = Color("#9de8d9")
	work_light.light_energy = 2.35
	work_light.omni_range = 5.8
	work_light.shadow_enabled = true
	add_child(work_light)

	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(0.0, 2.65, -3.0)
	warm_light.light_color = Color("#ffbd78")
	warm_light.light_energy = 1.15
	warm_light.omni_range = 4.8
	add_child(warm_light)

	var side_light := OmniLight3D.new()
	side_light.position = Vector3(-3.65, 2.4, -0.8)
	side_light.light_color = Color("#4b9da7")
	side_light.light_energy = 0.8
	side_light.omni_range = 3.8
	add_child(side_light)



func _create_room() -> void:
	var floor_material := _material(Color("#202a33"), 0.0, 0.92)
	var wall_material := _material(Color("#17232c"), 0.0, 0.96)
	var wall_panel_material := _material(Color("#202f38"), 0.12, 0.82)
	var counter_material := _material(Color("#303d45"), 0.18, 0.48)
	var trim_material := _material(Color("#687d83"), 0.58, 0.34)
	var dark_material := _material(Color("#0c151c"), 0.28, 0.48)
	var mat_material := _material(Color("#172e35"), 0.05, 0.96)
	var seam_material := _material(Color("#2c3b43"), 0.0, 1.0)
	var teal_glow := _emissive_material(Color("#50d6c3"), 1.35)
	var amber_glow := _emissive_material(Color("#efad61"), 1.0)

	_add_static_box("Floor", Vector3(9.0, 0.2, 9.0), Vector3(0.0, -0.1, 0.0), floor_material)
	_add_static_box("BackWall", Vector3(9.0, 3.6, 0.2), Vector3(0.0, 1.7, -4.4), wall_material)
	_add_static_box("LeftWall", Vector3(0.2, 3.6, 9.0), Vector3(-4.4, 1.7, 0.0), wall_material)
	_add_static_box("RightWall", Vector3(0.2, 3.6, 9.0), Vector3(4.4, 1.7, 0.0), wall_material)

	# Restrained floor grid: broad dark tiles with narrow, readable seams.
	for index in range(9):
		var seam_x := -4.0 + float(index)
		var seam_z := -4.0 + float(index)
		_add_visual_box("FloorSeamX_%d" % index, Vector3(0.012, 0.006, 8.0), Vector3(seam_x, 0.004, 0.0), seam_material)
		_add_visual_box("FloorSeamZ_%d" % index, Vector3(8.0, 0.006, 0.012), Vector3(0.0, 0.004, seam_z), seam_material)

	# Back wall: segmented acoustic/utility panels and a continuous upper rail.
	for index in range(5):
		var panel_x := -3.2 + float(index) * 1.6
		_add_visual_box("BackWallPanel_%d" % index, Vector3(1.46, 2.18, 0.035), Vector3(panel_x, 1.64, -4.285), wall_panel_material)
		_add_visual_box("BackPanelInset_%d" % index, Vector3(0.035, 1.72, 0.018), Vector3(panel_x - 0.65, 1.66, -4.25), trim_material)
	_add_visual_box("BackWallLowerBand", Vector3(8.6, 0.16, 0.055), Vector3(0.0, 0.38, -4.27), dark_material)
	_add_visual_box("BackWallUpperRail", Vector3(8.8, 0.12, 0.12), Vector3(0.0, 3.38, -4.28), trim_material)
	_add_visual_box("LeftWallRail", Vector3(0.10, 0.12, 8.7), Vector3(-4.27, 3.38, 0.0), trim_material)
	_add_visual_box("RightWallRail", Vector3(0.10, 0.12, 8.7), Vector3(4.27, 3.38, 0.0), trim_material)

	# Store identity and a low-key market display behind the customer.
	_add_visual_box("ShopSignHousing", Vector3(2.65, 0.54, 0.10), Vector3(0.0, 2.88, -4.22), dark_material)
	_add_visual_box("ShopSignGlow", Vector3(2.42, 0.035, 0.025), Vector3(0.0, 2.64, -4.15), teal_glow)
	var sign_label := Label3D.new()
	sign_label.text = "TRYHARD  /  PAWN OFFICE"
	sign_label.font_size = 34
	sign_label.pixel_size = 0.004
	sign_label.position = Vector3(0.0, 2.87, -4.13)
	sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_label.modulate = Color("#d9fff4")
	add_child(sign_label)

	_add_visual_box("MarketDisplayFrame", Vector3(1.25, 0.72, 0.08), Vector3(-2.9, 2.24, -4.20), dark_material)
	_add_visual_box("MarketDisplayScreen", Vector3(1.12, 0.56, 0.025), Vector3(-2.9, 2.24, -4.15), _emissive_material(Color("#254c51"), 0.42))
	var market_label := Label3D.new()
	market_label.text = "MARKET // 2089\nINDEX  04.72"
	market_label.font_size = 22
	market_label.pixel_size = 0.0035
	market_label.position = Vector3(-2.9, 2.23, -4.11)
	market_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	market_label.modulate = Color("#83e4c9")
	add_child(market_label)

	# Side-wall utility conduits and small warning strips.
	for side in [-1.0, 1.0]:
		var side_x: float = float(side) * 4.27
		_add_visual_box("SideWallConduit_%s" % str(side), Vector3(0.045, 2.6, 0.08), Vector3(side_x, 1.72, -0.7), trim_material)
		_add_visual_box("SideWallWarning_%s" % str(side), Vector3(0.025, 0.42, 0.045), Vector3(side_x * 0.995, 2.56, -0.7), amber_glow)

	# Main appraisal counter: thick top, metal edge, rubber work mat and drawers.
	_add_static_box("WorkbenchTop", Vector3(3.4, 0.16, 1.8), Vector3(0.0, 0.95, -0.75), counter_material)
	_add_visual_box("WorkbenchFrontFascia", Vector3(3.18, 0.54, 0.12), Vector3(0.0, 0.59, 0.17), dark_material)
	_add_visual_box("WorkbenchFrontTrim", Vector3(3.25, 0.045, 0.15), Vector3(0.0, 0.86, 0.18), trim_material)
	_add_visual_box("WorkbenchWorkMat", Vector3(2.35, 0.018, 0.88), Vector3(0.0, 1.041, -0.63), mat_material)
	_add_visual_box("WorkbenchMatEdge", Vector3(2.39, 0.012, 0.025), Vector3(0.0, 1.053, -1.08), teal_glow)
	for drawer_index in range(3):
		var drawer_x := -1.08 + float(drawer_index) * 1.08
		_add_visual_box("WorkbenchDrawer_%d" % drawer_index, Vector3(0.88, 0.25, 0.035), Vector3(drawer_x, 0.57, 0.245), wall_panel_material)
		_add_visual_box("WorkbenchHandle_%d" % drawer_index, Vector3(0.25, 0.025, 0.045), Vector3(drawer_x, 0.58, 0.272), trim_material)
	for x in [-1.52, 1.52]:
		for z in [-1.48, -0.02]:
			_add_static_box("WorkbenchLeg", Vector3(0.14, 0.95, 0.14), Vector3(x, 0.475, z), trim_material)

	# Rear tool shelf and illuminated shelf lip.
	_add_static_box("RearDisplayShelf", Vector3(3.0, 0.10, 0.42), Vector3(0.0, 1.85, -1.72), trim_material)
	_add_visual_box("RearShelfFrontGlow", Vector3(2.82, 0.025, 0.025), Vector3(0.0, 1.79, -1.49), teal_glow)
	_add_visual_box("RearShelfBackPanel", Vector3(3.0, 0.72, 0.055), Vector3(0.0, 2.25, -1.92), dark_material)
	_add_visual_box("RearShelfHeader", Vector3(2.84, 0.045, 0.025), Vector3(0.0, 2.54, -1.88), amber_glow)

	# Compact storage units on both ends of the room.
	for side in [-1.0, 1.0]:
		var cabinet_x: float = float(side) * 3.35
		_add_visual_box("SideCabinet_%s" % str(side), Vector3(0.72, 1.18, 0.68), Vector3(cabinet_x, 0.60, -2.05), dark_material)
		_add_visual_box("SideCabinetDoor_%s" % str(side), Vector3(0.62, 0.92, 0.035), Vector3(cabinet_x, 0.61, -1.69), wall_panel_material)
		_add_visual_box("SideCabinetHandle_%s" % str(side), Vector3(0.045, 0.22, 0.045), Vector3(cabinet_x + float(side) * 0.23, 0.61, -1.65), trim_material)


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
	camera.rotation.x = deg_to_rad(-8.0)
	player.add_child(camera)
	add_child(player)


func _create_physical_tools() -> void:
	var positions := [
		Vector3(-1.35, 1.08, -1.38),
		Vector3(-0.88, 1.08, -1.38),
		Vector3(-0.41, 1.08, -1.38),
		Vector3(0.06, 1.08, -1.38),
		Vector3(0.53, 1.08, -1.38),
		Vector3(1.00, 1.08, -1.38),
		Vector3(1.43, 1.08, -1.38)
	]
	for index in range(DATA.TOOLS.size()):
		var tool: Dictionary = DATA.TOOLS[index]
		_add_physical_tool(str(tool["id"]), positions[index], Color(str(tool["color"])))



func _add_physical_tool(tool_id: String, tool_position: Vector3, tool_color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = "Tool_" + tool_id
	body.position = tool_position
	body.add_to_group("appraisal_tool")
	body.set_meta("tool_id", tool_id)

	var chassis := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.34, 0.075, 0.28)
	chassis.mesh = box
	chassis.position = Vector3(0.0, 0.025, 0.0)
	chassis.material_override = _material(Color("#18272f"), 0.42, 0.38)
	body.add_child(chassis)
	_add_tool_detail(body, tool_id, tool_color)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.38, 0.16, 0.32)
	collision.shape = shape
	body.add_child(collision)

	var label := Label3D.new()
	label.text = _tool_name(tool_id)
	label.font_size = 22
	label.pixel_size = 0.0038
	label.position = Vector3(0.0, 0.24, 0.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("#e6f4f0")
	body.add_child(label)
	add_child(body)


func _add_tool_detail(parent: Node3D, tool_id: String, tool_color: Color) -> void:
	var accent := _emissive_material(tool_color.lightened(0.18), 1.35)
	var tool_material := _material(tool_color, 0.45, 0.32)
	var dark := _material(Color("#101a21"), 0.48, 0.32)
	match tool_id:
		"loupe":
			_add_tool_box(parent, Vector3(0.12, 0.035, 0.10), Vector3(0.02, 0.075, 0.015), tool_material)
			_add_tool_box(parent, Vector3(0.035, 0.025, 0.15), Vector3(-0.09, 0.09, 0.09), _material(Color("#9eb2b4"), 0.55, 0.3))
			_add_tool_cylinder(parent, 0.075, 0.035, Vector3(0.055, 0.105, -0.035), accent)
		"uv":
			_add_tool_box(parent, Vector3(0.23, 0.035, 0.13), Vector3(0.0, 0.078, 0.0), dark)
			_add_tool_box(parent, Vector3(0.19, 0.018, 0.035), Vector3(0.0, 0.105, -0.04), accent)
		"scale":
			_add_tool_box(parent, Vector3(0.25, 0.025, 0.19), Vector3(0.0, 0.078, 0.015), tool_material)
			_add_tool_box(parent, Vector3(0.10, 0.045, 0.035), Vector3(0.0, 0.105, -0.105), accent)
		"spectrometer":
			_add_tool_box(parent, Vector3(0.24, 0.065, 0.18), Vector3(0.0, 0.105, 0.0), tool_material)
			_add_tool_box(parent, Vector3(0.12, 0.012, 0.065), Vector3(0.0, 0.143, -0.035), accent)
		"diagnostic":
			_add_tool_box(parent, Vector3(0.25, 0.065, 0.19), Vector3(0.0, 0.105, 0.0), tool_material)
			for index in range(3):
				_add_tool_cylinder(parent, 0.018, 0.014, Vector3(-0.07 + float(index) * 0.07, 0.145, -0.06), accent)
		"registry":
			_add_tool_box(parent, Vector3(0.20, 0.035, 0.17), Vector3(0.0, 0.08, 0.0), tool_material)
			_add_tool_box(parent, Vector3(0.025, 0.12, 0.035), Vector3(-0.085, 0.15, -0.04), accent)
			_add_tool_box(parent, Vector3(0.025, 0.12, 0.035), Vector3(0.085, 0.15, -0.04), accent)
			_add_tool_box(parent, Vector3(0.19, 0.025, 0.035), Vector3(0.0, 0.21, -0.04), accent)
		"hazard":
			_add_tool_box(parent, Vector3(0.23, 0.035, 0.17), Vector3(0.0, 0.08, 0.0), dark)
			_add_tool_cylinder(parent, 0.055, 0.055, Vector3(0.0, 0.13, -0.015), accent)
			_add_tool_box(parent, Vector3(0.15, 0.018, 0.025), Vector3(0.0, 0.13, 0.07), tool_material)


func _add_tool_box(parent: Node3D, size: Vector3, local_position: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = local_position
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)


func _add_tool_cylinder(parent: Node3D, radius: float, height: float, local_position: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	mesh_instance.position = local_position
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)


func _create_customer_item(item_data: Dictionary) -> RigidBody3D:
	var item := RigidBody3D.new()
	item.name = "Collateral_" + str(item_data["id"])
	item.add_to_group("grabbable")
	item.position = Vector3(0.12, 1.20, -0.72)
	item.mass = 0.8
	item.gravity_scale = 0.0
	item.freeze = true
	item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	item.set_meta("display_name", str(item_data["name"]))

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = _item_mesh(str(item_data["shape"]))
	mesh_instance.material_override = _material(Color(str(item_data["color"])), 0.55, 0.32)
	item.add_child(mesh_instance)

	var detail := MeshInstance3D.new()
	var detail_mesh := BoxMesh.new()
	detail_mesh.size = Vector3(0.18, 0.025, 0.025)
	detail.mesh = detail_mesh
	detail.position = Vector3(0.0, 0.09, 0.18)
	detail.material_override = _material(Color("#15262d"), 0.3, 0.25)
	item.add_child(detail)

	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(0.48, 0.22, 0.48)
	collision.shape = collision_shape
	item.add_child(collision)
	add_child(item)
	return item


func _item_mesh(shape_name: String) -> Mesh:
	match shape_name:
		"cylinder":
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.22
			cylinder.bottom_radius = 0.22
			cylinder.height = 0.16
			return cylinder
		"sphere":
			var sphere := SphereMesh.new()
			sphere.radius = 0.22
			sphere.height = 0.44
			return sphere
		"capsule":
			var capsule := CapsuleMesh.new()
			capsule.radius = 0.18
			capsule.height = 0.62
			return capsule
		_:
			var box := BoxMesh.new()
			box.size = Vector3(0.50, 0.16, 0.42)
			return box


func _create_customer_visual(customer: Dictionary, is_inspector: bool = false) -> Node3D:
	var figure := Node3D.new()
	figure.name = "VisitorVisual"
	figure.position = Vector3(0.0, 0.0, -3.15)

	var outfit_color := Color("#a83e4c") if is_inspector else Color(str(customer.get("color", "#6b7e88")))
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.31
	torso_mesh.height = 1.25
	torso.mesh = torso_mesh
	torso.position = Vector3(0.0, 0.82, 0.0)
	torso.material_override = _material(outfit_color, 0.05, 0.82)
	figure.add_child(torso)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.62, 0.0)
	head.material_override = _material(Color("#b98e78"), 0.0, 0.95)
	figure.add_child(head)

	var visor := MeshInstance3D.new()
	var visor_mesh := BoxMesh.new()
	visor_mesh.size = Vector3(0.38, 0.07, 0.16)
	visor.mesh = visor_mesh
	visor.position = Vector3(0.0, 1.64, -0.17)
	visor.material_override = _material(Color("#18242c") if not is_inspector else Color("#dc6464"), 0.5, 0.2)
	figure.add_child(visor)

	var nameplate := Label3D.new()
	nameplate.text = str(DATA.INSPECTOR["name"]) if is_inspector else str(customer["name"])
	nameplate.font_size = 28
	nameplate.pixel_size = 0.005
	nameplate.position = Vector3(0.0, 2.05, 0.0)
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.modulate = Color("#ffe4a8") if is_inspector else Color("#e5f0f3")
	figure.add_child(nameplate)

	add_child(figure)
	return figure


func _create_pixel_pass() -> void:
	var pixel_layer := CanvasLayer.new()
	pixel_layer.name = "WorldPixelPass"
	pixel_layer.layer = 5
	add_child(pixel_layer)

	var pixel_rect := ColorRect.new()
	pixel_rect.name = "PixelationOverlay"
	pixel_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pixel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pixel_material := ShaderMaterial.new()
	pixel_material.shader = PIXEL_SHADER
	pixel_material.set_shader_parameter("pixel_size", 3.0)
	pixel_material.set_shader_parameter("color_steps", 32.0)
	pixel_rect.material = pixel_material
	pixel_layer.add_child(pixel_rect)


func _create_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameUI"
	layer.layer = 10
	add_child(layer)

	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = _create_ui_theme()
	layer.add_child(ui_root)

	_create_top_bar()
	_create_customer_panel()
	_create_inventory_panel()
	_create_tools_panel()
	_create_appraisal_panel()


func _panel(position: Vector2, size: Vector2, parent: Control = null) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.position = position
	panel.size = size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _panel_style())
	(ui_root if parent == null else parent).add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	return box



func _create_ui_theme() -> Theme:
	var theme := Theme.new()
	theme.set_color("font_color", "Button", Color("#dcece8"))
	theme.set_color("font_hover_color", "Button", Color("#ffffff"))
	theme.set_color("font_pressed_color", "Button", Color("#a8fff0"))
	theme.set_color("font_disabled_color", "Button", Color("#71838a"))
	theme.set_font_size("font_size", "Button", 13)
	theme.set_stylebox("normal", "Button", _button_style(Color("#263942"), Color("#536f78")))
	theme.set_stylebox("hover", "Button", _button_style(Color("#35535a"), Color("#72d6c6")))
	theme.set_stylebox("pressed", "Button", _button_style(Color("#172b32"), Color("#72d6c6")))
	theme.set_stylebox("disabled", "Button", _button_style(Color("#202b31"), Color("#3d4d54")))
	theme.set_stylebox("focus", "Button", _button_style(Color("#263942"), Color("#9ce9dc")))
	theme.set_color("font_color", "OptionButton", Color("#dcece8"))
	theme.set_color("font_color", "SpinBox", Color("#f0f5f2"))
	return theme


func _button_style(background_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	return style


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#e60b1420")
	style.border_color = Color("#536875")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _label(text: String, font_size: int = 14, color: Color = Color("#dce8ed")) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _create_top_bar() -> void:
	var box := _panel(Vector2(16, 12), Vector2(1248, 48))
	var row := HBoxContainer.new()
	box.add_child(row)

	var brand := _label("TRYHARD  /  PAWN OFFICE", 18, Color("#72d6c6"))
	row.add_child(brand)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	day_label = _label("ДЕНЬ 01", 14, Color("#9fb3c0"))
	row.add_child(day_label)
	clock_label = _label("09:00", 18, Color("#ffffff"))
	row.add_child(clock_label)
	cash_label = _label("КАССА  5 000 ₡", 14, Color("#e8c27d"))
	row.add_child(cash_label)


func _create_customer_panel() -> void:
	var box := _panel(Vector2(16, 72), Vector2(282, 300))
	box.add_child(_label("ТЕКУЩИЙ ПОСЕТИТЕЛЬ", 12, Color("#72d6c6")))
	customer_name_label = _label("Ожидаем первого клиента", 21)
	box.add_child(customer_name_label)
	customer_job_label = _label("Ломбард открылся в 09:00", 12, Color("#a6bac5"))
	box.add_child(customer_job_label)
	customer_traits_label = _label("Характер: —", 12, Color("#d7c18e"))
	box.add_child(customer_traits_label)
	customer_motive_label = _label("Мотив: —", 13)
	box.add_child(customer_motive_label)
	customer_dialogue_label = _label("Первый посетитель появится по расписанию.", 13, Color("#c2d0d7"))
	box.add_child(customer_dialogue_label)
	customer_ask_label = _label("Запрос: —", 15, Color("#e8c27d"))
	box.add_child(customer_ask_label)
	queue_label = _label("Очередь: 0", 12, Color("#91a7b5"))
	box.add_child(queue_label)


func _create_inventory_panel() -> void:
	var box := _panel(Vector2(16, 382), Vector2(282, 294))
	box.add_child(_label("ЗАЛОГИ И ТАЙНИК", 12, Color("#72d6c6")))
	box.add_child(_label("Выбери принятый предмет:", 12, Color("#a6bac5")))
	inventory_option = OptionButton.new()
	inventory_option.custom_minimum_size.y = 34
	inventory_option.item_selected.connect(_on_inventory_selected)
	box.add_child(inventory_option)

	stash_button = Button.new()
	stash_button.text = "Спрятать выбранный залог"
	stash_button.pressed.connect(_stash_selected)
	box.add_child(stash_button)

	retrieve_button = Button.new()
	retrieve_button.text = "Достать из тайника"
	retrieve_button.pressed.connect(_retrieve_selected)
	box.add_child(retrieve_button)

	stash_info_label = _label("Тайник: 0 / %d" % DATA.STASH_CAPACITY, 13, Color("#d7c18e"))
	box.add_child(stash_info_label)

	var note := _label("Проверяющий приходит в 12:30. Видимая контрабанда будет изъята.", 12, Color("#e59a83"))
	box.add_child(note)


func _create_tools_panel() -> void:
	var box := _panel(Vector2(312, 535), Vector2(626, 141))
	box.add_child(_label("ИНСТРУМЕНТЫ ОЦЕНЩИКА  ·  Нажми кнопку или кликни по прибору на столе", 12, Color("#72d6c6")))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)

	for tool_data in DATA.TOOLS:
		var button := Button.new()
		button.text = str(tool_data["name"])
		button.custom_minimum_size = Vector2(138, 34)
		button.pressed.connect(apply_appraisal_tool.bind(str(tool_data["id"])))
		grid.add_child(button)
		tool_buttons[str(tool_data["id"])] = button


func _create_appraisal_panel() -> void:
	var box := _panel(Vector2(954, 72), Vector2(310, 604))
	box.add_child(_label("ОЦЕНКА ПРЕДМЕТА", 12, Color("#72d6c6")))
	item_name_label = _label("Предмет не получен", 17)
	box.add_child(item_name_label)
	value_label = _label("— – — ₡", 25, Color("#72d6c6"))
	box.add_child(value_label)
	risk_label = _label("Скрытые свойства не проверены.", 12, Color("#d7c18e"))
	box.add_child(risk_label)

	var evidence_title := _label("РЕЗУЛЬТАТЫ ПРОВЕРОК", 11, Color("#a6bac5"))
	box.add_child(evidence_title)
	evidence_label = RichTextLabel.new()
	evidence_label.bbcode_enabled = true
	evidence_label.fit_content = false
	evidence_label.custom_minimum_size = Vector2(0, 160)
	evidence_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	evidence_label.add_theme_color_override("default_color", Color("#dce8ed"))
	evidence_label.add_theme_font_size_override("normal_font_size", 12)
	box.add_child(evidence_label)

	box.add_child(HSeparator.new())
	box.add_child(_label("ТВОЁ ПРЕДЛОЖЕНИЕ ПО ЗАЙМУ", 11, Color("#a6bac5")))
	offer_spin = SpinBox.new()
	offer_spin.min_value = 50
	offer_spin.max_value = 5000
	offer_spin.step = 25
	offer_spin.value = 500
	offer_spin.suffix = " ₡"
	box.add_child(offer_spin)

	var offer_button := Button.new()
	offer_button.text = "Предложить сумму"
	offer_button.custom_minimum_size.y = 36
	offer_button.pressed.connect(_make_offer)
	box.add_child(offer_button)

	counter_button = Button.new()
	counter_button.text = "Принять встречное предложение"
	counter_button.disabled = true
	counter_button.pressed.connect(_accept_counter_offer)
	box.add_child(counter_button)

	status_label = _label(status_message, 12, Color("#e8c27d"))
	status_label.custom_minimum_size.y = 38
	box.add_child(status_label)

	next_day_button = Button.new()
	next_day_button.text = "Начать следующий день"
	next_day_button.visible = false
	next_day_button.pressed.connect(_start_next_day)
	box.add_child(next_day_button)


func _arrive_customer(customer: Dictionary) -> void:
	if current_customer.is_empty():
		_activate_customer(customer)
	else:
		waiting_customers.append(customer)
		_update_queue_ui()
		_set_status("%s вошёл и ожидает своей очереди." % str(customer["name"]))


func _activate_customer(customer: Dictionary) -> void:
	current_customer = customer.duplicate(true)
	current_item = DATA.ITEMS[str(current_customer["item_id"])].duplicate(true)
	discovered.clear()
	counter_offer = 0
	counter_button.disabled = true

	if is_instance_valid(current_item_node):
		current_item_node.queue_free()
	current_item_node = _create_customer_item(current_item)

	if is_instance_valid(npc_visual):
		npc_visual.queue_free()
	npc_visual = _create_customer_visual(current_customer)

	offer_spin.value = int(current_customer["ask"]) * 0.6
	_update_customer_ui()
	_update_appraisal_ui()
	_update_tool_buttons()
	_update_queue_ui()
	_set_status("%s подошёл к стойке." % str(current_customer["name"]))


func _finish_customer(message: String) -> void:
	var player := get_node_or_null("ShopkeeperView")
	if player != null:
		player.call("force_release_for_transaction")
	if is_instance_valid(current_item_node):
		current_item_node.queue_free()
	current_item_node = null
	current_item.clear()
	current_customer.clear()
	discovered.clear()
	counter_offer = 0
	counter_button.disabled = true

	if is_instance_valid(npc_visual):
		npc_visual.queue_free()
	npc_visual = null

	_set_status(message)
	if not waiting_customers.is_empty():
		var next_customer: Dictionary = waiting_customers.pop_front()
		_activate_customer(next_customer)
	else:
		_update_customer_ui()
		_update_appraisal_ui()
	_update_tool_buttons()
	_update_queue_ui()


func apply_appraisal_tool(tool_id: String) -> void:
	if current_customer.is_empty() or current_item.is_empty():
		_set_status("Сейчас некому оценивать предмет.")
		return
	if discovered.has(tool_id):
		_set_status("Этот инструмент уже использован для текущего предмета.")
		return

	var checks: Dictionary = current_item.get("checks", {})
	var finding: Dictionary = checks.get(tool_id, {
		"text": "Тест завершён. Особенностей, которые этот прибор способен выявить, не обнаружено.",
		"factor": 1.0,
		"risk": ""
	})
	discovered[tool_id] = finding.duplicate(true)
	_update_appraisal_ui()
	_update_tool_buttons()

	_set_status("%s: проверка завершена." % _tool_name(tool_id))


func _calculate_value_range() -> Vector2i:
	if current_item.is_empty():
		return Vector2i.ZERO

	var modifier := 1.0
	for tool_id in discovered:
		var finding: Dictionary = discovered[tool_id]
		modifier *= float(finding.get("factor", 1.0))

	var base_low := float(current_item["market_low"]) * modifier
	var base_high := float(current_item["market_high"]) * modifier
	var uncertainty := maxf(0.12, 0.58 - discovered.size() * 0.065)
	var low := int(round(base_low * (1.0 - uncertainty)))
	var high := int(round(base_high * (1.0 + uncertainty)))
	return Vector2i(maxi(50, low), maxi(low + 50, high))


func _make_offer() -> void:
	if current_customer.is_empty():
		_set_status("Сначала дождись клиента.")
		return
	var amount := int(offer_spin.value)
	var minimum := int(current_customer["minimum_offer"])
	if amount > cash:
		_set_status("В кассе недостаточно денег для такого займа.")
		return

	if amount >= minimum:
		_complete_deal(amount)
	elif amount >= int(float(minimum) * float(current_customer["flexibility"])):
		counter_offer = minimum
		counter_button.text = "Принять встречное: %s ₡" % _format_money(counter_offer)
		counter_button.disabled = false
		_set_status("%s торгуется и просит %s ₡." % [str(current_customer["name"]), _format_money(counter_offer)])
	else:
		_finish_customer("%s отказался от предложения и ушёл." % str(current_customer["name"]))


func _accept_counter_offer() -> void:
	if counter_offer <= 0 or current_customer.is_empty():
		return
	if counter_offer > cash:
		_set_status("Для встречного предложения не хватает денег.")
		return
	_complete_deal(counter_offer)


func _complete_deal(amount: int) -> void:
	if current_item.is_empty():
		return

	var player := get_node_or_null("ShopkeeperView")
	if player != null:
		player.call("force_release_for_transaction")

	cash -= amount
	var contraband_known := false
	for tool_id in discovered:
		var finding: Dictionary = discovered[tool_id]
		var risk_text := str(finding.get("risk", "")).to_lower()
		if risk_text.contains("запрещ") or risk_text.contains("украден") or risk_text.contains("военн") or risk_text.contains("корпоративн") or risk_text.contains("ограниченного оборота"):
			contraband_known = true
	var item_record := {
		"item_id": str(current_item["id"]),
		"name": str(current_item["name"]),
		"contraband": bool(current_item["contraband"]),
		"flagged": contraband_known,
		"stashed": false,
		"loan_amount": amount,
		"day": day_number,
		"node": current_item_node
	}

	if is_instance_valid(current_item_node):
		current_item_node.freeze = true
		current_item_node.gravity_scale = 0.0
		current_item_node.collision_layer = 0
		current_item_node.collision_mask = 0
		current_item_node.position = Vector3(-1.20 + float(shop_inventory.size() % 5) * 0.48, 1.36, -1.95)
	shop_inventory.append(item_record)
	current_item_node = null

	var customer_name := str(current_customer["name"])
	_update_cash_ui()
	_update_inventory_ui()
	_finish_customer("Сделка с %s заключена за %s ₡. Залог принят." % [customer_name, _format_money(amount)])


func _run_inspection() -> void:
	inspector_processed = true
	if is_instance_valid(inspector_visual):
		inspector_visual.queue_free()
	inspector_visual = _create_customer_visual({}, true)

	var confiscated := PackedStringArray()
	for index in range(shop_inventory.size() - 1, -1, -1):
		var record: Dictionary = shop_inventory[index]
		if bool(record["contraband"]) and not bool(record["stashed"]):
			confiscated.append(str(record["name"]))
			var node: Variant = record.get("node")
			if is_instance_valid(node):
				(node as Node).queue_free()
			shop_inventory.remove_at(index)

	var fine := confiscated.size() * 150
	cash = maxi(0, cash - fine)

	if confiscated.is_empty():
		_set_status("%s: видимой контрабанды не обнаружено. Тайник не проверяли." % str(DATA.INSPECTOR["name"]))
	else:
		_set_status("%s изъял: %s. Штраф: %s ₡." % [str(DATA.INSPECTOR["name"]), ", ".join(confiscated), _format_money(fine)])

	_update_cash_ui()
	_update_inventory_ui()
	_update_inspector_status()
	if is_instance_valid(inspector_visual):
		get_tree().create_timer(8.0).timeout.connect(_remove_inspector_visual)


func _remove_inspector_visual() -> void:
	if is_instance_valid(inspector_visual):
		inspector_visual.queue_free()
	inspector_visual = null


func _stash_selected() -> void:
	var index := inventory_option.selected
	if index < 0 or index >= shop_inventory.size():
		_set_status("Нет выбранного залога.")
		return

	var record: Dictionary = shop_inventory[index]
	if bool(record["stashed"]):
		_set_status("Этот предмет уже находится в тайнике.")
		return

	var stash_count := 0
	for item_record in shop_inventory:
		if bool(item_record["stashed"]):
			stash_count += 1
	if stash_count >= DATA.STASH_CAPACITY:
		_set_status("Тайник заполнен. Максимум: %d предмета." % DATA.STASH_CAPACITY)
		return

	record["stashed"] = true
	var node: Variant = record.get("node")
	if is_instance_valid(node):
		(node as Node3D).visible = false
	shop_inventory[index] = record
	_update_inventory_ui()
	_set_status("%s спрятан в тайнике." % str(record["name"]))


func _retrieve_selected() -> void:
	var index := inventory_option.selected
	if index < 0 or index >= shop_inventory.size():
		_set_status("Нет выбранного залога.")
		return

	var record: Dictionary = shop_inventory[index]
	if not bool(record["stashed"]):
		_set_status("Этот предмет не находится в тайнике.")
		return

	record["stashed"] = false
	var node: Variant = record.get("node")
	if is_instance_valid(node):
		(node as Node3D).visible = true
		(node as Node3D).position = Vector3(-1.20 + float(index % 5) * 0.48, 1.36, -1.95)
	shop_inventory[index] = record
	_update_inventory_ui()
	_set_status("%s извлечён из тайника. Теперь он виден проверяющему." % str(record["name"]))


func _on_inventory_selected(_index: int) -> void:
	_update_inventory_ui()


func _update_inventory_ui() -> void:
	if not is_instance_valid(inventory_option):
		return

	var previous_index := inventory_option.selected
	inventory_option.clear()
	var stash_count := 0
	for index in range(shop_inventory.size()):
		var record: Dictionary = shop_inventory[index]
		var prefix := "[ТАЙНИК] " if bool(record["stashed"]) else ""
		var warning := "  ·  ЕСТЬ ПОДОЗРЕНИЯ" if bool(record.get("flagged", false)) else ""
		inventory_option.add_item(prefix + str(record["name"]) + warning)
		if bool(record["stashed"]):
			stash_count += 1

	if not shop_inventory.is_empty():
		inventory_option.select(clampi(previous_index, 0, shop_inventory.size() - 1))
	stash_info_label.text = "Тайник: %d / %d   ·   Залогов: %d" % [stash_count, DATA.STASH_CAPACITY, shop_inventory.size()]

	var has_selection := not shop_inventory.is_empty()
	stash_button.disabled = not has_selection
	retrieve_button.disabled = not has_selection
	if has_selection:
		var selected: Dictionary = shop_inventory[inventory_option.selected]
		stash_button.disabled = bool(selected["stashed"])
		retrieve_button.disabled = not bool(selected["stashed"])
		stash_button.text = "Спрятать выбранный залог"
		retrieve_button.text = "Достать из тайника"


func _close_day() -> void:
	if day_closed:
		return
	day_closed = true
	waiting_customers.clear()
	if not current_customer.is_empty():
		_finish_customer("Ломбард закрылся. Клиенту предложено вернуться завтра.")
	next_day_button.visible = true
	_set_status("День %d завершён. Касса: %s ₡. Нажми «Начать следующий день»." % [day_number, _format_money(cash)])


func _start_next_day() -> void:
	day_number += 1
	day_minute = 0.0
	day_closed = false
	next_customer_index = 0
	inspector_processed = false
	waiting_customers.clear()
	if is_instance_valid(inspector_visual):
		inspector_visual.queue_free()
	inspector_visual = null
	next_day_button.visible = false
	_update_time_ui()
	_update_queue_ui()
	_set_status("Новый рабочий день. Первый посетитель придёт в 09:05.")


func _update_all_ui() -> void:
	_update_time_ui()
	_update_cash_ui()
	_update_customer_ui()
	_update_appraisal_ui()
	_update_queue_ui()
	_update_inventory_ui()
	_update_tool_buttons()


func _update_time_ui() -> void:
	if not is_instance_valid(clock_label):
		return
	var total_minutes := DAY_START_HOUR * 60 + int(day_minute)
	var hour := int(total_minutes / 60)
	var minute := total_minutes % 60
	day_label.text = "ДЕНЬ %02d" % day_number
	clock_label.text = "%02d:%02d" % [hour, minute]


func _update_cash_ui() -> void:
	if is_instance_valid(cash_label):
		cash_label.text = "КАССА  %s ₡" % _format_money(cash)


func _update_customer_ui() -> void:
	if current_customer.is_empty():
		customer_name_label.text = "Ожидаем посетителя"
		customer_job_label.text = "Сейчас никого нет у стойки."
		customer_traits_label.text = "Характер: —"
		customer_motive_label.text = "Мотив: —"
		customer_dialogue_label.text = "Следующий клиент придёт по расписанию."
		customer_ask_label.text = "Запрос: —"
		return

	customer_name_label.text = str(current_customer["name"])
	customer_job_label.text = str(current_customer["job"])
	customer_traits_label.text = "%s  ·  Знание предмета: %s" % [str(current_customer["traits"]), str(current_customer["knowledge"])]
	customer_motive_label.text = "Мотив: " + str(current_customer["motive"])
	customer_dialogue_label.text = str(current_customer["dialogue"])
	customer_ask_label.text = "Просит: %s ₡" % _format_money(int(current_customer["ask"]))


func _update_appraisal_ui() -> void:
	if current_item.is_empty():
		item_name_label.text = "Предмет не получен"
		value_label.text = "—"
		risk_label.text = "Скрытые свойства не проверены."
		evidence_label.text = "Дождись посетителя, возьми предмет и используй инструменты на столе."
		return

	item_name_label.text = "%s  ·  %s" % [str(current_item["name"]), str(current_item["category"])]
	var value_range := _calculate_value_range()
	value_label.text = "%s – %s ₡" % [_format_money(value_range.x), _format_money(value_range.y)]

	var risks := PackedStringArray()
	for tool_id in discovered:
		var finding: Dictionary = discovered[tool_id]
		var risk_text := str(finding.get("risk", ""))
		if not risk_text.is_empty():
			risks.append(risk_text)
	risk_label.text = "Найдено проверок: %d / %d\n%s" % [
		discovered.size(),
		DATA.TOOLS.size(),
		"Риски: " + "; ".join(risks) if not risks.is_empty() else "Пока явных предупреждений нет."
	]

	var lines := PackedStringArray()
	if discovered.is_empty():
		lines.append("От клиента: " + str(current_item.get("description", "")))
		lines.append("Пока доступна только первичная оценка. Выбери инструмент.")
	else:
		for tool_data in DATA.TOOLS:
			var tool_id := str(tool_data["id"])
			if discovered.has(tool_id):
				var finding: Dictionary = discovered[tool_id]
				lines.append("[b]%s[/b]\n%s" % [_tool_name(tool_id), str(finding["text"])])
	evidence_label.text = "\n\n".join(lines)


func _update_tool_buttons() -> void:
	for tool_data in DATA.TOOLS:
		var tool_id := str(tool_data["id"])
		if tool_buttons.has(tool_id):
			var button: Button = tool_buttons[tool_id]
			button.disabled = discovered.has(tool_id) or current_item.is_empty()
			button.text = ("✓ " if discovered.has(tool_id) else "") + _tool_name(tool_id)


func _update_queue_ui() -> void:
	if not is_instance_valid(queue_label):
		return
	var next_visit := "посетителей больше нет"
	if next_customer_index < DATA.CUSTOMERS.size():
		var next_arrival := int(DATA.CUSTOMERS[next_customer_index]["arrival_minute"])
		next_visit = "следующий в %02d:%02d" % [DAY_START_HOUR + int(next_arrival / 60), next_arrival % 60]
	queue_label.text = "В очереди: %d   ·   %s" % [waiting_customers.size(), next_visit]


func _update_inspector_status() -> void:
	if is_instance_valid(stash_info_label):
		var stash_count := 0
		for record in shop_inventory:
			if bool(record["stashed"]):
				stash_count += 1
		stash_info_label.text = "Тайник: %d / %d   ·   Залогов: %d" % [stash_count, DATA.STASH_CAPACITY, shop_inventory.size()]


func _set_status(message: String) -> void:
	status_message = message
	if is_instance_valid(status_label):
		status_label.text = message


func _tool_name(tool_id: String) -> String:
	for tool_data in DATA.TOOLS:
		if str(tool_data["id"]) == tool_id:
			return str(tool_data["name"])
	return tool_id


func _format_money(amount: int) -> String:
	var raw := str(amount)
	var output := ""
	var count := 0
	for index in range(raw.length() - 1, -1, -1):
		output = raw[index] + output
		count += 1
		if count % 3 == 0 and index > 0:
			output = " " + output
	return output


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



func _add_visual_box(box_name: String, size: Vector3, box_position: Vector3, box_material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = box_name
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = box_position
	mesh_instance.material_override = box_material
	add_child(mesh_instance)
	return mesh_instance


func _emissive_material(color: Color, energy: float) -> StandardMaterial3D:
	var result := _material(color, 0.0, 0.42)
	result.emission_enabled = true
	result.emission = color
	result.emission_energy_multiplier = energy
	return result


func _material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metallic
	result.roughness = roughness
	return result
