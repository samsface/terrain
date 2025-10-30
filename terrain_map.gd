@tool
extends Node
class_name TerrainMap

@export var pos:Vector2 :
	set = set_pos
	

func set_pos(value:Vector2) -> void:
	pos = value
	if not is_node_ready():
		return
		
	%TerrainLowDetail.position = pos
	%Terrain2D.position = pos
	
func get_textures() -> Array[Texture2D]:
	return [%TerrainLowDetail.get_texture(), %Terrain2D.get_texture()]
