extends CharacterBody3D
@onready var camera_3d: Camera3D = $Camera3D
@export var ideal_speed: float = 1
@export var ideal_sensivity = 2.0 
var speed: float 
var sensivity: float
var scale_lvl: float = 0
var target_scale_lvl: float = scale_lvl
var scale_dt: float= 1
var split_power: float = 3
var mouse_position: Vector2

var sensivity_fps_ration = 1000 
@onready var ray_cast_3d: RayCast3D = $Camera3D/RayCast3D
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var omni_light_3d: OmniLight3D = $OmniLight3D
func _ready() -> void:
	update()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
func update():
	var sc: float = split_power ** (-scale_lvl)
	collision_shape_3d.scale = Vector3.ONE * sc / split_power
	ray_cast_3d.target_position = Vector3.FORWARD * sc
	speed = ideal_speed * sc
	sensivity = ideal_sensivity * sc
	camera_3d.fov = 100 * sc
	omni_light_3d.light_energy = sc
	
func _physics_process(delta: float) -> void:
	maintain_input()
	maintain_camera()
	move_and_slide()
	maintain_scale(delta)
	
func _input(event):
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			mouse_position += event.relative * sensivity / sensivity_fps_ration
	
func maintain_input():
	if Input.is_action_just_pressed("interact"):
		maintain_raycast()
	if Input.is_action_just_pressed("spatial"):
		break_all_blocks()
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	velocity =  camera_3d.global_basis * Vector3(input_dir.x, 0, input_dir.y) * speed
	
func maintain_camera():
	mouse_position.y = clamp(mouse_position.y, -TAU/4, TAU/4)
	basis = Basis.from_euler(-Vector3(0, mouse_position.x, 0))
	camera_3d.basis = Basis.from_euler(-Vector3(mouse_position.y, 0, 0))

func maintain_raycast():
	ray_cast_3d.force_raycast_update()
	var collider = ray_cast_3d.get_collider()
	if collider:
		if collider.is_in_group('block'):
			collider.to_break()

func set_scale_lvl(scale_lvl_):
	target_scale_lvl = scale_lvl_

func maintain_scale(delta):
	if scale_lvl != target_scale_lvl:
		print("scale_lvl ", scale_lvl)
		scale_lvl += delta * scale_dt * sign(target_scale_lvl - scale_lvl) 
		if abs(target_scale_lvl - scale_lvl) < 2 * delta * scale_dt:
			scale_lvl = target_scale_lvl
		update()
		
func break_all_blocks():
	var blocks = get_tree().get_nodes_in_group('block')
	for block in blocks:
		block.to_break()
		
		
