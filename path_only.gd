@tool
extends SubViewport

func texture_to_path() -> Curve3D:
	var img := get_texture().get_image()
	var w := img.get_width()
	var h := img.get_height()

	var points: Array[Vector2] = []

	# Step 1: collect red pixels by column (centerline estimation)
	for x in range(w):
		var y_sum := 0.0
		var count := 0
		for y in range(h):
			var c := img.get_pixel(x, y)
			if c.r > 0.7 and c.g < 0.3 and c.b < 0.3:
				y_sum += y
				count += 1
		if count > 0:
			points.append(Vector2(x, y_sum / count))

	if points.size() < 2:
		push_warning("No significant red line found.")
		return Curve3D.new()

	# Step 2: optional smoothing
	var smoothed: Array[Vector2] = []
	var smooth_window := 0
	for i in range(points.size()):
		var sum := Vector2.ZERO
		var count := 0
		for j in range(-smooth_window, smooth_window + 1):
			var idx = clamp(i + j, 0, points.size() - 1)
			sum += points[idx]
			count += 1
		smoothed.append(sum / count)
	
	# Step 3: build curve
	var curve := Curve3D.new()
	for p in smoothed:
		curve.add_point(Vector3(p.x, 0.0, p.y) * 2.0)
	
	return curve
