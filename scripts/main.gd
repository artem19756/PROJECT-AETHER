extends Node3D

const CITY_SPACING := 34.0
const CITY_RADIUS := 3
const WALK_SPEED := 8.0
const RUN_SPEED := 13.0
const JUMP_VELOCITY := 5.2

var player: CharacterBody3D
var camera: Camera3D
var touch_move := Vector2.ZERO
var running := false
var hud_layer: CanvasLayer
var status_label: Label
var clock := 0.0

func _ready() -> void:
	_setup_input()
	_create_environment()
	_create_city()
	_create_player()
	_create_hud()

func _process(delta: float) -> void:
	clock += delta
	if is_instance_valid(player) and is_instance_valid(camera):
		var target := player.global_position + Vector3(0.0, 5.0, 9.0)
		camera.global_position = camera.global_position.lerp(target, min(delta * 5.0, 1.0))
		camera.look_at(player.global_position + Vector3(0.0, 1.1, 0.0), Vector3.UP)
	if status_label:
		status_label.text = "AETHER  /  SAN VERONA     •     %02d:%02d" % [int(clock / 60.0) % 24, int(clock) % 60]

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if touch_move.length() > 0.1:
		input_dir = touch_move.normalized()
	var forward := -camera.global_basis.z
	var right := camera.global_basis.x
	forward.y = 0.0
	right.y = 0.0
	var direction := (right.normalized() * input_dir.x + forward.normalized() * -input_dir.y).normalized()
	var speed := RUN_SPEED if running or Input.is_action_pressed("run") else WALK_SPEED
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	elif Input.is_action_just_pressed("jump"):
		player.velocity.y = JUMP_VELOCITY
	if direction.length() > 0.1:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	player.move_and_slide()

func _setup_input() -> void:
	var actions := {
		"move_left": KEY_A, "move_right": KEY_D,
		"move_forward": KEY_W, "move_back": KEY_S,
		"jump": KEY_SPACE, "run": KEY_SHIFT
	}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = actions[action]
		InputMap.action_add_event(action, event)

func _create_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.10, 0.22, 0.40)
	sky_material.sky_horizon_color = Color(0.78, 0.57, 0.40)
	sky_material.ground_bottom_color = Color(0.035, 0.045, 0.06)
	sky_material.ground_horizon_color = Color(0.24, 0.20, 0.18)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.52, 0.60, 0.75)
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.82, 0.65)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)

