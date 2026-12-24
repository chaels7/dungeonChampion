extends SceneTree
## 한 판 더 요소(meta.gd): 보상 카드, 별, 도감, 오늘의 던전, 탑
var fails := 0

func ok(c: bool, msg: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", msg)

func _init() -> void:
	Save.readonly = true
	Save.meta = {}
	Save.stage_clear = 0
	Save.items = {}
	# 카드: 3장, 패배는 전설 없음, 고를 장수
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for n in 300:
		var cs := Meta.roll_cards(1 + n % 36, false, 50.0, rng)
		ok(cs.size() == 3, "cards 3")
		for c in cs:
			ok(int(c["grade"]) < 3, "no legend on defeat")
			ok(Data.reward_text(c["r"]) != "", "reward text")
	ok(Meta.card_grade(true, 0.0, 0.0) == 0 and Meta.card_grade(true, 0.0, 0.999) == 3, "grade ends")
	ok(Meta.card_picks(true, 3, 100.0) == 2 and Meta.card_picks(true, 2, 100.0) == 1, "picks win")
	ok(Meta.card_picks(false, 0, 1.0) == 0 and Meta.card_picks(false, 0, 9999.0) == 1, "picks lose")
	# 별: 비트, 다시 깨면 합쳐짐, 예전 저장은 별 1개
	ok(Meta.star_bits(false, 1.0, 0.0, 100.0) == 0, "no stars on defeat")
	ok(Meta.star_bits(true, 0.4, 50.0, 100.0) == 5 and Meta.star_bits(true, 0.9, 500.0, 100.0) == 3, "bits")
	ok(Meta.add_stars(1, 5) == 2 and Meta.add_stars(1, 3) == 1 and Meta.add_stars(1, 7) == 0, "add stars")
	ok(Meta.star_count(1) == 3, "count 3")
	Save.stage_clear = 2
	ok(Meta.star_count(2) == 1, "old save star")
	# 장 보상: 6개에서 한 번만
	var g0 := Save.gold
	ok(Meta.star_claims("warrior").is_empty(), "4 stars no reward")
	Meta.add_stars(2, 7)
	var cl := Meta.star_claims("warrior")
	ok(cl.size() == 1 and Save.gold == g0 + 150, "6 stars reward once: %s" % str(cl))
	ok(Meta.star_claims("warrior").is_empty(), "no double claim")
	ok(int(Meta.star_next(1)["need"]) == 12, "next 12")
	# 도감: 변종·직업 꼬리를 떼고 한 번만, 대상이 아니면 무시
	var w: String = Data.WEAPON_ITEMS[0]["id"]
	ok(Meta.seen("w", w + "~x") and not Meta.seen("w", w), "weapon base once")
	ok(not Meta.seen("w", "nope") and not Meta.seen("m", "999") and not Meta.seen("u", "g_any_ring_a_1"), "ignore unknown")
	var u: String = Data.UNIQUE_GEAR[0]["id"]
	ok(Meta.seen("u", u + "@mage") and Meta.has_seen("u", u), "unique base")
	ok(Meta.codex_count() == 2 and Meta.codex_total() == Meta.codex_all("m").size() + Data.WEAPON_ITEMS.size() + Data.UNIQUE_GEAR.size() + Data.RELICS.size(), "counts")
	ok(Meta.codex_claims("warrior").is_empty() and Meta.codex_might() == 1.0, "no tier yet")
	for t in Data.MON_SPRITE.size():
		Meta.seen("m", str(t))
	var tiers := Meta.codex_reached()
	ok(tiers >= 1 and Meta.codex_claims("warrior").size() == tiers and Meta.codex_claims("warrior").is_empty(), "codex tier claim once")
	ok(is_equal_approx(Meta.codex_might(), 1.0 + 0.01 * tiers), "codex bonus")
	# 오늘의 던전: 하루 동안 같고, 깬 스테이지 안, 보상 하루 한 번
	var a := Meta.dd_today("2026-12-24")
	ok(str(a) == str(Meta.dd_today("2026-12-24")) and a["rules"].size() == 2 and a["rules"][0] != a["rules"][1], "dd stable")
	for d in 40:
		ok(int(Meta.dd_today("2026-11-%02d" % d)["stage"]) <= 2, "dd stage in cleared")
	var k := Meta.mode_k(["glass", "feast", "sage"])
	ok(is_equal_approx(k["might"], 1.5) and is_equal_approx(k["taken"], 1.5) and int(k["ult"]) == 2 and is_equal_approx(k["xp"], 1.5) and is_equal_approx(k["hp"], 1.0), "mode_k")
	ok(Meta.dd_clear(2, "warrior") != "" and Meta.dd_clear(2, "warrior") == "" and Meta.dd_done(), "dd once a day")
	# 탑: 층이 오르고, 같은 층 보상은 한 번, 스테이지는 깬 곳 안에서 돈다
	ok(Meta.tower_floor() == 1 and Meta.tower_clear(1, "warrior") != "" and Meta.tower_clear(1, "warrior") == "" and Meta.tower_floor() == 2, "tower")
	ok(Meta.tower_stage(1) == 1 and Meta.tower_stage(2) == 2 and Meta.tower_stage(3) == 1, "tower stage cycle")
	ok(float(Meta.tower_k(11)["hp"]) > float(Meta.tower_k(10)["hp"]) and is_equal_approx(Meta.tower_k(1)["hp"], 1.0), "tower grows")
	ok(Meta.tower_reward(10).has("weapon") and Meta.tower_reward(5).has("item") and not Meta.tower_reward(3).has("item"), "tower reward")
	# 저장 왕복(JSON은 숫자를 실수로 돌려준다)
	Save.meta = JSON.parse_string(JSON.stringify(Save.meta))
	ok(Meta.star_count(1) == 3 and Meta.tower_best() == 1 and Meta.codex_tier() == tiers and Meta.has_seen("u", u) and Meta.star_claimed(1, 0), "json round trip")
	# 등급 상한: 초반 스테이지에서는 높은 등급이 나오지 않는다
	ok(Data.gear_cap(1) == 1 and Data.gear_cap(3) == 2 and Data.gear_cap(6) == 3 and Data.gear_cap(12) == 4 and Data.wgrade_cap(1) == 2, "caps")
	ok(Data.unique_k(1) == 0.0 and Data.unique_k(6) == 1.0, "no set items early")
	for n in 400:
		ok(Data.roll_wgrade(1, true, false, 200.0) <= 2 and Data.roll_wgrade(4, true, true, 200.0) <= 3, "wgrade cap")
		ok(Data.roll_shop_tier(1, 200.0) <= 1 and Data.roll_shop_tier(0, 200.0) <= 1 and Data.roll_shop_tier(4, 200.0) <= 2, "gear tier cap")
		for g in 4:
			var cr := Meta.card_reward(g, 1 + n % 5, rng)
			ok(int(cr.get("weapon", 0)) <= Data.wgrade_cap(1 + n % 5), "card weapon cap")
	# 기술 게이지 옵션: 장비에 최대·회복이 있고 설명이 나온다
	ok(Data._sp_text("res_max", 10.0) != "res_max" and Data._sp_text("res_gain", 0.1) != "", "gauge option text")
	print("RESULT fails=%d" % fails)
	quit()
