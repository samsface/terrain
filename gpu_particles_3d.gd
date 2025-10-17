@tool
extends GPUParticles3D

@export var width:int
@export var spacing:float :
	set = set_spacing

func set_spacing(v:float) -> void:
	spacing = v
	
	if not is_node_ready():
		return
	
	var w := width

	var rows = w / spacing

	process_material.set_shader_parameter("spacing", spacing)
	process_material.set_shader_parameter("rows", rows)
	amount = rows * rows

func _ready() -> void:
	width = width
	spacing = spacing
