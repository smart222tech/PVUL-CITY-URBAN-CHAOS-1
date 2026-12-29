extends Node3D

# Vehicles built from the owner's reference sheet: side silhouette extruded, views used as textures
var kind := "coupe"
var d: Dictionary
var st := SurfaceTool.new()
var s: float

func half(p: Array) -> float:
	var h: float = (d.s[3] - p[1]) / float(d.s[3] - d.s[1])
	if kind == "tank" and p[0] < d.s[0] + (d.s[2] - d.s[0]) * 0.3:
		return 0.12
	return d.W * 0.5 * lerpf(1.0, d.tp, clampf((h - 0.6) / 0.4, 0.0, 1.0))

func vert(p: Array, k: float, uv: Vector2):
	st.set_uv(uv / Vector2(1536, 1024))
	st.add_vertex(Vector3(k * half(p), (d.s[3] - p[1]) * s, (p[0] - (d.s[0] + d.s[2]) * 0.5) * s))

func _ready():
	d = JSON.parse_string(FileAccess.get_file_as_string("res://assets/cars/fleet.json"))[kind]
	s = d.L / float(d.s[2] - d.s[0])
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var o: Array = d.o
	var n := o.size() / 2
	for i in n - 1:
		var a: Array = o[i]
		var b: Array = o[i + 1]
		var c: Array = o[2 * n - 2 - i]
		var e: Array = o[2 * n - 1 - i]
		for k in [-1.0, 1.0]:
			for p in [a, b, c, a, c, e]:
				vert(p, k, Vector2(p[0], p[1]))
		# roof, hood and boot take the top view
		for q in [[a, -1.0], [b, -1.0], [b, 1.0], [a, -1.0], [b, 1.0], [a, 1.0]]:
			var u: float = (q[0][0] - d.s[0]) / float(d.s[2] - d.s[0])
			vert(q[0], q[1], Vector2(lerpf(d.t[0] + 3, d.t[2] - 3, u), lerpf(d.t[1] + 8, d.t[3] - 8, (1.0 - q[1]) * 0.5)))
	for end in [[o[0], o[2 * n - 1], d.f, 1.0], [o[n - 1], o[n], d.r, -1.0]]:
		var r: Array = end[2]
		for q in [[end[0], -1.0], [end[0], 1.0], [end[1], 1.0], [end[0], -1.0], [end[1], 1.0], [end[1], -1.0]]:
			var v: float = r[1] + 4 if q[0] == end[0] else r[3] - 4
			vert(q[0], q[1], Vector2((r[0] + r[2]) * 0.5 - q[1] * end[3] * (r[2] - r[0]) * 0.45, v))
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/cars/fleet.png")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = mat
	var underbody := MeshInstance3D.new()
	var underbody_mesh := BoxMesh.new()
	underbody_mesh.size = Vector3(maxf(0.8, d.W * 0.86), 0.16, maxf(1.0, d.L * 0.88))
	underbody.mesh = underbody_mesh
	var underbody_mat := StandardMaterial3D.new()
	underbody_mat.albedo_color = Color("202329")
	underbody_mat.roughness = 0.95
	underbody.material_override = underbody_mat
	underbody.position.y = 0.05
	add_child(underbody)
	add_child(m)
