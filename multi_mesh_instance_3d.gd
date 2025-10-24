@tool
extends MultiMeshInstance3D

@export var rows:int :
	set = set_rows
	
@export var spacing:float :
	set = set_spacing


func set_rows(v) -> void:
	rows = v
	update()
	

func set_spacing(v) -> void:
	spacing = v
	update()


func update() -> void:
	multimesh.instance_count = rows * rows
	
	for i in multimesh.mesh.get_surface_count():
		multimesh.mesh.surface_get_material(i).set_shader_parameter("rows", rows)
		multimesh.mesh.surface_get_material(i).set_shader_parameter("spacing", spacing)
	
	for i in multimesh.instance_count:
		multimesh.set_instance_transform(i, Transform3D.IDENTITY)


func _ready() -> void:
	for i in multimesh.instance_count:
		multimesh.set_instance_transform(i, Transform3D.IDENTITY)
