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


func _ready() -> void:
	camera = get_node("Camera3D") as Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and held_item != null:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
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
		return

	var candidate: Object = hit.get("collider")
	if candidate is Node and (candidate as Node).is_in_group("appraisal_tool"):
		var tool_id := str((candidate as Node).get_meta("tool_id", ""))
		get_parent().call("apply_appraisal_tool", tool_id)
		return

	if candidate is RigidBody3D and (candidate as RigidBody3D).is_in_group("grabbable"):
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


func force_release_for_transaction() -> void:
	if not is_instance_valid(held_item):
		held_item = null
		return
	var released_item := held_item
	held_item = null
	released_item.collision_layer = saved_collision_layer
	released_item.collision_mask = saved_collision_mask
	released_item.gravity_scale = 1.0
	released_item.freeze = false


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


func _inspect_target() -> void:
	if is_instance_valid(held_item):
		get_parent().call("_set_status", "Предмет в руках: %s. Положи его и выбери инструмент." % str(held_item.get_meta("display_name", held_item.name)))
		return

	var hit := _raycast_from_mouse()
	if hit.is_empty():
		return
	var target: Object = hit.get("collider")
	if target is RigidBody3D and (target as RigidBody3D).is_in_group("grabbable"):
		get_parent().call("_set_status", "Предмет: %s. Зажми ЛКМ, чтобы взять." % str((target as RigidBody3D).get_meta("display_name", target.name)))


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
