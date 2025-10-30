@tool
extends Node3D

@export var size:int = 1024 :
	set(v):
		size = v
		update_mesh()

@export var grid_size:int = 16 :
	set(v):
		grid_size = v
		update_mesh()
@export var depth:int :
	set(v):
		depth = v
		update_mesh()
@export var lod_factor:int = 32
@export var lod_distance:Array[float]

@export var material:Material

var currently_visible_nodes := {}

static func get_lod_distance(mesh_size_m: float, grid_divisions: int, fov_deg: float, screen_height_px: int) -> float:
	var cell_size = mesh_size_m / grid_divisions
	var fov_rad = deg_to_rad(fov_deg)
	
	var distance = (cell_size * screen_height_px / 2.0) / tan(fov_rad / 2.0)
	return distance


func update_mesh() -> void:
	if not is_node_ready():
		return
	
	$Root.mesh.size = Vector2(size, size)
	$Root.mesh.subdivide_width = grid_size - 1
	$Root.mesh.subdivide_depth = grid_size - 1
	$Root.mesh.material = material
	$Root.mesh.material.set_shader_parameter("size", size)
	$Root.mesh.material.set_shader_parameter("grid_size", grid_size)
	
	currently_visible_nodes.clear()
	$Root.children.clear()

	for child in get_children():
		if child == $Root:
			continue
		child.queue_free()
		child.get_parent().remove_child(child)
		
	add_layer($Root, depth)
	
	lod_distance.clear()
	for i in 10:
		lod_distance.push_back(get_lod_distance(size / (i+1), 24.0, 75.0, lod_factor))
	
	lod_distance.push_front(lod_distance.front())
	
	$Root.mesh.material.set_shader_parameter("lod_distances", lod_distance)
	$Root.visible = false


func add_layer(node:Node3D, d:int) -> void:
	if d == 0:
		return

	var j = 0
	for i in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var r = QuadTreeNode.new()
		r.lod_level = depth - d + 1
		r.mesh = $Root.mesh
		r.name = node.name + "_" + str(r.lod_level) + "_" + str(j)
		j += 1
		r.set_instance_shader_parameter("lod_level", r.lod_level)
		r.scale = node.scale * 0.5
		r.position.x = node.position.x + $Root.mesh.size.x * r.scale.x * i.x * 0.5
		r.position.z = node.position.z + $Root.mesh.size.x * r.scale.x * i.y * 0.5
		r.visible = false

		add_child(r)
		Utils.disable_node_notifications(r)
		node.children.push_back(r)
		#r.owner = self

		add_layer(r, d - 1)


func _process(delta: float) -> void:
	update_visible_terrain(EditorInterface.get_editor_viewport_3d(0).get_camera_3d())


func select_lod_nodes(root: QuadTreeNode, camera: Camera3D, selected_nodes: Array) -> void:
	var stack:Array[QuadTreeNode] = [root]
	
	var iterations := 0
	
	while stack.size() > 0:
		iterations += 1
		
		var node:QuadTreeNode = stack.pop_back()
		var distance := camera.global_position.distance_to(node.global_position)
		
		if node.children.size() > 0 and distance < lod_distance[node.lod_level]:
			for child in node.children:
				stack.append(child)
		else:
			selected_nodes.push_back(node)


func update_visible_terrain(camera: Camera3D) -> void:
	var new_visible_nodes := []
	select_lod_nodes($Root, camera, new_visible_nodes)

	var new_visible_dict := {}
	for node in new_visible_nodes:
		new_visible_dict[node] = node

	for node in new_visible_nodes:
		if not currently_visible_nodes.has(node):
			node.visible = true

	for node in currently_visible_nodes.keys():
		if not new_visible_dict.has(node):
			node.visible = false

	currently_visible_nodes = new_visible_dict
