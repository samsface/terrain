@tool
extends Node2D
class_name TerrainMap

@export var terrain_profile:TerrainProfile : 
	set(v):
		terrain_profile = v
		if not is_node_ready():
			return

		$Terrain.terrain_profile = v

@export var pos:Vector2 :
	set = set_pos


@export_tool_button("road") var action = generate_next

func set_pos(value:Vector2) -> void:
	pos = value
	if not is_node_ready():
		return

	$SubViewport2.position = pos + Vector2.ONE * (8192.0 - 512.0)


func _ready() -> void:
	terrain_profile = terrain_profile


func get_textures() -> Array[Texture2D]:
	return [$SubViewport2.get_texture(), $SubViewport.get_texture()]


func add_road_point(point:Vector2i) -> void:
	%RoadHeightFactor.add_point(point * 16.0)
	%RoadFactor.add_point(point * 16.0)


var terrain_map
var path_head_ := Vector2i.ZERO
func generate_next() -> void:
	path_head_ = $TestRoadMarkerA.position / 16.0
	%RoadHeightFactor.clear_points()
	%RoadFactor.clear_points()
	
	await RenderingServer.frame_post_draw
	terrain_map = $SubViewport.get_texture().get_image()
	
	if %RoadFactor.points.size() == 0:
		add_road_point(path_head_)
		
	var path = find_path(terrain_map, path_head_,  $TestRoadMarkerB.position / 16.0, 3, 0.1, 9000.0)
	if path.is_empty():
		prints("No path found", path_head_)
		return
	print(path)
	
	var curve = Utils.dirty_points_to_curve(path)
	Utils.maximize_curviness(curve, 1.0)
	
	#for p in path:
	#	add_road_point(p)

	var resolution := 100
	var road_height := Image.create_empty(resolution, 1, false, Image.FORMAT_RG8)
	
	for i in range(resolution + 1):
		var t = (float(i) / resolution) * curve.get_baked_length()
		var curve_sample := curve.sample_baked(t)
		
		var terrain_height = terrain_map.get_pixelv(curve_sample).r
		road_height.set_pixel(i, 0, Color(terrain_height, 0.0, 0.0))

		add_road_point(curve.sample_baked(t))

	road_height.resize(15, 1)
	road_height.resize(100, 1)
		
	%RoadHeightFactor.material.set_shader_parameter("texture_height", ImageTexture.create_from_image(road_height))
	path_head_ = path.back()


func find_path(
	image: Image,
	start: Vector2i,
	target: Vector2i,
	step_size := 1,
	distance_weight := 1.0,
	slope_weight := 500.0
) -> Array[Vector2i]:
	var width = image.get_width()
	var height = image.get_height()

	var open_set: Array = [] # each element: [f_cost, pos]
	var came_from: Dictionary = {}
	var g_score: Dictionary = {}
	var f_score: Dictionary = {}
	var path: Array[Vector2i] = []

	# Cardinal movement (4-way)
	var dirs: Array[Vector2i] = [
		Vector2i(step_size, 0),
		Vector2i(-step_size, 0),
		Vector2i(0, step_size),
		Vector2i(0, -step_size)
	]

	# ---------- INIT ----------

	g_score[start] = 0
	var h_start = abs(start.x - target.x) + abs(start.y - target.y)
	f_score[start] = h_start
	open_set.append([f_score[start], start])

	var its := 0

	# ---------- MAIN LOOP ----------

	while open_set.size() > 0:
		its += 1
		if its > 90000:
			print("search ran out of its")
			break

		# Find node in open_set with lowest f_cost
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

		var current_pixel = image.get_pixelv(current)

		# Explore neighbors
		for dir in dirs:
			var neighbor = current + dir
			if neighbor.x < 0 or neighbor.x >= width or neighbor.y < 0 or neighbor.y >= height:
				continue

			var neighbor_pixel = image.get_pixelv(neighbor)

			# Cost components
			var distance_cost = step_size * distance_weight
			var red_diff = abs(neighbor_pixel.r - current_pixel.r)
			var slope_cost = red_diff * slope_weight

			var tentative_g = g_score.get(current, INF) + distance_cost + slope_cost

			if tentative_g < g_score.get(neighbor, INF):
				came_from[neighbor] = current
				g_score[neighbor] = tentative_g

				# Heuristic (Manhattan)
				var h_cost = (abs(neighbor.x - target.x) + abs(neighbor.y - target.y)) * distance_weight
				f_score[neighbor] = tentative_g + h_cost

				var exists = false
				for item in open_set:
					if item[1] == neighbor:
						exists = true
						break
				if not exists:
					open_set.append([f_score[neighbor], neighbor])

	# No path found
	return path