func _material(color: Color, roughness := 0.82, metallic := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node3D, size: Vector3, position: Vector3, material: Material, collision := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = position
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
		parent.add_child(body)
	return mesh_instance

func _create_city() -> void:
	var asphalt := _material(Color(0.075, 0.085, 0.10), 0.94)
	var sidewalk := _material(Color(0.36, 0.37, 0.36))
	var line_mat := _material(Color(0.88, 0.79, 0.55), 0.65)
	var grass := _material(Color(0.12, 0.23, 0.15))
	_box(self, Vector3(240, 0.5, 240), Vector3(0, -0.35, 0), grass, true)
	_box(self, Vector3(240, 0.12, 18), Vector3(0, -0.05, 0), asphalt, true)
	_box(self, Vector3(18, 0.12, 240), Vector3(0, -0.04, 0), asphalt, true)
	for i in range(-6, 7):
		var p := float(i) * CITY_SPACING
		_box(self, Vector3(240, 0.14, 11), Vector3(p, -0.12, 0), asphalt, true)
		_box(self, Vector3(11, 0.14, 240), Vector3(0, -0.12, p), asphalt, true)
		_box(self, Vector3(240, 0.03, 0.16), Vector3(p - 3.9, -0.035, 0), line_mat)
		_box(self, Vector3(0.16, 0.03, 240), Vector3(0, -0.035, p - 3.9), line_mat)
		_box(self, Vector3(240, 0.10, 2.2), Vector3(p + 6.6, -0.03, 0), sidewalk)
		_box(self, Vector3(2.2, 0.10, 240), Vector3(0, -0.03, p + 6.6), sidewalk)

	var building_colors := [
		Color(0.32, 0.38, 0.43), Color(0.48, 0.40, 0.33),
		Color(0.24, 0.31, 0.36), Color(0.55, 0.52, 0.45),
		Color(0.30, 0.34, 0.32), Color(0.40, 0.32, 0.30)
	]
	for x in range(-CITY_RADIUS, CITY_RADIUS + 1):
		for z in range(-CITY_RADIUS, CITY_RADIUS + 1):
			if x == 0 and z == 0:
				continue
			var seed_value: int = abs(x * 73 + z * 137 + 991)
			var width := 13.0 + float(seed_value % 5)
			var depth: float = 13.0 + float(int(seed_value / 3) % 5)
			var floors: int = 3 + seed_value % 9
			var height := float(floors) * 3.2
			var center := Vector3(float(x) * CITY_SPACING + 17.0, height * 0.5, float(z) * CITY_SPACING + 17.0)
			var building := Node3D.new()
			building.position = center
			add_child(building)
			var facade := _material(building_colors[seed_value % building_colors.size()], 0.78)
			_box(building, Vector3(width, height, depth), Vector3.ZERO, facade, true)
			var roof_mat := _material(Color(0.10, 0.13, 0.16), 0.72)
			_box(building, Vector3(width + 0.5, 0.35, depth + 0.5), Vector3(0, height * 0.5 + 0.18, 0), roof_mat)
			var window_mat := _material(Color(0.65, 0.78, 0.83), 0.25, 0.12)
			for floor_index in range(1, floors):
				var y := -height * 0.5 + float(floor_index) * 3.2
				for window_index in range(2, 5):
					var wx := -width * 0.5 + float(window_index) * width / 5.0
					_box(building, Vector3(1.45, 1.05, 0.08), Vector3(wx, y, -depth * 0.5 - 0.045), window_mat)
					_box(building, Vector3(0.08, 1.05, 1.45), Vector3(width * 0.5 + 0.045, y, -depth * 0.5 + float(window_index) * depth / 5.0), window_mat)
			if seed_value % 3 == 0:
				_create_rooftop(building, width, height, depth)

	_create_street_props()

func _create_rooftop(parent: Node3D, width: float, height: float, depth: float) -> void:
	var unit := _material(Color(0.15, 0.18, 0.20), 0.68, 0.35)
	_box(parent, Vector3(width * 0.32, 1.4, depth * 0.26), Vector3(width * 0.18, height * 0.5 + 0.85, 0.12), unit)

func _create_street_props() -> void:
	var trunk := _material(Color(0.22, 0.13, 0.08))
	var leaves := _material(Color(0.10, 0.27, 0.17), 0.95)
	var lamp_mat := _material(Color(0.12, 0.14, 0.16), 0.35, 0.65)
	var lamp_glow := _material(Color(1.0, 0.78, 0.48), 0.25, 0.1)
	for i in range(-3, 4):
		for side in [-1.0, 1.0]:
			var tree := Node3D.new()
			tree.position = Vector3(float(i) * CITY_SPACING + 8.0, 0.0, side * 13.0)
			add_child(tree)
			_box(tree, Vector3(0.55, 3.0, 0.55), Vector3(0, 1.5, 0), trunk)
			var crown := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 2.0
			sphere.height = 4.0
			crown.mesh = sphere
			crown.position.y = 4.0
			crown.material_override = leaves
			tree.add_child(crown)
			var lamp := Node3D.new()
			lamp.position = Vector3(float(i) * CITY_SPACING + 10.0, 0.0, side * 9.0)
			add_child(lamp)
			_box(lamp, Vector3(0.18, 5.2, 0.18), Vector3(0, 2.6, 0), lamp_mat)
			_box(lamp, Vector3(1.1, 0.16, 0.3), Vector3(0.45, 5.1, 0), lamp_glow)

func _create_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.1, 0)
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)

	var body_mesh := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.42
	capsule_mesh.height = 1.8
	body_mesh.mesh = capsule_mesh
	body_mesh.material_override = _material(Color(0.12, 0.48, 0.68), 0.62)
	body_mesh.position.y = 0.0
	player.add_child(body_mesh)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.27
	head_mesh.height = 0.54
	head.mesh = head_mesh
	head.material_override = _material(Color(0.76, 0.56, 0.42))
	head.position.y = 0.95
	player.add_child(head)

	camera = Camera3D.new()
	camera.name = "FollowCamera"
	camera.position = Vector3(0, 5, 9)
	camera.current = true
	add_child(camera)
	camera.look_at(player.position + Vector3(0, 1, 0), Vector3.UP)

func _create_hud() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var panel := ColorRect.new()
	panel.color = Color(0.025, 0.04, 0.065, 0.78)
	panel.position = Vector2(22, 20)
	panel.size = Vector2(460, 54)
	hud_layer.add_child(panel)
	status_label = Label.new()
	status_label.position = Vector2(40, 33)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	hud_layer.add_child(status_label)

	var hint := Label.new()
	hint.text = "WASD / TOUCH TO MOVE     •     SHIFT TO RUN"
	hint.position = Vector2(28, 82)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(0.75, 0.82, 0.9))
	hud_layer.add_child(hint)

	_add_touch_button("◀", Vector2(38, -150), Vector2(76, 76), Vector2(-1, 0))
	_add_touch_button("▶", Vector2(202, -150), Vector2(76, 76), Vector2(1, 0))
	_add_touch_button("▲", Vector2(120, -232), Vector2(76, 76), Vector2(0, -1))
	_add_touch_button("▼", Vector2(120, -68), Vector2(76, 76), Vector2(0, 1))
	var run_button := Button.new()
	run_button.text = "RUN"
	run_button.position = Vector2(-160, -115)
	run_button.size = Vector2(112, 76)
	run_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	run_button.add_theme_font_size_override("font_size", 22)
	run_button.button_down.connect(func(): running = true)
	run_button.button_up.connect(func(): running = false)
	hud_layer.add_child(run_button)

func _add_touch_button(label_text: String, offset: Vector2, button_size: Vector2, direction: Vector2) -> void:
	var button := Button.new()
	button.text = label_text
	button.position = offset
	button.size = button_size
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.add_theme_font_size_override("font_size", 27)
	button.button_down.connect(func(): touch_move = direction)
	button.button_up.connect(func(): touch_move = Vector2.ZERO)
	hud_layer.add_child(button)
