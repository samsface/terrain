@tool
extends ColorRect

@export var terrain_profile:TerrainProfile :
	set = set_terrain_profile


func set_terrain_profile(v:TerrainProfile) -> void:
	if terrain_profile:
		terrain_profile.changed.disconnect(update)
		terrain_profile = null
		
	terrain_profile = v
	if terrain_profile:
		terrain_profile.changed.connect(update)


func _ready() -> void:
	update()


func update() -> void:
	if not terrain_profile:
		return

	var m = material
	m.set_shader_parameter("frequency_scale", terrain_profile.frequency_scale)

	for map_name in TerrainProfile.map_names:
		m.set_shader_parameter(map_name + "_frequency", terrain_profile.get(map_name + "_frequency"))
		m.set_shader_parameter(map_name + "_octaves", terrain_profile.get(map_name + "_octaves"))

		if (map_name + "_curve") in terrain_profile:
			var c := CurveTexture.new()
			c.curve = terrain_profile.get(map_name + "_curve")
			m.set_shader_parameter("texture_" + map_name + "_curve", c)
