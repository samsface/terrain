@tool
extends MultiMeshInstance3D

func _ready() -> void:

	for i in multimesh.instance_count:
		multimesh.set_instance_transform(i, Transform3D.IDENTITY)
