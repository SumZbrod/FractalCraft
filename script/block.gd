class_name BlockNode extends StaticBody3D

var scale_lvl: int = 0
@onready var world_root = get_tree().get_nodes_in_group('world_root')[0]
var empty_ratio := .25
var split_power: float = 3
var BLOCK_SCN = preload("res://scene/block.tscn")
var VOID_SCN = preload("res://scene/void.tscn")
@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D
var random_gray: float = .5
func _ready() -> void:
	random_gray =  clamp(random_gray + (randf()-.5)*.1, 0, 1)
	var override_material: StandardMaterial3D = mesh_instance_3d.get_surface_override_material(0).duplicate(true)
	override_material.albedo_color = Color(random_gray, random_gray, random_gray, 1)
	mesh_instance_3d.set_surface_override_material(0, override_material)
	
func setup(scale_lvl_):
	scale_lvl = scale_lvl_
	scale = Vector3.ONE * split_power ** (-scale_lvl)

func make_block_pattern() -> Array:
	var block_pattern := []
	@warning_ignore("narrowing_conversion")
	var block_number:int = split_power**3
	for i in range(block_number):
		if i > block_number*empty_ratio:
			block_pattern.append(1)
		else:
			block_pattern.append(0)
	block_pattern.shuffle()
	return block_pattern
	
func to_break():
	var block_pattern: Array = make_block_pattern()
	var R: float = split_power**(-scale_lvl)
	var r: float = R/split_power
	
	for i in range(-1, split_power-1):
		var x = r*i
		for j in range(-1, split_power-1):
			var y = r*j
			for k in range(-1, split_power-1):
				var z = r*k
				var pos = Vector3(x, y, z)
				var patter_id = block_pattern[i+j*split_power+k*split_power*split_power]
				var new_block
				if patter_id == 1:
					new_block = BLOCK_SCN.instantiate()
				elif patter_id == 0:
					new_block = VOID_SCN.instantiate()
				else:
					push_warning("[Block:to_break()] unknown pattern_id: %s" % str(patter_id))
					new_block = VOID_SCN.instantiate()
				world_root.add_child(new_block)
				new_block.setup(scale_lvl+1)
				new_block.position = global_position + pos
				
	queue_free()
	
	
	
	
	
	
	
	
	
	
	
	
	
	
