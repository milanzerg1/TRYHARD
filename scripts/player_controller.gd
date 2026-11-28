extends CharacterBody3D

const LOOK_SENSITIVITY := 0.0024
const MIN_PITCH := deg_to_rad(-58.0)
const MAX_PITCH := deg_to_rad(42.0)
const MAX_PICK_DISTANCE := 5.0
const MIN_HOLD_DISTANCE := 1.15
const MAX_HOLD_DISTANCE := 4.2
const HOLD_DISTANCE_STEP := 0.18

var camera: Camera3D
var held_item: RigidBody3D
var pitch := 0.0
var hold_distance := 2.65
var saved_collision_layer := 1
var saved_collision_mask := 1
var status_label: Label


func _ready() -> void:
	camera = get_node("Camera3D") as Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_create_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_ESCAPE:
				_toggle_mouse_capture()
				get_viewport().set_input_as_handled()
				return

			if held_item != null:
				match key_event.keycode:
					KEY_Q:
						held_item.rotate_object_local(Vector3.UP, deg_to_rad(-15.0))
					KEY_E:
						held_item.rotate_object_local(Vector3.UP, deg_to_rad(15.0))
					KEY_F:
						held_item.rotate_object_local(Vector3.RIGHT, PI)
				get_viewport().set_input_as_handled()

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		rotate_y(-motion.relative.x * LOOK_SENSITIVITY)
		pitch = clampf(pitch - motion.relative.y * LOOK_SENSITIVITY, MIN_PITCH, MAX_PITCH)
		camera.rotation.x = pitch

	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and mouse_event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
			return

		match mouse_event.button_index:
			MOUSE_BUTTON_LEFT:
				if mouse_event.pressed and held_item == null:
					_try_pick_up()
				elif not mouse_event.pressed and held_item != null:
					_drop_item()
			MOUSE_BUTTON_RIGHT:
				if mouse_event.pressed:
					_inspect_target()
			MOUSE_BUTTON_WHEEL_UP:
				if mouse_event.pressed and held_item != null:
					hold_distance = maxf(MIN_HOLD_DISTANCE, hold_distance - HOLD_DISTANCE_STEP)
			MOUSE_BUTTON_WHEEL_DOWN:
				if mouse_event.pressed and held_item != null:
					hold_distance = minf(MAX_HOLD_DISTANCE, hold_distance + HOLD_DISTANCE_STEP)


func _physics_process(delta: float) -> void:
	if is_instance_valid(held_item):
		var forward := -camera.global_basis.z
		var target_position := camera.global_position + forward * hold_distance
		held_item.global_position = held_item.global_position.lerp(
			target_position,
			clampf(delta * 18.0, 0.0, 1.0)
		)


func _try_pick_up() -> void:
	var hit := _raycast_from_view()
	if hit.is_empty():
		_set_status("No object under the reticle.")
		return

	var candidate: Object = hit.get("collider")
	if candidate is RigidBody3D and candidate.is_in_group("grabbable"):
		held_item = candidate as RigidBody3D
		hold_distance = clampf(
			camera.global_position.distance_to(held_item.global_position),
			MIN_HOLD_DISTANCE,
			MAX_HOLD_DISTANCE
		)
		saved_collision_layer = held_item.collision_layer
		saved_collision_mask = held_item.collision_mask
		held_item.freeze = true
		held_item.linear_velocity = Vector3.ZERO
		held_item.angular_velocity = Vector3.ZERO
		held_item.collision_layer = 0
		held_item.collision_mask = 0
		_set_status("Holding: %s  |  Q/E rotate · F flip · wheel distance · release LMB to place" % _item_display_name(held_item))
	else:
		_set_status("This object cannot be picked up.")


func _drop_item() -> void:
	if not is_instance_valid(held_item):
		held_item = null
		return

	var released_item := held_item
	held_item = null
	released_item.collision_layer = saved_collision_layer
	released_item.collision_mask = saved_collision_mask
	released_item.gravity_scale = 1.0
	released_item.freeze = false
	_set_status("Placed: %s" % _item_display_name(released_item))


func _inspect_target() -> void:
	if is_instance_valid(held_item):
		_set_status("In hand: %s. Appraisal tools will be added in the next prototype milestone." % _item_display_name(held_item))
		return

	var hit := _raycast_from_view()
	if hit.is_empty():
		_set_status("Aim at an item and hold the left mouse button to pick it up.")
		return

	var target: Object = hit.get("collider")
	if target is RigidBody3D and target.is_in_group("grabbable"):
		_set_status("Target: %s. Hold LMB to pick up." % _item_display_name(target as RigidBody3D))
	else:
		_set_status("That surface is not an inspectable item.")


func _raycast_from_view() -> Dictionary:
	var origin := camera.global_position
	var direction := -camera.global_basis.z
	var query := PhysicsRayQueryParameters3D.create(
		origin,
		origin + direction * MAX_PICK_DISTANCE
	)
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


func _item_display_name(item: RigidBody3D) -> String:
	return str(item.get_meta("display_name", item.name))


func _toggle_mouse_capture() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "InteractionHUD"
	add_child(layer)

	var reticle := Label.new()
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-8.0, -15.0)
	reticle.size = Vector2(16.0, 30.0)
	reticle.add_theme_color_override("font_color", Color("#b9eee4"))
	reticle.add_theme_font_size_override("font_size", 22)
	layer.add_child(reticle)

	var hints := Label.new()
	hints.text = "LOOK: MOUSE    PICK UP / PLACE: HOLD LMB    ROTATE: Q / E    FLIP: F    DISTANCE: WHEEL    ESC: CURSOR"
	hints.position = Vector2(22.0, 18.0)
	hints.add_theme_color_override("font_color", Color("#a6bac5"))
	hints.add_theme_font_size_override("font_size", 12)
	layer.add_child(hints)

	status_label = Label.new()
	status_label.text = "Aim at the Kestrel M-9 terminal and hold LMB to pick it up."
	status_label.position = Vector2(22.0, 48.0)
	status_label.size = Vector2(900.0, 42.0)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color("#dce8ed"))
	status_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(status_label)


func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message
