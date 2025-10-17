@tool
extends Node3D

@export var noise:NoiseTexture2D

@export var road_width := 1.0
@export var flatten_curve:CurveTexture :
	set = set_flatten_curve
@export var max_steepness:float :
	set = set_max_steepness
@export var update:bool :
	set(v):
		update = false
		generate_terrain()

var road_center_curve_:Curve3D
var terrain_map:Image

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


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	generate_terrain()


func _process(delta: float) -> void:
	var camera
	if Engine.is_editor_hint():
		var editor_interface = Engine.get_singleton("EditorInterface")
		camera = editor_interface.get_editor_viewport_3d(0).get_camera_3d()
	else:
		camera = get_viewport().get_camera_3d()

	var origin = camera.global_transform.origin
	var direction = -camera.global_transform.basis.z
	direction = Vector3.DOWN
	var plane = Plane(Vector3.UP, 0)
	var intersection = plane.intersects_ray(origin, direction)

	if intersection:
		$ClipMap.global_position = intersection.round()
		$ClipMap.global_position.y = 0
		$Grass.global_position = intersection
		$Grass.global_position.y = 0


func curve_2d_to_3d(curve:PackedVector2Array) -> Curve3D:
	var c := Curve3D.new()
	for p in curve:
		c.add_point(Vector3(p.x, 0.0, p.y))
	
	return c

func generate_terrain() -> void:
	walk_points_to_texture()
	$ClipMap.material_override.set_shader_parameter("texture_height", $Terrain.get_texture())
	$ClipMap.material_override.set_shader_parameter("texture_height_nearest", $Terrain.get_texture())
	await RenderingServer.frame_post_draw
	
	terrain_map = $Terrain.get_texture().get_image()

	var b := BitMap.new()
	b.create_from_image_alpha($PathOnly.get_texture().get_image(), 0.0)
	
	var polys = b.opaque_to_polygons(Rect2i(Vector2i.ZERO, b.get_size()))
	if polys.is_empty():
		return

	var points = polys[0]
	
	
	
	
	$CSGPolygon3D2/Path3D.curve = curve_2d_to_3d(points)
	
	$RoadSideProps.update(terrain_map, $CSGPolygon3D2/Path3D.curve)
	

func walk_with_max_steepness(values: Array, max_step: float) -> Array:
	if values.size() < 2:
		return values.duplicate()

	var result: Array = [values[0]]

	for i in range(1, values.size()):
		var prev = result[-1]
		var target = values[i]
		var diff = target - prev

		# Clamp the change to the maximum allowed step
		if abs(diff) > max_step:
			if diff > 0:
				result.append(prev + max_step)
			else:
				result.append(prev - max_step)
		else:
			result.append(target)

	return result


func walk_points_to_texture() -> void:
	var road_center_curve:Curve3D = $RoadCenterPath.curve
	road_center_curve.clear_points()
	
	%RoadFactor.points = %RoadHeightFactor.points
	var walk = %RoadHeightFactor.walk_points()
	
	var height := []
	for i in walk.size():
		height.push_back(noise.noise.get_noise_2dv(walk[i]))
		
	height = walk_with_max_steepness(height, max_steepness)
	
	var t := Image.create_empty(walk.size(), 1, false, Image.FORMAT_RG8)
	for i in height.size():
		t.set_pixel(i, 0, Color(height[i], 1.0, 0))
		road_center_curve.add_point(Vector3(walk[i].x, Utils.srgb_to_linear(height[i]) * 255.0, walk[i].y))

	%RoadHeightFactor.material.set_shader_parameter("texture_height", ImageTexture.create_from_image(t))
	%RoadFactor.material.set_shader_parameter("texture_height", ImageTexture.create_from_image(t))
	
	$RoadCenterPath.curve = Utils.simplify_curve(road_center_curve)

	
	
	#$CSGPolygon3D/Path3D.curve = c
		
	#%Path3D.curve = c
