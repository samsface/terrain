@tool
extends MultiMeshInstance3D

@export var spread := 16.0



func update(terrain_map:Image, curve: Curve3D) -> void:
	if spread <= 0.0:
		push_error("Spread must be greater than 0")
		return
	
	var length := curve.get_baked_length()
	var count := int(length / spread)
	
	multimesh.instance_count = count
	
	for i in range(count):
		var distance := i * spread
		var t := Transform3D.IDENTITY
		t.origin = curve.sample_baked(distance)
		t.origin.y = Utils.srgb_to_linear(terrain_map.get_pixel(t.origin.x, t.origin.z).r)  * 255.0
		multimesh.set_instance_transform(i, t)

	var cables:MultiMesh = $Cables.multimesh
	var cable_count := maxi(count - 1, 0)
	cables.instance_count = cable_count
	
	for i in range(cable_count):
		var t1 := multimesh.get_instance_transform(i)
		var t2 := multimesh.get_instance_transform(i + 1)

		var mid_origin := (t1.origin + t2.origin) * 0.5
		mid_origin.y += 14.0

		var dir := (t2.origin - t1.origin).normalized()
		var up := Vector3.UP
		if abs(dir.dot(up)) > 0.99:
			up = Vector3.FORWARD

		# get an orthonormal basis that looks along dir
		var look := Basis().looking_at(dir, up)

		# If your mesh needs an extra 90° around local Y (as before), rotate first:
		look = look.rotated(look.y, deg_to_rad(90))

		# distance between points
		var dis := t2.origin.distance_to(t1.origin)

		# Build a new Basis from scaled axis vectors.
		# For mesh length on +Y: scale Y by the distance
		var sx := dis
		var sy := 1.0
		var sz := 1.0
		var scaled_basis := Basis(look.x * sx, look.y * sy, look.z * sz)

		var cable_t := Transform3D(scaled_basis, mid_origin)
		cables.set_instance_transform(i, cable_t)
