class_name MM
extends RefCounted
## MultiMesh 한 개 = 드로우콜 한 번. 인스턴스당 16 float 버퍼를 직접 채워 한 번에 업로드한다.
## 레이아웃: [xx, yx, 0, ox, xy, yy, 0, oy,  r, g, b, a,  uvx, uvy, uvw, uvh]

var node: MultiMeshInstance2D
var mm: MultiMesh
var buf := PackedFloat32Array()
var cap: int


func _init(tex: Texture2D, mat: Material, capacity: int) -> void:
	cap = capacity
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector2Array([Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = capacity
	mm.visible_instance_count = 0
	# 엔진이 인스턴스 위치로 계산하는 표시 영역은 buffer를 직접 갱신하면 따라오지 않는다.
	# 그러면 시작 위치를 벗어난 순간 화면 밖으로 판정돼 사라지므로(주인공 소멸 버그), 월드 전체를 덮는 고정 영역을 쓴다.
	mm.custom_aabb = AABB(Vector3(-1.0e6, -1.0e6, -1.0), Vector3(2.0e6, 2.0e6, 2.0))
	buf.resize(capacity * 16)

	node = MultiMeshInstance2D.new()
	node.multimesh = mm
	node.texture = tex
	node.material = mat
	# 셰이더(sprite/silhouette)가 도트 경계를 직접 처리하므로 linear 샘플링이 필요하다.
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func set_count(n: int) -> void:
	mm.visible_instance_count = n


func upload() -> void:
	mm.buffer = buf


## 회전/색까지 모두 지정하는 일반 경로 (몬스터처럼 대량인 경우는 직접 버퍼를 쓴다)
func put(i: int, x: float, y: float, sx: float, sy: float, rot: float, uv: Vector4, col: Color) -> void:
	var o := i * 16
	if rot == 0.0:
		buf[o] = sx
		buf[o + 1] = 0.0
		buf[o + 4] = 0.0
		buf[o + 5] = sy
	else:
		var c := cos(rot)
		var s := sin(rot)
		buf[o] = c * sx
		buf[o + 1] = -s * sy
		buf[o + 4] = s * sx
		buf[o + 5] = c * sy
	buf[o + 3] = x
	buf[o + 7] = y
	buf[o + 8] = col.r
	buf[o + 9] = col.g
	buf[o + 10] = col.b
	buf[o + 11] = col.a
	buf[o + 12] = uv.x
	buf[o + 13] = uv.y
	buf[o + 14] = uv.z
	buf[o + 15] = uv.w
