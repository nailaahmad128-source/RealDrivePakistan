extends CanvasLayer

var vehicle: CharacterBody3D
var camera_rig: Node3D
var speed_label: Label
var rpm_label: Label
var gear_label: Label
var fuel_label: Label
var engine_label: Label
var message_label: Label

func _ready() -> void:
	_build_hud()
	if vehicle and vehicle.has_signal("telemetry_changed"):
		vehicle.telemetry_changed.connect(_on_telemetry)

func _build_hud() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 14)
	panel.custom_minimum_size = Vector2(245, 160)
	add_child(panel)
	var stats := VBoxContainer.new()
	panel.add_child(stats)
	speed_label = _label(stats, "000 km/h", 28)
	rpm_label = _label(stats, "RPM 0750", 17)
	gear_label = _label(stats, "GEAR P", 17)
	fuel_label = _label(stats, "FUEL 50.0 L", 17)
	engine_label = _label(stats, "ENGINE OFF", 17)

	var top_buttons := HBoxContainer.new()
	top_buttons.position = Vector2(275, 16)
	add_child(top_buttons)
	_button(top_buttons, "ENGINE", func(): vehicle.toggle_engine())
	_button(top_buttons, "CAMERA", func(): camera_rig.cycle_camera())
	_button(top_buttons, "LIGHTS", func(): vehicle.toggle_headlights())
	_button(top_buttons, "SAVE", func(): vehicle.save_vehicle_state())

	var gears := HBoxContainer.new()
	gears.position = Vector2(280, 78)
	add_child(gears)
	for gear_name in ["P", "R", "N", "D"]:
		_button(gears, gear_name, func(): vehicle.set_gear(gear_name))

	var left_group := HBoxContainer.new()
	left_group.position = Vector2(20, 565)
	add_child(left_group)
	_hold_button(left_group, "◀", "left")
	_hold_button(left_group, "▶", "right")

	var right_group := HBoxContainer.new()
	right_group.position = Vector2(900, 565)
	add_child(right_group)
	_hold_button(right_group, "BRAKE", "brake")
	_hold_button(right_group, "GAS", "accelerate")

	message_label = Label.new()
	message_label.position = Vector2(280, 135)
	message_label.text = "WASD / Arrows: drive • E: engine • 1-4: gears • C: camera"
	add_child(message_label)

func _label(parent: Node, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Node, title: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(76, 45)
	button.pressed.connect(callback)
	parent.add_child(button)

func _hold_button(parent: Node, title: String, control: String) -> void:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(105, 88)
	parent.add_child(button)
	button.button_down.connect(func(): vehicle.set_touch_control(control, true))
	button.button_up.connect(func(): vehicle.set_touch_control(control, false))

func _on_telemetry(speed: float, rpm: int, gear: String, fuel: float, engine_running: bool) -> void:
	speed_label.text = "%03d km/h" % int(speed)
	rpm_label.text = "RPM %04d" % rpm
	gear_label.text = "GEAR " + gear
	fuel_label.text = "FUEL %.1f L" % fuel
	engine_label.text = "ENGINE " + ("ON" if engine_running else "OFF")
