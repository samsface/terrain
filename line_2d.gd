@tool
extends Line2D

func walk_points() -> Array:
	var result: Array = []
	for i in range(points.size() - 1):
		var from_p = points[i]
		var to_p = points[i + 1]
		var segment_length = from_p.distance_to(to_p)
		var steps = int(segment_length)
		for j in range(steps + 1):
			var t = float(j) / float(steps)
			result.append(from_p.lerp(to_p, t))
	return result


func to_curve_3d() -> Curve3D:
	var curve := Curve3D.new()
	
	for i in points.size():
		curve.add_point(Vector3(points[i].x, 0, points[i].y))
		
	return curve
