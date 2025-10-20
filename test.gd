@tool
extends Node3D


@export var map_size := 2048
@export var player_position_follows_camera:bool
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
	
	if not Engine.is_editor_hint():
		$SubViewportContainer.modulate.a8 = 1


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
		var plane = Plane(Vector3.UP, 0)
		var intersection = plane.intersects_ray(origin, direction)
		if intersection:
			player_position = intersection

	%Terrain2D.position = Vector2(-player_position.x, -player_position.z).floor() + Vector2.ONE * map_size *  0.5
	%RoadHeightFactor.position = %Terrain2D.position

	$ClipMap.global_position = player_position.floor()
	$ClipMap.global_position.y = 0
	%Grass.material_override.set_shader_parameter("player_position", $ClipMap.global_position)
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

	var b := BitMap.new()
	b.create_from_image_alpha($PathOnly.get_texture().get_image(), 0.0)
	
	var polys = b.opaque_to_polygons(Rect2i(Vector2i.ZERO, b.get_size()))
	if polys.is_empty():
		push_warning("path poly failed")
		return

	var points = polys[0]
	$RoadCenterPath.curve = curve_2d_to_3d(points)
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
	#for i in walk.size():
	#	height.push_back(noise.noise.get_noise_2dv(walk[i]))
		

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
	
func add_road_point(point:Vector2i) -> void:
	%RoadHeightFactor.add_point(point)
	%RoadFactor.add_point(point)

func clear() -> void:
	path_head_ *= 0.0
	%RoadHeightFactor.clear_points()
	%RoadFactor.clear_points()

func generate_next() -> void:
	if %RoadFactor.points.size() == 0:
		add_road_point(path_head_)
	
	path_head_ += (Vector2i.RIGHT + Vector2i.DOWN) * 32
	add_road_point(path_head_)
