extends SceneTree
## 정령 하루 사용 횟수 테스트(저장하지 않는다). 실행: godot --headless --path . -s res://tests/test_spirit_day.gd
var fails := 0

func check(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL: ", what)

func _init() -> void:
	Save.readonly = true
	Save.spirit_day = {}
	Save.items.erase("spirit_call")
	check(Save.spirit_free_left() == Data.SPIRIT_DAILY, "처음엔 무료 전부")
	for k in Data.SPIRIT_DAILY:
		check(Save.spirit_use() == "free", "무료 %d번째" % (k + 1))
	check(Save.spirit_free_left() == 0, "무료 다 씀")
	check(Save.spirit_use() == "", "부름 없으면 못 데려감")
	Save.add_consumable("spirit_call", 2)
	check(Save.spirit_use() == "call", "부름 사용")
	check(Save.item_count("spirit_call") == 1, "부름 1개 남음")
	# 날짜가 바뀌면 다시 찬다
	Save.spirit_day = {"date": "2000-01-01", "used": 3}
	check(Save.spirit_free_left() == Data.SPIRIT_DAILY, "다음 날 다시 참")
	check(Save.spirit_use() == "free" and int(Save.spirit_day["used"]) == 1 and Save.spirit_day["date"] == Save.today(), "다음 날 첫 사용")
	check(Data.CONSUMABLE_IDS.has("spirit_call") and Data.CONSUMABLES.has("spirit_call"), "상점 목록에 있음")
	print("RESULT fails=%d" % fails)
	quit(1 if fails > 0 else 0)
