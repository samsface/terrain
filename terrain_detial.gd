@tool
extends ColorRect
class_name TerainTileDetail

@export var terrain_profile:TerrainProfile :
	set = set_terrain_profile

@export_tool_button("test") var action = update


func set_terrain_profile(v:TerrainProfile) -> void:
	terrain_profile = v


func _ready() -> void:
	update()


func update() -> void:
	if not terrain_profile:
		return

	var m := ShaderMaterial.new()
	m.shader = preload("res://terrain_2d.gdshader")

	for map_name in TerrainProfile.map_names:
		var n := NoiseTexture2D.new()
		n.width = 1024
		n.height = 1024
		n.normalize = false

		var parent_noise: FastNoiseLite = terrain_profile.get(map_name)
		var noise: FastNoiseLite = parent_noise.duplicate()

		noise.offset.x = position.x# * parent_noise.frequency
		noise.offset.y = position.y# * parent_noise.frequency

		noise.frequency = parent_noise.frequency / 16.0

		n.noise = noise

		m.set_shader_parameter("texture_" + map_name, n)

		if (map_name + "_curve") in terrain_profile:
			var c := CurveTexture.new()
			c.curve = terrain_profile.get(map_name + "_curve")
			m.set_shader_parameter("texture_" + map_name + "_curve", c)

	material = m
