extends SceneTree
## 광고 골드 테스트(가짜 광고, 저장하지 않는다). 실행: godot --headless --path godot -s res://tests/test_ads.gd
var fails := 0
var msgs: Array = []

func check(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL: ", what)

func _initialize() -> void:
	Save.readonly = true
	Save.ad_day = ""
	Save.gold = 0
	check(Save.ad_ready(), "처음엔 받을 수 있음")
	check(Save.credit_ad(100) and Save.gold == 100, "광고 골드 지급")
	check(not Save.ad_ready() and Save.ad_day == Save.today(), "하루 1번")
	check(not Save.credit_ad(100) and Save.gold == 100, "같은 날 두 번 안 됨")
	check(int(Save.ledger()[0]) >= 100, "장부에 번 골드로 들어감")
	Save.ad_day = "2000-01-01"
	check(Save.ad_ready(), "다음 날 다시")
	Save.ad_day = "2999-01-01"
	check(not Save.ad_ready(), "시계를 되돌려도 다시 못 받음")

	# 가짜 광고로 3편 묶음: 다 봐야 지급
	Save.ad_day = ""
	Save.gold = 0
	var ads := Ads.new()
	root.add_child(ads)
	ads.changed.connect(func(m: String): msgs.append(m))
	ads.start(true)
	check(ads.available(), "가짜 광고 준비")
	ads.watch(2)
	check(ads.busy() and ads.tier == 2, "보기 시작")
	ads.watch(0)
	check(ads.tier == 2, "보는 중에는 다른 묶음 안 됨")
	for k in 2:
		ads._process(Ads.MOCK_SEC + 0.1)
	check(ads.seen == 2 and Save.gold == 0, "2편까지는 아직 지급 안 됨")
	check(ads.progress_text(2) != "", "진행 글")
	ads._process(Ads.MOCK_SEC + 0.1)
	check(Save.gold == int(Ads.TIERS[2]["gold"]), "3편 다 보면 지급 (%d)" % Save.gold)
	check(ads.tier == -1 and not ads.busy(), "끝나면 비움")
	check(not Save.ad_ready(), "받은 뒤 오늘은 끝")
	ads.watch(0)
	check(not ads.busy() and Save.gold == int(Ads.TIERS[2]["gold"]), "오늘 받았으면 더 못 봄")
	check(str(msgs.back()) != "", "안내 문구")
	print("RESULT fails=%d" % fails)
	quit(1 if fails > 0 else 0)
