@tool
extends Node3D
class_name TerrainMesh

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

class QuadTreeNode extends RefCounted:
	var position:Vector3
	var scale:float
	var lod_level:int
	var children:Array[QuadTreeNode]
	var mesh_instance:MeshInstance3D

var currently_visible_nodes := {}
var quad_tree_:QuadTreeNode
var mesh_pool_:Array[MeshInstance3D]

static func get_lod_distance(mesh_size_m: float, grid_divisions: int, fov_deg: float, screen_height_px: int) -> float:
	var cell_size = mesh_size_m / grid_divisions
	var fov_rad = deg_to_rad(fov_deg)
	
	var distance = (cell_size * screen_height_px / 2.0) / tan(fov_rad / 2.0)
	return distance

func update_mesh() -> void:
	if not is_node_ready():
		return
	
	lod_distance.clear()
	for i in 10:
		lod_distance.push_back(get_lod_distance(size / (i+1), 24.0, 75.0, lod_factor))
	lod_distance.push_front(lod_distance.front())
	
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(size, size)
	mesh.subdivide_width = grid_size - 1
	mesh.subdivide_depth = grid_size - 1
	mesh.custom_aabb = AABB(Vector3(-size * 0.5, 0.0, -size * 0.5), Vector3.ONE * size * 8.0)
	mesh.material = material
	mesh.orientation = PlaneMesh.FACE_Y
	mesh.material.set_shader_parameter("size", size)
	mesh.material.set_shader_parameter("grid_size", grid_size)
	mesh.material.set_shader_parameter("lod_distances", lod_distance)
	
	for child in get_children():
		child.queue_free()
	mesh_pool_.clear()

	for i in 3000:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		add_child(m)
		Utils.disable_node_notifications(m)
		m.visible = false
		#m.owner = self
		mesh_pool_.push_back(m)
	
	currently_visible_nodes.clear()
	quad_tree_ = QuadTreeNode.new()
	quad_tree_.scale = 1.0
	build_quad_tree(quad_tree_, depth)


func build_quad_tree(node:QuadTreeNode, d:int) -> void:
	if d == 0:
		return

	for i in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var child := QuadTreeNode.new()
		child.lod_level = depth - d + 1
		child.scale = node.scale * 0.5
		child.position.x = node.position.x + size * child.scale * i.x * 0.5
		child.position.z = node.position.z + size * child.scale * i.y * 0.5

		node.children.push_back(child)

		build_quad_tree(child, d - 1)


func _ready() -> void:
	update_mesh()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		update_visible_terrain(EditorInterface.get_editor_viewport_3d(0).get_camera_3d())
	else:
		update_visible_terrain(get_viewport().get_camera_3d())


func select_lod_nodes(root: QuadTreeNode, camera: Camera3D, selected_nodes: Array) -> void:
	var stack: Array[QuadTreeNode] = [root]
	var iterations := 0
	
	while stack.size() > 0:
		iterations += 1
		
		var node: QuadTreeNode = stack.pop_back()

		# Inline distance_to_square_edge
		var local_point_x := camera.global_position.x - node.position.x
		var local_point_y := camera.global_position.z - node.position.z
		var distance:float = max(abs(local_point_x), abs(local_point_y)) - node.scale * size
		
		if node.children.size() > 0 and distance < lod_distance[node.lod_level]:
			for child in node.children:
				stack.append(child)
		else:
			selected_nodes.push_back(node)


func update_visible_terrain(camera: Camera3D) -> void:
	var new_visible_nodes := []
	select_lod_nodes(quad_tree_, camera, new_visible_nodes)

	var new_visible_dict := {}
	for node in new_visible_nodes:
		new_visible_dict[node] = node
		
	for node in currently_visible_nodes.keys():
		if not new_visible_dict.has(node):
			if node.mesh_instance:
				node.mesh_instance.visible = false
				mesh_pool_.push_back(node.mesh_instance)
				node.mesh_instance = null

	for node in new_visible_nodes:
		if not currently_visible_nodes.has(node):
			node.mesh_instance = mesh_pool_.pop_back()
			if node.mesh_instance:
				node.mesh_instance.position = node.position
				node.mesh_instance.scale = node.scale * Vector3.ONE
				node.mesh_instance.set_instance_shader_parameter("lod_level", node.lod_level)
				node.mesh_instance.visible = true

	currently_visible_nodes = new_visible_dict
