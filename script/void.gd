class_name VoidNode extends Area3D

@export var scale_lvl: int = 0
@onready var world_root = get_tree().get_nodes_in_group('world_root')[0]
var split_power: float = 3

func setup(scale_lvl_):
	scale_lvl = scale_lvl_
	scale = Vector3.ONE * split_power ** (-scale_lvl)

func _on_body_entered(body: Node3D) -> void:
	body.set_scale_lvl(scale_lvl)
