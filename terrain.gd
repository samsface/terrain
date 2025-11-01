@tool
extends Node3D

@export var terrain_profile:TerrainProfile

func _ready() -> void:
	$TerrainMesh.material.set_shader_parameter("texture_terrains", $TerrainMap.get_textures())


func _process(delta: float) -> void:
	$TerrainMap.pos = Vector2($Player.position.x, $Player.position.z)
	$TerrainMesh.material.set_shader_parameter("player_position", $Player.position.floor())
