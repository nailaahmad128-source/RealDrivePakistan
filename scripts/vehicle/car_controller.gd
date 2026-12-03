extends CharacterBody3D

signal telemetry_changed(speed_kmh: float, rpm: int, gear: String, fuel: float, engine_running: bool)

const MAX_FORWARD_SPEED := 34.0
const MAX_REVERSE_SPEED := 9.0
const ACCELERATION := 12.0
const BRAKING := 25.0
const COAST_DECELERATION := 2.8

var engine_running := false
var gear := "P"
var fuel_liters := 50.0
var vehicle_health := 100.0
var handbrake := false
var headlights_on := false
var speed_kmh := 0.0
var rpm := 0
var _steer_value := 0.0
var _touch_accelerator := false
var _touch_brake := false
var _touch_left := false
var _touch_right := false
var _body_mesh: MeshInstance3D
var _headlight_left: SpotLight3D
var _headlight_right: SpotLight3D
var _camera_anchor: Marker3D

func _ready() -> void:
	_build_vehicle_visuals()
	_load_vehicle_state()

func _build_vehicle_visuals() -> void:
	_body_mesh = MeshInstance3D.new()
	_body_mesh.name = "CarBody"
	var body := BoxMesh.new()
	body.size = Vector3(1.9, 0.58, 4.1)
	_body_mesh.mesh = body
	_body_mesh.position.y = 0.05
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.68, 0.055, 0.045)
	paint.metallic = 0.55
	paint.roughness = 0.27
	_body_mesh.material_override = paint
	add_child(_body_mesh)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.72, 1.95)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 0.65, -0.25)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.07, 0.13, 0.17)
	glass.metallic = 0.25
	glass.roughness = 0.18
	cabin.material_override = glass
	add_child(cabin)

	for x in [-1.0, 1.0]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.36
			wheel_mesh.bottom_radius = 0.36
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, -0.22, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.025, 0.028)
			wheel.material_override = rubber
			add_child(wheel)

	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(1.9, 1.15, 4.1)
	collision.shape = collision_shape
	collision.position.y = 0.0
	add_child(collision)

	_headlight_left = _create_headlight(Vector3(-0.62, 0.1, -2.0))
	_headlight_right = _create_headlight(Vector3(0.62, 0.1, -2.0))
	_camera_anchor = Marker3D.new()
	_camera_anchor.name = "CameraAnchor"
	_camera_anchor.position = Vector3(0, 1.1, 0)
	add_child(_camera_anchor)

func _create_headlight(pos: Vector3) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.position = pos
	light.rotation_degrees.y = 180
	light.light_color = Color(1.0, 0.93, 0.75)
	light.light_energy = 0.0
	light.spot_range = 30.0
	light.spot_angle = 34.0
	add_child(light)
	return light

