@tool
extends SubViewport

signal chunk_texture_done

@export var enable_logging:bool
@export var show_tiles_in_editor_scene_tree:bool

@export var position:Vector2 :
	set(v):
		position = v
		if not terrain_profile:
			return
		if enable_logging:
			prints("current_tile", world_to_tile(position))
		if is_node_ready():
			$Terrain2D.position = -Vector2i((position.floor() / scale)) + (size / 2)
			
			var tile = world_to_tile(position)
			add_tile(tile)

@export var scale:int

@export var terrain_profile:TerrainProfile
var chunks_:Dictionary[Vector2i, ColorRect]
var map_names_ := ["continentalness", "erosion", "peaks_and_valleys", "heat", "humidity"]

func set_terrain_profile(v:TerrainProfile) -> void:
	terrain_profile = v


func world_to_tile(position:Vector2) -> Vector2i:
	return (position / terrain_profile.size).floor()


func _ready() -> void:
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	
	for node in $Terrain2D.get_children():
		node.queue_free()
		node.get_parent().remove_child(node)

func add_tile(pos:Vector2i) -> void:
	if chunks_.has(pos):
		return
	
	if enable_logging:
		prints("adding tile at pos", pos)
	
	var chunk = ColorRect.new()
	chunks_[pos] = chunk
	
	chunk.size = (Vector2.ONE * terrain_profile.size) / scale
	chunk.position = (Vector2(pos) * terrain_profile.size) / scale

	var m := ShaderMaterial.new()
	m.shader = preload("res://terrain_2d.gdshader")
	
	for map_name in map_names_:
		var n := NoiseTexture2D.new()
		n.width = 1
		n.height = 1
		n.normalize = false
		var noise = terrain_profile.get(map_name).duplicate()
		noise.offset.x = (pos.x * terrain_profile.size)
		noise.offset.y = (pos.y * terrain_profile.size)
		
		n.noise = noise

		get_tree().process_frame.connect(func(): 
			n.width = terrain_profile.size
			n.height = terrain_profile.size
			n.changed.connect(func(): chunk_texture_done.emit())
		)
		
		m.set_shader_parameter("texture_" + map_name, n)
		
		if (map_name + "_curve") in terrain_profile:
			var c := CurveTexture.new()
			c.curve = terrain_profile.get(map_name + "_curve")
			m.set_shader_parameter("texture_" + map_name + "_curve", c)

	chunk.material = m
	chunk.name = str(pos.x) + "_" + str(pos.y)

	$Terrain2D.add_child(chunk)
	if show_tiles_in_editor_scene_tree:
		chunk.owner = self.owner

func clear_all_chunks() -> void:
	for chunk in chunks_.values():
		chunk.queue_free()
		chunk.get_parent().remove_child(chunk)
	
	chunks_.clear()
