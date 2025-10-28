@tool
extends Node3D

@export var grid_size:int :
	set(v):
		grid_size = v
		if not is_node_ready():
			return
		update_mesh()
	
@export var rings:int :
	set(v):
		rings = v
		if not is_node_ready():
			return
		update_mesh()

var last_position_:Vector3 = Vector3.ZERO
@export var unit := 0.0

@export var follow_camera:bool
@export var follow_camera_y:bool

func update_mesh() -> void:
	self.unit = 1.0 / grid_size
	
	var corner = (0.5 + unit) * grid_size

	var mid_scale = 1.0 - (unit * 2.0)

	%Center.mesh.subdivide_width = (grid_size - 1)
	%Center.mesh.subdivide_depth = (grid_size - 1)

	%Corner.mesh.subdivide_width = (corner / 2) - 1
	%Corner.mesh.subdivide_depth = (corner / 2) - 1

	%Corner.scale = Vector3(0.5 + unit, 1, 0.5 + unit)
	%Corner2.scale = Vector3(0.5 + unit, 1, 0.5 + unit)
	%Corner3.scale = Vector3(0.5 + unit, 1, 0.5 + unit)
	%Corner4.scale = Vector3(0.5 + unit, 1, 0.5 + unit)
	
	%Corner.position.x = 1.0 - (%Corner.scale.x * 0.5)
	%Corner.position.z = 1.0 - (%Corner.scale.z * 0.5)
	
	%Corner2.position.x = (1.0 - (%Corner.scale.x * 0.5)) * -1.0
	%Corner2.position.z = 1.0 - (%Corner.scale.z * 0.5)
	
	%Corner3.position.x =(1.0 - (%Corner.scale.x * 0.5))
	%Corner3.position.z = (1.0 - (%Corner.scale.z * 0.5)) * -1.0
	
	%Corner4.position.x = (1.0 - (%Corner.scale.x * 0.5)) * -1.0
	%Corner4.position.z = (1.0 - (%Corner.scale.z * 0.5)) * -1.0

	
	%Mid.mesh.subdivide_width = (((corner / 2) - 1) * 2) - 1
	%Mid.mesh.subdivide_depth = ((corner / 2) - 1) 
	
	%Mid.position.z = %Corner.position.z
	%Mid.scale = %Corner.scale
	%Mid.scale.x = mid_scale
	
	%Mid2.position.z = %Corner3.position.z
	%Mid2.scale = %Corner.scale
	%Mid2.scale.x = mid_scale
	
	%Mid3.position.x = %Corner3.position.x
	%Mid3.scale = %Corner.scale
	%Mid3.scale.x = mid_scale
	
	%Mid4.position.x = %Corner2.position.x
	%Mid4.scale = %Corner.scale
	%Mid4.scale.x = mid_scale
	
	$A.position *= 0
	$B.position *= 0
	
	var root = [$A, $B]
	for c in get_children():
		if not root.has(c):
			c.queue_free()
			c.get_parent().remove_child(c)
			
	for i in range(1, rings):
		var a = Node3D.new()
		add_child(a)
		a.scale = Vector3.ONE * pow(2.0, i)
		for n in $B.get_children():
			var d = n.duplicate()
			d.unique_name_in_owner = false
			a.add_child(d)
			d.owner = self
			
		a.name = str(i)
	
		a.owner = self
		
	%Center.material_override.set_shader_parameter("size", pow(2, rings))

func update_position() -> void:
	for p in get_children():
		p.global_position = global_position.snapped(pow(2.0, p.get_index()) * Vector3(unit, 0.0, unit))
	
	%Center.material_override.set_shader_parameter("position", %Center.global_position)



func _process(delta: float) -> void:
	if last_position_ != position:
		update_position()
		last_position_ = position
		
	if follow_camera:
		var camera
		if Engine.is_editor_hint():
			var editor_interface = Engine.get_singleton("EditorInterface")
			camera = editor_interface.get_editor_viewport_3d(0).get_camera_3d()
		else:
			camera = get_viewport().get_camera_3d()

		var origin = camera.global_transform.origin
		var direction = -camera.global_transform.basis.z
		if follow_camera_y:
			direction = Vector3.DOWN
		
		var plane = Plane(Vector3.UP, 0)
		var intersection = plane.intersects_ray(origin, direction)
		if intersection:
			position = intersection
			