func _physics_process(delta: float) -> void:
	_handle_keyboard_actions()
	var accelerate := Input.is_action_pressed("accelerate") or _touch_accelerator
	var brake := Input.is_action_pressed("brake") or _touch_brake
	var left := Input.is_action_pressed("steer_left") or _touch_left
	var right := Input.is_action_pressed("steer_right") or _touch_right

	var forward := -global_transform.basis.z
	var forward_speed := velocity.dot(forward)
	var target_speed := forward_speed

	if engine_running and fuel_liters > 0.0 and vehicle_health > 0.0 and not handbrake:
		if gear == "D" and accelerate:
			target_speed = move_toward(forward_speed, MAX_FORWARD_SPEED, ACCELERATION * delta)
		elif gear == "R" and accelerate:
			target_speed = move_toward(forward_speed, -MAX_REVERSE_SPEED, ACCELERATION * 0.55 * delta)
		elif brake:
			target_speed = move_toward(forward_speed, 0.0, BRAKING * delta)
		else:
			target_speed = move_toward(forward_speed, 0.0, COAST_DECELERATION * delta)
	else:
		target_speed = move_toward(forward_speed, 0.0, (BRAKING if handbrake or gear == "P" else COAST_DECELERATION) * delta)

	var steer_axis := float(right) - float(left)
	_steer_value = move_toward(_steer_value, steer_axis, 2.5 * delta)
	if abs(target_speed) > 0.5:
		rotate_y(-_steer_value * delta * 1.35 * clamp(abs(target_speed) / 8.0, 0.2, 1.0))

	forward = -global_transform.basis.z
	velocity.x = forward.x * target_speed
	velocity.z = forward.z * target_speed
	velocity.y -= 22.0 * delta
	move_and_slide()
	if is_on_floor():
		velocity.y = 0.0
		if global_position.y < 0.55:
			global_position.y = 0.55

	speed_kmh = abs(target_speed) * 3.6
	rpm = 750
	if engine_running:
		rpm += int(clamp(abs(target_speed) / MAX_FORWARD_SPEED, 0.0, 1.0) * 5000.0)
		if accelerate:
			rpm = min(rpm + 700, 6500)
	if engine_running and accelerate and fuel_liters > 0.0:
		fuel_liters = max(0.0, fuel_liters - delta * 0.0015)
	if fuel_liters <= 0.0:
		engine_running = false
	telemetry_changed.emit(speed_kmh, rpm, gear, fuel_liters, engine_running)

func _handle_keyboard_actions() -> void:
	if Input.is_key_pressed(KEY_E) and not _engine_key_latched:
		toggle_engine()
		_engine_key_latched = true
	if not Input.is_key_pressed(KEY_E):
		_engine_key_latched = false
	if Input.is_key_pressed(KEY_1): set_gear("P")
	if Input.is_key_pressed(KEY_2): set_gear("R")
	if Input.is_key_pressed(KEY_3): set_gear("N")
	if Input.is_key_pressed(KEY_4): set_gear("D")
	if Input.is_key_pressed(KEY_L) and not _light_key_latched:
		toggle_headlights()
		_light_key_latched = true
	if not Input.is_key_pressed(KEY_L):
		_light_key_latched = false
	if Input.is_key_pressed(KEY_C) and not _camera_key_latched:
		get_tree().call_group("camera_rig_group", "cycle_camera")
		_camera_key_latched = true
	if not Input.is_key_pressed(KEY_C):
		_camera_key_latched = false
	if Input.is_key_pressed(KEY_SPACE):
		handbrake = true
	else:
		handbrake = false

var _engine_key_latched := false
var _light_key_latched := false
var _camera_key_latched := false

func toggle_engine() -> void:
	if engine_running:
		if speed_kmh < 1.0:
			engine_running = false
			gear = "P"
	else:
		if fuel_liters > 0.1 and vehicle_health > 0.0:
			engine_running = true

func set_gear(value: String) -> void:
	if value not in ["P", "R", "N", "D"]:
		return
	if value in ["P", "N"] or speed_kmh < 2.0:
		gear = value

func toggle_headlights() -> void:
	headlights_on = not headlights_on
	_headlight_left.light_energy = 2.2 if headlights_on else 0.0
	_headlight_right.light_energy = 2.2 if headlights_on else 0.0

func set_touch_control(control: String, pressed: bool) -> void:
	match control:
		"accelerate": _touch_accelerator = pressed
		"brake": _touch_brake = pressed
		"left": _touch_left = pressed
		"right": _touch_right = pressed

func save_vehicle_state() -> void:
	var config := ConfigFile.new()
	config.set_value("vehicle", "fuel", fuel_liters)
	config.set_value("vehicle", "health", vehicle_health)
	config.set_value("vehicle", "headlights", headlights_on)
	config.save("user://vehicle.cfg")

func _load_vehicle_state() -> void:
	var config := ConfigFile.new()
	if config.load("user://vehicle.cfg") == OK:
		fuel_liters = float(config.get_value("vehicle", "fuel", 50.0))
		vehicle_health = float(config.get_value("vehicle", "health", 100.0))
		headlights_on = bool(config.get_value("vehicle", "headlights", false))
