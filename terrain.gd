@tool
extends Node3D

func _ready() -> void:
	$TerrainMesh.material.set_shader_parameter("texture_terrains", $TerrainMap.get_textures())
