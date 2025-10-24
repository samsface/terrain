@tool
extends Node3D

@export var terrain_profile:TerrainProfile
@export var map_size := 2048
@export var player_position_follows_camera:bool
@export var player_position_follows_camera_y:bool
@export var road_width := 1.0
@export var flatten_curve:CurveTexture :
	set = set_flatten_curve
@export var max_steepness:float :
	set = set_max_steepness
@export var update:bool :
	set(v):
		update = false
		generate_terrain()

@export_tool_button("clear") var action_clear = clear
@export_tool_button("generate next") var action_generate_next = generate_next

var path_head_ := Vector2i.ZERO
var road_center_curve_:Curve3D
@export var terrain_map:Image

func set_flatten_curve(v) -> void:
	flatten_curve = v
	if not is_node_ready():
		return

	%Line2D.material.set_shader_parameter("flatten_curve", v)


func set_max_steepness(v:float) -> void:
	max_steepness = v
	if not is_node_ready():
		return

	generate_terrain()
	

func bind_terrain_profile_to_terrain_rect() -> void:
	var m = %Terrain2DBase.material
	
	var bind = func(parameter:String, noise, curve):
		var n := NoiseTexture2D.new()
		n.width = terrain_profile.size
		n.height = terrain_profile.size
		n.noise = noise
		m.set_shader_parameter(parameter, n)
		
		if curve:
			var c := CurveTexture.new()
			c.curve = curve
			m.set_shader_parameter(parameter + "_curve", c)
	
	%Terrain2DBase.size = Vector2i.ONE * terrain_profile.size
	%Terrain2DBase.position = -%Terrain2DBase.size * 0.5
	bind.call("texture_continentalness", terrain_profile.continentalness, terrain_profile.continentalness_cuve)
	bind.call("texture_erosion", terrain_profile.erosion, terrain_profile.erosion_curve)
	bind.call("texture_peaks_and_valleys", terrain_profile.peaks_and_valleys, terrain_profile.peaks_and_valleys_curve)
	bind.call("texture_heat", terrain_profile.heat, null)
	bind.call("texture_humidity", terrain_profile.humidity, null)
	
	
	$ClipMap.material_override.set_shader_parameter("texture_biome_grass", terrain_profile.grass_biome)


func _ready() -> void:
	bind_terrain_profile_to_terrain_rect()

	await get_tree().process_frame
	await get_tree().process_frame
	
	generate_terrain()

	if not Engine.is_editor_hint():
		$SubViewportContainer.modulate.a8 = 1
		
	RenderingServer.global_shader_parameter_set("texture_terrain", %TerrainViewport.get_texture())


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if not EditorInterface.get_playing_scene().is_empty():
			return

	var player_position = $MeshInstance3D.position
	
	if player_position_follows_camera:
		var camera
		if Engine.is_editor_hint():
			var editor_interface = Engine.get_singleton("EditorInterface")
			camera = editor_interface.get_editor_viewport_3d(0).get_camera_3d()
		else:
			camera = get_viewport().get_camera_3d()

		var origin = camera.global_transform.origin
		var direction = -camera.global_transform.basis.z
		if player_position_follows_camera_y:
			direction = Vector3.DOWN
		
		var plane = Plane(Vector3.UP, 0)
		var intersection = plane.intersects_ray(origin, direction)
		if intersection:
			player_position = intersection

	%Terrain2D.position = Vector2(-player_position.x, -player_position.z).floor() + Vector2.ONE * map_size *  0.5
	%RoadHeightFactor.position = %Terrain2D.position

	var x = (player_position / 8.0).floor() * 8

	$ClipMap.global_position = player_position.floor()
	$ClipMap.global_position.y = 0

	RenderingServer.global_shader_parameter_set("player_position", $ClipMap.global_position)
	#%Grass.global_position = player_position


func curve_2d_to_3d(curve:PackedVector2Array) -> Curve3D:
	var c := Curve3D.new()
	for p in curve:
		c.add_point(Vector3(p.x, 0.0, p.y))
	
	return c


func generate_terrain() -> void:
	#walk_points_to_texture()
	
	var terrain_texture = %TerrainViewport.get_texture()
	$ClipMap.material_override.set_shader_parameter("texture_height", terrain_texture)

	await RenderingServer.frame_post_draw
	
	terrain_map = %TerrainViewport.get_texture().get_image()


