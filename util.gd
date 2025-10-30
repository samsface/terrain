extends Node
class_name Utils

static func srgb_to_linear(c: float) -> float:
	if c <= 0.04045:
		return c / 12.92
	else:
		return pow((c + 0.055) / 1.055, 2.4)


static func dirty_points_to_curve(dirty_points:Array[Vector2i], step := 10.0) -> Curve2D:
	var c := Curve2D.new()
	
	for i in range(0, dirty_points.size(), 10):
		c.add_point(dirty_points[i])
		
	return c
	
static func maximize_curviness(curve: Curve2D, strength: float = 0.5):
	"""
	strength controls how strong the curve is.
	0.5 is normal (soft), 1.0 is extreme curve.
	>1 gives exaggerated stylized loops.
	"""
	var count = curve.get_point_count()
	if count < 3:
		return # need at least 3 points for smoothing

	for i in range(count):
		var p_prev = curve.get_point_position(max(i - 1, 0))
		var p_curr = curve.get_point_position(i)
		var p_next = curve.get_point_position(min(i + 1, count - 1))

		# direction forward and backward
		var dir = (p_next - p_prev).normalized()

		# handle length proportional to segment lengths
		var len_prev = p_curr.distance_to(p_prev)
		var len_next = p_curr.distance_to(p_next)
		var handle_len = strength * min(len_prev, len_next) * 0.5

		# Out handle (towards next point)
		var out_handle = dir * handle_len

		# In handle (opposite direction)
		var in_handle = -dir * handle_len

		curve.set_point_out(i, out_handle)
		curve.set_point_in(i, in_handle)

static func simplify_curve(curve: Curve3D, tolerance: float = 0.0005) -> Curve3D:
	var new_curve := Curve3D.new()
	var points := []
	
	# Collect all points from the curve
	for i in range(curve.get_point_count()):
		points.append(curve.get_point_position(i))
	
	if points.size() < 2:
		return curve.duplicate()  # nothing to simplify
	
	# Always keep the first point
	new_curve.add_point(points[0])
	
	var last_dir = (points[1] - points[0]).normalized()
	
	for i in range(1, points.size() - 1):
		var current_dir = (points[i + 1] - points[i]).normalized()
		# Check if direction changed more than tolerance
		if last_dir.dot(current_dir) < 1.0 - tolerance:
			new_curve.add_point(points[i])
			last_dir = current_dir  # update last direction
	
	# Always keep the last point
	new_curve.add_point(points[-1])
	
	return new_curve


static func disable_node_notifications(node: Node) -> void:
	# Disable all per-frame processing
	node.set_process(false)
	node.set_physics_process(false)
	node.set_process_input(false)
	node.set_process_unhandled_input(false)
	node.set_process_unhandled_key_input(false)
