extends CharacterBody3D

const MAX_PICK_DISTANCE := 5.0
const MIN_HOLD_DISTANCE := 1.0
const MAX_HOLD_DISTANCE := 5.2
const WHEEL_ROTATION_STEP := deg_to_rad(15.0)

var camera: Camera3D
var held_item: RigidBody3D
var hold_distance := 3.45
var saved_collision_layer := 1
var saved_collision_mask := 1
var status_label: Label


func _ready() -> void:
	camera = get_node("Camera3D") as Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_create_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and held_item != null:
			match key_event.keycode:
				KEY_Q:
					held_item.rotate_object_local(Vector3.UP, deg_to_rad(-15.0))
				KEY_E:
					held_item.rotate_object_local(Vector3.UP, deg_to_rad(15.0))
				KEY_F:
					_flip_held_item()
			get_viewport().set_input_as_handled()

	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		match mouse_event.button_index:
			MOUSE_BUTTON_LEFT:
				if mouse_event.pressed and held_item == null:
					_try_pick_up()
				elif not mouse_event.pressed and held_item != null:
					_drop_item()
			MOUSE_BUTTON_RIGHT:
				if mouse_event.pressed:
					_inspect_target()
			MOUSE_BUTTON_MIDDLE:
				if mouse_event.pressed and held_item != null:
					_flip_held_item()
			MOUSE_BUTTON_WHEEL_UP:
				if mouse_event.pressed and held_item != null:
					if mouse_event.ctrl_pressed:
						hold_distance = maxf(MIN_HOLD_DISTANCE, hold_distance - 0.18)
					else:
						_rotate_held_item(WHEEL_ROTATION_STEP)
			MOUSE_BUTTON_WHEEL_DOWN:
				if mouse_event.pressed and held_item != null:
					if mouse_event.ctrl_pressed:
						hold_distance = minf(MAX_HOLD_DISTANCE, hold_distance + 0.18)
					else:
						_rotate_held_item(-WHEEL_ROTATION_STEP)


func _physics_process(delta: float) -> void:
	if is_instance_valid(held_item):
		var mouse_position := get_viewport().get_mouse_position()
		var ray_origin := camera.project_ray_origin(mouse_position)
		var ray_direction := camera.project_ray_normal(mouse_position)
		var target_position := ray_origin + ray_direction * hold_distance
		held_item.global_position = held_item.global_position.lerp(
			target_position,
			clampf(delta * 22.0, 0.0, 1.0)
		)


func _try_pick_up() -> void:
	var hit := _raycast_from_mouse()
	if hit.is_empty():
		_set_status("No item under the cursor.")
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
		_set_status("Holding: %s  |  Move mouse to drag · wheel rotate · middle click / F flip · release LMB to place" % _item_display_name(held_item))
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
		_set_status("Held item: %s. Appraisal tools will be added next." % _item_display_name(held_item))
		return

	var hit := _raycast_from_mouse()
	if hit.is_empty():
		_set_status("Move the cursor over an item and hold LMB to pick it up.")
		return

	var target: Object = hit.get("collider")
	if target is RigidBody3D and target.is_in_group("grabbable"):
		_set_status("Target: %s. Hold LMB to pick up." % _item_display_name(target as RigidBody3D))
	else:
		_set_status("That surface is not an inspectable item.")


func _raycast_from_mouse() -> Dictionary:
	var mouse_position := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_position)
	var ray_direction := camera.project_ray_normal(mouse_position)
	var query := PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_direction * MAX_PICK_DISTANCE
	)
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


func _rotate_held_item(angle: float) -> void:
	if is_instance_valid(held_item):
		held_item.rotate_object_local(Vector3(0.0, 0.0, 1.0), angle)


func _flip_held_item() -> void:
	if is_instance_valid(held_item):
		held_item.rotate_object_local(Vector3.RIGHT, PI)


func _item_display_name(item: RigidBody3D) -> String:
	return str(item.get_meta("display_name", item.name))


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "InteractionHUD"
	add_child(layer)

	var hints := Label.new()
	hints.text = "AIM: MOUSE    PICK UP / PLACE: HOLD LMB    ROTATE: WHEEL    FLIP: MIDDLE CLICK / F    FINE ROTATE: Q / E"
	hints.position = Vector2(22.0, 18.0)
	hints.add_theme_color_override("font_color", Color("#a6bac5"))
	hints.add_theme_font_size_override("font_size", 12)
	layer.add_child(hints)

	status_label = Label.new()
	status_label.text = "Move the cursor over the Kestrel M-9 terminal and hold LMB to pick it up."
	status_label.position = Vector2(22.0, 48.0)
	status_label.size = Vector2(1000.0, 42.0)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color("#dce8ed"))
	status_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(status_label)


func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message
