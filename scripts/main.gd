extends Node3D

const CarController = preload("res://scripts/vehicle/car_controller.gd")
const CameraRig = preload("res://scripts/vehicle/camera_rig.gd")
const HUD = preload("res://scripts/ui/hud.gd")

var player_car: CharacterBody3D
var hud: CanvasLayer
var camera_rig: Node3D
var sun: DirectionalLight3D
var world_clock_minutes := 17.0 * 60.0

func _ready() -> void:
	_build_environment()
	_build_test_road()
	_build_pakistani_roadside()
	_build_player_car()
	_build_camera()
	_build_hud()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.64, 0.72)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-35, -25, 0)
	sun.light_energy = 1.0
	add_child(sun)

func _build_test_road() -> void:
	_make_box("Ground", Vector3(0, -0.4, -120), Vector3(180, 0.5, 420), Color(0.20, 0.29, 0.17), true)
	_make_box("Road", Vector3(0, -0.08, -120), Vector3(14, 0.16, 420), Color(0.10, 0.11, 0.12), true)
	for x in [-7.3, 7.3]:
		_make_box("Road shoulder", Vector3(x, 0.02, -120), Vector3(0.4, 0.12, 420), Color(0.72, 0.68, 0.55), true)
	for z in range(-320, 80, 12):
		_make_box("Lane marking", Vector3(0, 0.025, z), Vector3(0.14, 0.03, 5.0), Color(0.92, 0.88, 0.72), false)
	# Lightweight roadside blocks are placeholders for the first driving test.
	for i in range(16):
		var z := -22.0 - float(i) * 22.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var height := 5.0 + float(i % 4) * 1.7
		_make_box("Placeholder building", Vector3(side * 18.0, height * 0.5, z), Vector3(8.0, height, 11.0), Color(0.49, 0.45, 0.39), true)


func _build_pakistani_roadside() -> void:
	# First procedural Pakistan-inspired village environment block.
	for i in range(12):
		var z := -18.0 - float(i) * 25.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * (17.0 + float(i % 3) * 2.0)
		var wall_color := Color(0.72, 0.64, 0.49) if i % 2 == 0 else Color(0.63, 0.58, 0.48)
		var house_height := 3.6 + float(i % 3) * 0.35
		_make_box("Village house", Vector3(x, house_height * 0.5, z), Vector3(8.0, house_height, 9.0), wall_color, true)
		_make_box("House roof", Vector3(x, house_height + 0.12, z), Vector3(8.35, 0.25, 9.35), Color(0.34, 0.28, 0.22), true)
		_make_box("House door", Vector3(x, 1.0, z - 4.56), Vector3(1.15, 2.0, 0.08), Color(0.20, 0.12, 0.07), false)
		_make_box("House window", Vector3(x + side * 2.0, 2.0, z - 4.57), Vector3(1.25, 0.9, 0.08), Color(0.12, 0.25, 0.31), false)

	for i in range(22):
		var z := -12.0 - float(i) * 14.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * (11.0 + float(i % 4) * 1.4)
		_make_tree(Vector3(x, 0.0, z), 1.0 + float(i % 3) * 0.18)

	for i in range(10):
		var z := -28.0 - float(i) * 34.0
		for side in [-1.0, 1.0]:
			_make_street_lamp(Vector3(side * 9.2, 0.0, z))

	# Distant soft mountain forms on the horizon, used as a lightweight backdrop.
	for i in range(7):
		var hill := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = 1.0
		shape.height = 2.0
		hill.mesh = shape
		hill.position = Vector3(-95.0 + float(i) * 30.0, 13.0 + float(i % 3) * 4.0, -285.0)
		hill.scale = Vector3(22.0, 18.0 + float(i % 3) * 3.0, 34.0)
		var mountain_material := StandardMaterial3D.new()
		mountain_material.albedo_color = Color(0.25, 0.31, 0.29)
		mountain_material.roughness = 1.0
		hill.material_override = mountain_material
		add_child(hill)

func _make_tree(pos: Vector3, scale_factor: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.16
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 2.2
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0.0, 1.1, 0.0)
	trunk.scale = Vector3.ONE * scale_factor
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.27, 0.17, 0.10)
	trunk.material_override = bark
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.35
	crown_mesh.height = 2.7
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0.0, 2.65, 0.0)
	crown.scale = Vector3(1.0, 1.15, 1.0) * scale_factor
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.13, 0.29, 0.13)
	leaves.roughness = 1.0
	crown.material_override = leaves
	add_child(crown)

func _make_street_lamp(pos: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.11
	pole_mesh.height = 5.8
	pole.mesh = pole_mesh
	pole.position = pos + Vector3(0.0, 2.9, 0.0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.18, 0.19, 0.20)
	metal.metallic = 0.65
	pole.material_override = metal
	add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(1.2, 0.09, 0.12)
	arm.mesh = arm_mesh
	arm.position = pos + Vector3(-0.48, 5.65, 0.0)
	arm.material_override = metal
	add_child(arm)
	var lamp := OmniLight3D.new()
	lamp.position = pos + Vector3(-0.95, 5.45, 0.0)
	lamp.light_color = Color(1.0, 0.78, 0.48)
	lamp.light_energy = 0.0
	lamp.omni_range = 10.0
	add_child(lamp)

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> void:
	var node: Node3D = StaticBody3D.new() if collision else Node3D.new()
	node.name = label
	node.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	node.add_child(mesh_instance)
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		node.add_child(shape_node)
	add_child(node)

func _build_player_car() -> void:
	player_car = CharacterBody3D.new()
	player_car.name = "PlayerCar"
	player_car.set_script(CarController)
	player_car.position = Vector3(0, 0.8, 0)
	add_child(player_car)

func _build_camera() -> void:
	camera_rig = Node3D.new()
	camera_rig.set_script(CameraRig)
	camera_rig.set("target", player_car)
	add_child(camera_rig)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.set_script(HUD)
	hud.set("vehicle", player_car)
	hud.set("camera_rig", camera_rig)
	add_child(hud)

func _process(delta: float) -> void:
	world_clock_minutes = fmod(world_clock_minutes + delta * 0.30, 1440.0)
	var hour := world_clock_minutes / 60.0
	var daylight := clamp((sin((hour - 6.0) / 12.0 * PI) + 0.12) / 1.12, 0.025, 1.0)
	if is_instance_valid(sun):
		sun.light_energy = daylight
		sun.rotation_degrees.x = -90.0 + hour * 15.0
	var world := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world and world.environment:
		world.environment.ambient_light_energy = 0.08 + daylight * 0.55
