extends Node3D

# Low-poly sedan textured from a reference sheet (pixel coordinates of that image)
const S := 0.0046
const SHEET := Vector2(1536, 1024)
const OUTLINE := [Vector2(30, 268), Vector2(28, 178), Vector2(60, 152), Vector2(120, 128), Vector2(285, 107), Vector2(355, 72), Vector2(425, 45), Vector2(530, 33), Vector2(640, 37), Vector2(735, 56), Vector2(860, 96), Vector2(950, 90), Vector2(943, 122), Vector2(960, 212), Vector2(950, 255), Vector2(855, 275), Vector2(110, 278)]

var st := SurfaceTool.new()

func half(py: float) -> float:
	return 0.95 if py > 110.0 else lerpf(0.68, 0.95, clampf((py - 32.0) / 78.0, 0.0, 1.0))

func point(p: Vector2, x: float) -> Vector3:
	return Vector3(x, (312.0 - p.y) * S, (p.x - 494.0) * S)

func vert(p: Vector2, x: float, uv: Vector2):
	st.set_uv(uv / SHEET)
	st.add_vertex(point(p, x))

func _ready():
	var tex: Texture2D = load("res://assets/cars/blue_sedan.png")
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(PackedVector2Array(OUTLINE))
	for side in [-1.0, 1.0]:
		for i in tris:
			var p: Vector2 = OUTLINE[i]
			var uv := p if side < 0 else Vector2(1004.0 - p.x, p.y + 303.0)
			vert(p, side * half(p.y), uv)
	for i in OUTLINE.size():
		var a: Vector2 = OUTLINE[i]
		var b: Vector2 = OUTLINE[(i + 1) % OUTLINE.size()]
		var quad := [[a, -1.0], [b, -1.0], [b, 1.0], [a, -1.0], [b, 1.0], [a, 1.0]]
		for q in quad:
			var p: Vector2 = q[0]
			var k: float = q[1]
			var uv := Vector2(12.0 + (p.x - 25.0) * 0.775, 802.0 - k * 128.0)
			if a.y > 268.0 and b.y > 250.0:
				uv = Vector2(1300, 800)
			elif a.x < 65.0 and b.x < 65.0:
				uv = Vector2(1280.0 - k * 200.0, p.y)
			elif a.x > 925.0 and b.x > 925.0:
				uv = Vector2(1284.0 + k * 190.0, p.y + 311.0)
			vert(p, k * half(p.y), uv)
	add_mesh(st.commit(), tex)
	for px in [188.0, 771.0]:
		for side in [-1.0, 1.0]:
			wheel(px, side, tex)
	underbody()

func underbody():
	var chassis := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.72, 0.16, 3.8)
	chassis.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("20252b")
	material.roughness = 0.95
	chassis.material_override = material
	chassis.position = Vector3(0, 0.07, 0)
	add_child(chassis)

func wheel(px: float, side: float, tex: Texture2D):
	var w := SurfaceTool.new()
	w.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := Vector2(px, 240)
	var r := 72.0
	for i in 16:
		var a := Vector2.from_angle(i * TAU / 16.0) * r
		var b := Vector2.from_angle((i + 1) * TAU / 16.0) * r
		for p in [Vector2.ZERO, a, b]:
			w.set_uv((c + p) / SHEET)
			w.add_vertex(point(c + p, side * 1.0))
		for q in [[a, 1.0], [b, 1.0], [b, 0.7], [a, 1.0], [b, 0.7], [a, 0.7]]:
			w.set_uv(Vector2(188, 172) / SHEET)
			w.add_vertex(point(c + q[0], side * q[1]))
	add_mesh(w.commit(), tex)

func add_mesh(mesh: ArrayMesh, tex: Texture2D):
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	add_child(m)
