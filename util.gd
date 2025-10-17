extends Node
class_name Utils

static func srgb_to_linear(c: float) -> float:
	if c <= 0.04045:
		return c / 12.92
	else:
		return pow((c + 0.055) / 1.055, 2.4)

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
