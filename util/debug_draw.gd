extends Node

@onready var draw_debug: MeshInstance3D = $DrawDebugMesh

func _physics_process(_delta: float) -> void:
	_clear_lines()

func _clear_lines():
	if draw_debug.mesh is ImmediateMesh:
		draw_debug.mesh.clear_surfaces()

func draw_line(pointA : Vector3, pointB : Vector3, color: Color = Color.BLACK):
	if pointA.is_equal_approx(pointB):
		return

	if draw_debug.mesh is ImmediateMesh:
		draw_debug.mesh.surface_begin(Mesh.PRIMITIVE_LINES)
		draw_debug.mesh.surface_set_color(color)
		draw_debug.mesh.surface_add_vertex(pointA)
		draw_debug.mesh.surface_add_vertex(pointB)
		draw_debug.mesh.surface_end()

func draw_line_relative(pointA : Vector3, pointB : Vector3, color: Color = Color.PURPLE):
	draw_line(pointA, pointA+pointB, color)

## Based on Raycast3D debug shape https://github.com/godotengine/godot/blob/44e399ed5fa895f760b2995e59788bdb49782666/scene/3d/ray_cast_3d.cpp#L397C2-L408C3
func draw_line_relative_thick(pointA : Vector3, pointB : Vector3, thickness: float = 2.0, color: Color = Color.BLACK):
	pointB = pointA+pointB

	if pointA.is_equal_approx(pointB):
		return
	if draw_debug.mesh is ImmediateMesh:
		draw_debug.mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		draw_debug.mesh.surface_set_color(color)
#
		var scale_factor := 100.0

		var dir := pointA.direction_to(pointB)
		var EPISILON = 0.00001

		# Draw cube line
		var normal := Vector3(-dir.y, dir.x, 0).normalized() \
			if (abs(dir.x) + abs(dir.y) > EPISILON) \
			else Vector3(0, -dir.z, dir.y).normalized()
		normal *= thickness / scale_factor

		var vertices_strip_order = [4, 5, 0, 1, 2, 5, 6, 4, 7, 0, 3, 2, 7, 6]
		var localB = (pointB-pointA)
		# Calculates line mesh at origin
		for v in range(14):
			var vertex = normal if \
				vertices_strip_order[v] < 4 else \
				normal + localB
			var final_vert = vertex.rotated(dir,
				PI * (0.5 * (vertices_strip_order[v] % 4) + 0.25))
			# Offset to real position
			final_vert += pointA
			draw_debug.mesh.surface_add_vertex(final_vert)
		draw_debug.mesh.surface_end()

func draw_line_relative_thick_pointy(pointA : Vector3, pointB : Vector3, thickness: float = 2.0, color: Color = Color.BLACK):
	pointB = pointA+pointB

	if pointA.is_equal_approx(pointB):
		#print("Same start/end line")
		return
	if draw_debug.mesh is ImmediateMesh:
		draw_debug.mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		draw_debug.mesh.surface_set_color(color)
#
		var scale_factor := 100.0

		var dir := pointA.direction_to(pointB)
		var EPISILON = 0.00001

		# Draw cube line
		var normal := Vector3(-dir.y, dir.x, 0).normalized() \
			if (abs(dir.x) + abs(dir.y) > EPISILON) \
			else Vector3(0, -dir.z, dir.y).normalized()
		normal *= thickness / scale_factor

		var vertices_strip_order = [4, 5, 0, 1, 2, 5, 6, 4, 7, 0, 3, 2, 7, 6]
		var localB = (pointB-pointA)
		# Calculates line mesh at origin
		for v in range(14):
			var vertex = normal if \
				vertices_strip_order[v] < 4 else \
				normal /3.0 + localB
			var final_vert = vertex.rotated(dir,
				PI * (0.5 * (vertices_strip_order[v] % 4) + 0.25))
			# Offset to real position
			final_vert += pointA
			draw_debug.mesh.surface_add_vertex(final_vert)
		draw_debug.mesh.surface_end()

# Testing
func _ready() -> void:
	#drawLineRelative(Vector3.ZERO, Vector3.UP*10)
	#drawLineRelative(Vector3.UP, Vector3.LEFT*10)

	#drawLineRelativeThick(Vector3.UP, Vector3.LEFT*2+Vector3.UP*2+Vector3.FORWARD*5, 5, Color.PURPLE)
	#drawLineRelativeThick(Vector3.ZERO, Vector3.UP*10)
	pass