func add_road_point(point:Vector2i) -> void:
	%RoadHeightFactor.add_point(point)
	%RoadFactor.add_point(point)


func clear() -> void:
	path_head_ *= 0.0
	%RoadHeightFactor.clear_points()
	%RoadFactor.clear_points()


func generate_next() -> void:
	terrain_map = $SubViewportContainer/TerrainViewport/SubViewportContainer/SubViewport.get_texture().get_image()
	
	if %RoadFactor.points.size() == 0:
		add_road_point(path_head_)
		
	var path = find_path(terrain_map, path_head_, path_head_ + Vector2i(-500, -500), 10)
	var curve = Utils.dirty_points_to_curve(path)
	Utils.maximize_curviness(curve, 1.0)
	
	$SubViewportContainer/Path2D.curve = curve
	
	#for p in path:
	#	add_road_point(p)

	var resolution := 100
	var road_height := Image.create_empty(resolution, 1, false, Image.FORMAT_RG8)
	
	for i in range(resolution + 1):
		var t = (float(i) / resolution) * curve.get_baked_length()
		var curve_sample := curve.sample_baked(t)
		
		var terrain_height = terrain_map.get_pixelv(curve_sample + Vector2(1024, 1024)).r
		road_height.set_pixel(i, 0, Color(terrain_height, 0.0, 0.0))

		add_road_point(curve.sample_baked(t))
		
	
	road_height.resize(15, 1)
	road_height.resize(100, 1)
		
	%RoadHeightFactor.material.set_shader_parameter("texture_height", ImageTexture.create_from_image(road_height))
	path_head_ = path.back()


func find_path(image: Image, start: Vector2i, target: Vector2i, step_size := 10) -> Array[Vector2i]:
	var width = image.get_width()
	var height = image.get_height()

	var open_set: Array = [] # each element: [f_cost, pos]
	var came_from: Dictionary = {}
	var g_score: Dictionary = {}
	var f_score: Dictionary = {}
	var path: Array[Vector2i] = []

	# Cardinal movement
	var dirs: Array[Vector2i] = [
		Vector2i(step_size, 0),
		Vector2i(-step_size, 0),
		Vector2i(0, step_size),
		Vector2i(0, -step_size)
	]

	# ---------- HELPER LOGIC INLINE ----------

	# Initialize scores
	g_score[start] = 0
	var h_start = abs(start.x - target.x) + abs(start.y - target.y)
	f_score[start] = h_start

	open_set.append([f_score[start], start])

	var its := 0

	while open_set.size() > 0:
		its += 1
		
		if its > 10000:
			break
		
		# Find node in open_set with lowest f_cost (manual loop instead of sort or custom func)
		var best_index = 0
		var best_value = open_set[0][0]
		for i in range(1, open_set.size()):
			if open_set[i][0] < best_value:
				best_value = open_set[i][0]
				best_index = i

		var current = open_set[best_index][1]
		open_set.remove_at(best_index)

		if current.distance_to(target) <= step_size:
			# Reconstruct path
			var node = current
			while came_from.has(node):
				path.push_front(node)
				node = came_from[node]
			path.push_front(start)
			return path

		# Explore neighbors
		for dir in dirs:
			var neighbor = current + dir

			# Check bounds with your offset
			var mp = neighbor + Vector2i(1024, 1024)
			if mp.x < 0 or mp.x >= width or mp.y < 0 or mp.y >= height:
				continue

			# Cost from image
			var pixel = image.get_pixelv(mp)
			var steepness_cost = pixel.r * 50.0

			var tentative_g = g_score.get(current, INF) + steepness_cost

			if tentative_g < g_score.get(neighbor, INF):
				came_from[neighbor] = current
				g_score[neighbor] = tentative_g

				# Heuristic (Manhattan)
				var h_cost = abs(neighbor.x - target.x) + abs(neighbor.y - target.y)
				f_score[neighbor] = tentative_g + h_cost

				# Check if neighbor already in open set
				var exists = false
				for item in open_set:
					if item[1] == neighbor:
						exists = true
						break

				if not exists:
					open_set.append([f_score[neighbor], neighbor])

	# No path found
	return path
