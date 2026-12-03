extends Node3D

var target: Node3D
var camera: Camera3D
var camera_mode := 0
var follow_smoothing := 7.0

func _ready() -> void:
	add_to_group("camera_rig_group")
	camera = Camera3D.new()
	camera.current = true
	add_child(camera)
	_apply_camera()

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var anchor := target.global_position + Vector3(0, 1.0, 0)
	global_position = global_position.lerp(anchor, clamp(delta * follow_smoothing, 0.0, 1.0))
	global_rotation.y = lerp_angle(global_rotation.y, target.global_rotation.y, clamp(delta * follow_smoothing, 0.0, 1.0))

func cycle_camera() -> void:
	camera_mode = (camera_mode + 1) % 4
	_apply_camera()

func _apply_camera() -> void:
	if camera == null:
		return
	match camera_mode:
		0:
			camera.position = Vector3(0, 4.2, 8.2)
			camera.rotation_degrees = Vector3(-14, 0, 0)
			camera.fov = 72.0
		1:
			camera.position = Vector3(0, 0.9, -0.35)
			camera.rotation_degrees = Vector3(0, 0, 0)
			camera.fov = 82.0
		2:
			camera.position = Vector3(6.2, 2.8, 1.0)
			camera.rotation_degrees = Vector3(-8, 62, 0)
			camera.fov = 72.0
		3:
			camera.position = Vector3(0, 3.0, -7.0)
			camera.rotation_degrees = Vector3(-8, 180, 0)
			camera.fov = 72.0
