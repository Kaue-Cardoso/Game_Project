@tool
extends EditorScenePostImport
## Completa as normais das paredes estáticas sem alterar o GLB de origem.


func _post_import(scene: Node) -> Object:
	_correct_node(scene)
	return scene


func _correct_node(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		node.mesh = _correct_mesh(node.mesh)

	for child in node.get_children():
		_correct_node(child)


func _correct_mesh(original: Mesh) -> Mesh:
	# Este importador se destina ao mapa estático, formado por triângulos.
	for surface_index in range(original.get_surface_count()):
		if original.surface_get_primitive_type(surface_index) != Mesh.PRIMITIVE_TRIANGLES:
			push_warning("Mapa: superfície não triangular preservada sem correção.")
			return original

	var corrected := ArrayMesh.new()
	for surface_index in range(original.get_surface_count()):
		var arrays: Array = original.surface_get_arrays(surface_index)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = (
			arrays[Mesh.ARRAY_INDEX]
			if arrays[Mesh.ARRAY_INDEX] != null
			else PackedInt32Array()
		)
		var builder := SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		builder.set_smooth_group(-1)

		# Desenrola os índices para manter cantos retos entre as paredes.
		var vertex_count: int = indices.size() if not indices.is_empty() else vertices.size()
		for offset in range(vertex_count):
			var index: int = indices[offset] if not indices.is_empty() else offset
			if arrays[Mesh.ARRAY_TEX_UV] != null:
				builder.set_uv(arrays[Mesh.ARRAY_TEX_UV][index])
			if arrays[Mesh.ARRAY_TEX_UV2] != null:
				builder.set_uv2(arrays[Mesh.ARRAY_TEX_UV2][index])
			if arrays[Mesh.ARRAY_COLOR] != null:
				builder.set_color(arrays[Mesh.ARRAY_COLOR][index])
			builder.add_vertex(vertices[index])

		builder.generate_normals()
		if arrays[Mesh.ARRAY_TEX_UV] != null:
			builder.generate_tangents()
		builder.set_material(original.surface_get_material(surface_index))
		builder.commit(corrected)

	return corrected
