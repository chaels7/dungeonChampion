class_name AtlasData
extends RefCounted
## assets/atlas.png + atlas.json을 읽는다. 아틀라스는 tools/pack_atlas.py 가 만든다(docs/atlas/23_pack_and_wire.md).
## json: frames{id:[x,y,w,h]}, ws{id:월드 배율}, pv{id:[피벗x,피벗y]}, anims{접두어:프레임 수}
var texture: Texture2D
var floor_texture: Texture2D
var width := 512.0
var height := 256.0
var frames := {}
var ws := {}
var pv := {}
var anims := {}
## base_path: 확장자 없는 경로. 공용은 res://assets/atlas, 직업 전용은 res://assets/atlas_<직업>
func _init(base_path: String = "res://assets/atlas") -> void:
	texture = load(base_path + ".png")
	if base_path == "res://assets/atlas":
		floor_texture = load("res://assets/floor.png")
	var f := FileAccess.open(base_path + ".json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	width = d["w"]
	height = d["h"]
	frames = d["frames"]
	ws = d.get("ws", {})
	pv = d.get("pv", {})
	anims = d.get("anims", {})
## 직업 전용 아틀라스(tools/pack_atlas.py가 직업 그림이 있을 때만 만든다). 없으면 null.
static func load_class(id: String) -> AtlasData:
	var path := "res://assets/atlas_" + id
	if not ResourceLoader.exists(path + ".png") or not FileAccess.file_exists(path + ".json"):
		return null
	return AtlasData.new(path)
## 단일 프레임 또는 애니메이션(prefix_0..)이 있는지
func has_any(id: String) -> bool:
	return frames.has(id) or anims.has(id)
func has_frame(name: String) -> bool:
	return frames.has(name)
## 정규화된 UV 사각형 (x, y, w, h)
func uv(name: String) -> Vector4:
	var r: Array = frames[name]
	return Vector4(r[0] / width, r[1] / height, r[2] / width, r[3] / height)
## 프레임의 아틀라스 픽셀 크기
func size(name: String) -> Vector2:
	var r: Array = frames[name]
	return Vector2(r[2], r[3])
## 화면(월드)에서 그릴 크기 = 아틀라스 크기 × 시트별 배율
func world_size(name: String) -> Vector2:
	return size(name) * float(ws.get(name, 1.0))
func region(name: String) -> Rect2:
	var r: Array = frames[name]
	return Rect2(r[0], r[1], r[2], r[3])
## 애니메이션 프레임 수 (prefix_0, prefix_1 ...). 없으면 0
func count(prefix: String) -> int:
	return int(anims.get(prefix, 0))
func has_anim(prefix: String) -> bool:
	return anims.has(prefix)
## 애니메이션의 UV 목록. white=true면 흰색 피격판(#w)
func uvs(prefix: String, white: bool = false) -> Array[Vector4]:
	var out: Array[Vector4] = []
	for i in count(prefix):
		var nm := "%s_%d%s" % [prefix, i, "#w" if white else ""]
		out.append(uv(nm) if frames.has(nm) else uv("%s_%d" % [prefix, i]))
	return out
func world_sizes(prefix: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in count(prefix):
		out.append(world_size("%s_%d" % [prefix, i]))
	return out
## 피벗이 발바닥(아래)인 프레임에서, 그림 중심이 발바닥보다 얼마나 위인지(월드 px)
func center_lift(name: String) -> float:
	var p = pv.get(name)
	if p == null:
		return 0.0
	var s := float(ws.get(name, 1.0))
	return (float(p[1]) - size(name).y * 0.5) * s
