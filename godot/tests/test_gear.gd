extends SceneTree
## 실행: godot --headless --path . -s res://tests/test_gear.gd
var fails := 0

func check(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL: ", what)

func _init() -> void:
	Save.readonly = true
	Save.sel_char = "warrior"
	Save.gearsets = {}
	Save.gear_cls = ""
	Save.use_class("warrior")
	Save.ubag = {}
	# 장비 카탈로그: 직업마다 부위 5 × 3종 × 5등급 + 공용(반지, 목걸이)
	for c in Data.CLASS_STATS:
		var ids := Data.gear_ids(c)
		check(ids.size() == (5 * 5 + 2 * 2 + 2 * 4) * Data.MAX_TIER, "gear ids %s %d" % [c, ids.size()])
		for id in ids:
			var gi := Data.gitem(id)
			check(not gi.is_empty() and Data.can_wear(id, c), "gitem " + id)
	check(Data.gear_ids("warrior", true).size() > 1000, "affix ids")
	var names := {}
	for c in Data.CLASS_STATS:
		for id in Data.gear_ids(c):
			names[Data.gitem(id)["noun"]] = true
	check(names.size() >= 140, "distinct names %d" % names.size())
	check(Data.gitem("g_mage_helm_0_1")["noun"] == "마법사 모자", "mage hat")
	check(Data.gitem("g_warrior_offhand_0_1")["noun"] == "철 방패", "warrior shield")
	check(not Data.can_wear("g_mage_helm_0_1", "warrior") and Data.can_wear("g_any_ring_0_1", "warrior"), "class restriction")
	check(Data.can_wear("g_paladin_neck_0_1", "paladin") and not Data.can_wear("g_paladin_neck_0_1", "mage"), "class jewelry")
	check(Data.gitem("g_paladin_neck_0_1")["noun"] == "성스러운 목걸이" and Data.gitem("g_mage_armor_3_1")["noun"] == "대마법사의 옷", "new names")
	var kinds_seen := {}
	for _j in 400:
		var gg := Data.gitem(Data.roll_gear("paladin", 1))
		kinds_seen[gg["cls"] + gg["kind"]] = true
	check(kinds_seen.has("paladinneck") and kinds_seen.has("anyneck") and kinds_seen.has("paladinboots"), "roll covers class jewelry %s" % str(kinds_seen.keys()))
	check(Data.gitem("g_bad_helm_0_1").is_empty() and Data.gitem("g_mage_helm_9_1").is_empty() and Data.gitem("g_mage_helm_0_6").is_empty() and Data.gitem("g_mage_helm_0_1~nope").is_empty(), "bad ids")
	var fx := Data.gitem("g_mage_helm_0_2~fire")
	check(fx["pre"] != "" and float(fx["st"].get("int", 0)) > float(Data.gitem("g_mage_helm_0_2")["st"].get("int", 0)) - 0.01, "affix item")
	check(float(Data.gitem("g_mage_helm_0_5")["st"]["int"]) > float(Data.gitem("g_mage_helm_0_1")["st"]["int"]), "tier scales stats")
	for _i in 200:
		var rid := Data.roll_gear("elf", 2)
		check(Data.can_wear(rid, "elf") and Data.utier(rid) == 2, "roll_gear " + rid)
	# 장착: 다른 직업 장비는 못 낀다, 교체 시 이전 장비는 가방으로
	Save.add_unique("g_warrior_helm_0_1", 7)
	Save.add_unique("g_mage_helm_0_1")
	check(Save.equip_unique("g_mage_helm_0_1") == "", "cannot wear other class")
	check(Save.equip_unique("g_warrior_helm_0_1") == "helm" and Save.ucount("g_warrior_helm_0_1") == 6 and int(Save.gear["helm"]) == 1, "equip helm")
	# 합성 3 -> 1, 접두어 유지
	check(Save.combine_gear("g_warrior_helm_0_1") == "g_warrior_helm_0_2" and Save.ucount("g_warrior_helm_0_1") == 3, "combine")
	Save.add_unique("g_warrior_helm_1_3~fire", 3)
	check(Save.combine_gear("g_warrior_helm_1_3~fire") == "g_warrior_helm_1_4~fire", "combine keeps affix")
	check(Save.combine_gear("g_warrior_boots_0_1") == "", "combine without items fails")
	Save.add_unique("g_any_ring_0_5", 3)
	check(not Save.can_combine_gear("g_any_ring_0_5"), "mythic cannot combine")
	check(Save.equip_unique("g_warrior_helm_0_2") == "helm" and Save.ucount("g_warrior_helm_0_1") == 4, "swap returns old")
	# 반지: 빈 칸 -> 낮은 등급 칸
	check(Save.equip_unique("g_any_ring_0_5") == "ring1", "ring1 first")
	Save.add_unique("g_any_ring_1_2")
	check(Save.equip_unique("g_any_ring_1_2") == "ring2", "ring2 second")
	Save.add_unique("g_any_ring_2_3")
	check(Save.equip_unique("g_any_ring_2_3") == "ring2" and Save.ucount("g_any_ring_1_2") == 1, "replace lower ring")
	Save.add_unique("g_any_neck_0_2")
	check(Save.equip_unique("g_any_neck_0_2") == "neck", "neck slot")
	Save.add_unique("g_warrior_offhand_1_2")
	check(Save.equip_unique("g_warrior_offhand_1_2") == "offhand", "offhand slot")
	# 해제
	Save.unequip("helm")
	check(not Save.gear_u.has("helm") and Save.ucount("g_warrior_helm_0_2") == 1, "unequip")
	# 직업마다 장착이 따로
	var wset := Save.gear_u.duplicate()
	Save.use_class("mage")
	check(Save.gear_u.is_empty(), "mage starts bare")
	check(Save.equip_unique("g_mage_helm_0_1") == "helm", "mage hat equip")
	Save.use_class("warrior")
	check(Save.gear_u == wset, "warrior gear kept")
	Save.use_class("mage")
	check(Save.gear_u.get("helm", "") == "g_mage_helm_0_1", "mage gear kept")
	var all := Save._all_gearsets()
	check(all.has("warrior") and all.has("mage"), "all gearsets")
	Save.use_class("warrior")
	# 능력치 계산: 칸 기본 효과 + 장비 능력치(core) + 행운
	var st := Data.gear_stats({"armor": 2, "boots": 1})
	check(is_equal_approx(st["hp"], 40.0) and is_equal_approx(st["speed"], 0.06), "gear_stats")
	var st2 := Data.gear_stats({"helm": 2, "neck": 2}, {"helm": "g_mage_helm_0_2", "neck": "g_any_neck_0_2"})
	check(float(st2["core"].get("int", 0)) > 0.0 and float(st2["luck"]) >= 4.0, "gear core + neck luck %s" % str(st2))
	check(Data.TIER_NAMES.size() == Data.MAX_TIER and Data.TIER_COLORS.size() == Data.MAX_TIER, "tier tables")
	# 직업마다 아이템 빨: 같은 장비라도 직업이 받는 힘이 다르다
	check(is_equal_approx(Data.gear_stats({"armor": 2}, {}, "warrior")["hp"], 56.0) and is_equal_approx(Data.gear_stats({"armor": 2}, {}, "mage")["hp"], 40.0), "warrior heavy armor")
	var rs := {"ring1": 2}
	var ru := {"ring1": "g_any_ring_3_2"}
	check(float(Data.gear_stats(rs, ru, "mage")["luck"]) > float(Data.gear_stats(rs, ru, "warrior")["luck"]) * 1.5, "mage jewelry")
	check(is_equal_approx(float(Data.gear_stats(rs, ru, "elf")["luck"]), float(Data.gear_stats(rs, ru, "warrior")["luck"]) * 2.0), "elf luck x2")
	var ax_u := {"helm": "g_necromancer_helm_0_2~fire"}
	var nb := float(Data.gear_stats({"helm": 2}, ax_u, "necromancer")["core"].get("str", 0.0))
	var nb0 := float(Data.gear_stats({"helm": 2}, ax_u, "")["core"].get("str", 0.0))
	check(nb > 0.0 and is_equal_approx(nb, nb0 * 2.0), "necro affix x2 %f %f" % [nb, nb0])
	var su := {"helm": "u_lich_crown@paladin", "armor": "u_bone_plate@paladin"}
	var sk4 := {"helm": 4, "armor": 4}
	var gp := Data.gear_stats(sk4, su, "paladin")
	var gq0 := Data.gear_stats(sk4, su, "")
	check(float(gp["core"].get("vit", 0.0)) > float(gq0["core"].get("vit", 0.0)) * 1.3 and gp["hp"] > gq0["hp"], "paladin set items")
	for c in Data.CLASS_STATS:
		check(Data.CLASS_AFFINITY.has(c), "affinity " + c)
	# 능력치: 레벨·숙련으로 오르고, 기본치에서는 효과 없음
	for c in Data.CLASS_STATS:
		var s1 := Data.class_stats(c, 1, 1)
		var e1 := Data.stat_effects(s1, c)
		check(is_equal_approx(e1["might"], 1.0) and is_equal_approx(e1["hp"], 0.0) and is_equal_approx(e1["res_taken"], 1.0), "base effects " + c)
		var s30 := Data.class_stats(c, 30, 10)
		check(Data.stat_effects(s30, c)["might"] > 1.05, "level grows might " + c)
		for k in Data.CORE_STATS:
			check(float(s30[k]) >= float(s1[k]), "stat grows %s %s" % [c, k])
	# 레벨업 한 번 = 능력치 LEVEL_POINTS점 (카드 대신 자동 분배)
	for c in Data.CLASS_STATS:
		var a1 := Data.class_stats(c, 1, 1)
		var a11 := Data.class_stats(c, 11, 1)
		var sum_d := 0.0
		for k in Data.CORE_STATS:
			sum_d += float(a11[k]) - float(a1[k])
		check(absf(sum_d - Data.LEVEL_POINTS * 10.0) < 0.01, "level points " + c)
	# 기술서·부적 드롭 게이지: 점점 더 많은 처치가 필요하다. 1스테이지(처치 3천)에 15~30개
	check(Loot.up_need(1) > Loot.up_need(0), "up need grows")
	var ups_n := 0
	var acc := 0.0
	for kk in 3000:
		acc += 1.0
		if acc >= Loot.up_need(ups_n):
			acc = 0.0
			ups_n += 1
	check(ups_n >= 15 and ups_n <= 30, "ups per stage1 %d" % ups_n)
	# 몬스터 표는 모두 같은 길이, 중간 보스·새 몬스터 이름
	var nmon := Data.MON_IDS.size()
	for arr in [Data.MON_SPRITE, Data.MON_SCALE, Data.MON_TINT, Data.MON_SPEED, Data.MON_HP, Data.MON_DMG, Data.MON_R, Data.MON_XP, Data.MON_MINT, Data.MON_WEIGHT, Data.MON_BONE]:
		check(arr.size() == nmon, "mon table size %d" % arr.size())
	check(Data.MIDBOSSES.size() == nmon - Data.MID_FIRST, "midboss count")
	check(Data.MON_NAMES2.size() == Data.MID_FIRST - Data.MON_NEW_FIRST, "new mon names")
	check(not Data.is_boss(Data.MID_FIRST) and Data.is_mid(Data.MID_FIRST) and Data.is_boss(Data.BOSS_FIRST + 5) and not Data.is_boss(Data.MON_NEW_FIRST), "type ranges")
	check(Data.stage_mid(1) < 0 and Data.stage_mid(3) == Data.MID_FIRST + 2 and Data.stage_mid(7) == Data.MID_FIRST, "stage mid")
	for stg_d in Data.STAGES:
		for mt in stg_d["mons"]:
			check(not Data.is_boss(mt) and not Data.is_mid(mt), "stage mons normal")
	for mb in Data.MIDBOSSES:
		check(not Data.is_boss(int(mb["summon"])) and not Data.is_mid(int(mb["summon"])), "mid summon normal")
	# 장마다 몬스터 특성, 스테이지 설명에 들어간다
	check(Data.CHAPTER_TRAITS.size() >= 4, "chapter traits")
	check(Data.mods_text(7).find(TranslationServer.translate("분열")) >= 0, "chapter trait text")
	var sw := Data.class_stats("warrior", 1, 1, {"res": 9999.0})
	check(is_equal_approx(Data.stat_effects(sw, "warrior")["res_taken"], 0.4), "res cap")
	check(Data.class_stats("mage", 1, 1)["int"] > Data.class_stats("mage", 1, 1)["str"], "mage int primary")
	check(Data.stat_effects(Data.class_stats("mage", 1, 1, {"int": 20.0}), "mage")["might"] > Data.stat_effects(Data.class_stats("mage", 1, 1, {"str": 20.0}), "mage")["might"], "mage int > str")
	# 소모품, 일일 임무, 출석, 숙련도 (진행 보상)
	Save.gold = 1000
	Save.items = {}
	check(Save.buy_consumable("ult_scroll") and Save.item_count("ult_scroll") == 1 and Save.gold == 1000 - int(Data.CONSUMABLES["ult_scroll"]["cost"]), "buy consumable")
	Save.add_consumable("potion", 5)
	check(Save.use_consumable("potion", 3) == 3 and Save.item_count("potion") == 2, "use consumable")
	check(Save.use_consumable("luck_charm") == 0, "use missing consumable")
	Save.daily = {}
	Save.daily_refresh()
	check((Save.daily["list"] as Array).size() == Data.DAILY_N, "daily list")
	var k0: String = Save.daily["list"][0]["key"]
	check(Save.daily_claim(0, "warrior") == "", "daily claim before done")
	Save.daily_add(k0, float(Save.daily["list"][0]["n"]))
	var g0 := Save.gold
	check(Save.daily_claim(0, "warrior") != "" and Save.gold > g0, "daily claim")
	check(Save.daily_claim(0, "warrior") == "", "daily claim twice")
	check(Save.daily_claim(-1, "warrior") == "", "bonus needs all")
	for i in range(1, Data.DAILY_N):
		Save.daily_add(Save.daily["list"][i]["key"], 99999.0)
		Save.daily_claim(i, "warrior")
	var sc := Save.item_count("ult_scroll")
	check(Save.daily_claim(-1, "warrior") != "" and Save.item_count("ult_scroll") == sc + 1, "daily bonus")
	Save.attend = {}
	var a1 := Save.attend_check("warrior")
	check(int(a1.get("day", 0)) == 1 and Save.attend_check("warrior").is_empty(), "attend once a day")
	Save.attend["last"] = "2000-01-01"
	check(int(Save.attend_check("warrior").get("day", 0)) == 2, "attend next day")
	Save.mastery = {}
	var lines := Save.add_mastery("mage", Data.mastery_need(1) + Data.mastery_need(2) + 5)
	check(Save.mastery_level("mage") == 3 and Save.mastery_xp("mage") == 5 and lines.size() == 2, "mastery level up")
	Save.add_mastery("mage", 999999)
	check(Save.mastery_level("mage") == Data.MASTERY_MAX, "mastery max")
	var wb := Save.wcount("w_mag_6") + Save.wcount("w_mag_6b")
	check(wb >= 1, "mastery legend weapon reward")
	Save._apply({"gold": 1, "items": {"potion": 3, "bogus": 2}, "mastery": {"elf": {"lv": 99, "xp": -5}}})
	check(Save.items.size() == 1 and Save.mastery_level("elf") == Data.MASTERY_MAX and Save.mastery_xp("elf") == 0, "apply validates progress")
	check(Data.luck_mult(50.0) == 1.5 and Data.luck_mult(-10.0) == 1.0, "luck mult")
	# 세트 장비: 직업 전용, 장소마다 3개
	Save.ubag = {}
	Save.gearsets = {}
	Save.gear_cls = ""
	Save.use_class("warrior")
	for c in Data.CLASS_STATS:
		for sd in Data.STAGES:
			var us := Data.uniques_of(int(sd["place"]), c)
			check(us.size() == 3, "uniques per place " + c)
			for u in us:
				check(not u.is_empty() and Data.can_wear(u["id"], c), "set item " + str(u.get("id", "?")))
	check(Data.unique("u_lich_crown@nobody").is_empty(), "bad set class")
	check(not Data.can_wear("u_lich_crown@mage", "warrior"), "set class only")
	Save.add_unique("u_lich_crown@warrior")
	Save.add_unique("u_bone_plate@warrior")
	Save.add_unique("u_grave_ring@warrior")
	Save.add_unique("u_lich_crown@mage")
	check(Save.equip_unique("u_lich_crown@mage") == "", "other class set")
	check(Save.equip_unique("u_lich_crown@warrior") == "helm" and int(Save.gear["helm"]) == Data.UNIQUE_TIER, "set helm")
	check(Save.equip_unique("u_bone_plate@warrior") == "armor" and Save.equip_unique("u_grave_ring@warrior") == "offhand", "set armor/offhand")
	var gs2 := Data.gear_stats(Save.gear, Save.gear_u)
	check(gs2["sp"].has("kill_burst") and gs2["sp"].has("thorns") and float(gs2["luck"]) >= 20.0, "set bonus 3 %s" % str(gs2))
	Save.add_unique("g_warrior_helm_0_3")
	Save.equip_unique("g_warrior_helm_0_3")
	check(Save.ucount("u_lich_crown@warrior") == 1 and Save.gear_u["helm"] == "g_warrior_helm_0_3", "normal replaces set")
	# 예전 저장(v4) 변환: 등급 가방, 등급 장착, 세트 원본, 이름 장비
	var n0: String = Data.named_gear()[0]["id"]
	Save._apply({"gold": 1, "sel_char": "mage", "chars": {"mage": true, "elf": true}, "bag": {"helm:2": 3, "ring:4": 1, "bogus:1": 2},
		"gear": {"helm": 4, "armor": 2, "ring1": 4}, "gear_u": {"helm": "u_lich_crown", "ring1": "u_grave_ring"},
		"ubag": {"u_lava_fist": 2, "nope": 1, n0: 1}})
	check(Save.gear_cls == "mage" and Save.gear_u.get("helm", "") == "u_lich_crown@mage", "old set equip -> class set %s" % str(Save.gear_u))
	check(Save.gear_u.get("armor", "") == "g_mage_armor_0_2", "old tier equip")
	check(not Save.gear_u.has("ring1"), "old set ring is offhand now")
	check(Save.ucount("g_mage_helm_0_2") == 3 and Save.ucount("g_any_ring_0_4") == 1 and Save.ucount("u_lava_fist@mage") == 2, "old bag %s" % str(Save.ubag))
	check(not Save.ubag.has("nope") and not Save.ubag.has("u_lava_fist"), "bad ids dropped")
	var cn := Save.convert_gear_id(n0, "mage")
	check(cn.begins_with("g_") and Save.ucount(cn) >= 1, "named converted " + cn)
	# 새 저장 왕복
	Save._apply({"gold": 1, "sel_char": "elf", "chars": {"mage": true, "elf": true}, "gearsets": {"elf": {"gear_u": {"helm": "g_elf_helm_0_3", "boots": "g_mage_boots_0_1"}}, "mage": {"gear_u": {"helm": "g_mage_helm_1_2"}}}})
	check(Save.gear_cls == "elf" and Save.gear_u.size() == 1 and int(Save.gear["helm"]) == 3, "gearsets load (bad class item dropped)")
	Save.use_class("mage")
	check(Save.gear_u.get("helm", "") == "g_mage_helm_1_2", "gearsets other class")
	Save.use_class("elf")
	# 직업마다 가방: 직업 장비는 그 직업 가방, 공용은 지금 직업. 크기와 용량
	Save.ubag = {}
	Save.ubags = {}
	Save.wbag = {}
	Save.gearsets = {}
	Save.gear_cls = ""
	Save.use_class("elf")
	Save.add_unique("g_mage_armor_0_1")
	Save.add_unique("g_any_ring_0_1")
	Save.add_unique("g_elf_armor_0_1", 2)
	check(Save.ucount("g_mage_armor_0_1") == 0 and Save.ucount("g_any_ring_0_1") == 1, "bag owner %s" % str(Save.ubags))
	check(Save.ubag_of("mage").get("g_mage_armor_0_1", 0) == 1, "mage bag")
	check(Data.item_size("u", "g_elf_armor_0_1") == 3 and Data.item_size("u", "g_any_ring_0_1") == 1 and Data.item_size("w", "w_war_1a") >= 1, "item sizes")
	check(Save.bag_load("elf") == 3 * 2 + 1 and Save.bag_load("mage") == 3, "bag load %d" % Save.bag_load("elf"))
	check(Save.bag_cap("warrior") > Save.bag_cap("mage"), "bag cap differs")
	Save.add_unique("g_elf_armor_0_1", (Save.bag_cap("elf") - Save.bag_load("elf")) / 3)
	Save.add_unique("g_elf_ring_0_1", Save.bag_cap("elf") - Save.bag_load("elf"))
	check(Save.bag_load("elf") == Save.bag_cap("elf") and not Save.bag_room("elf", "u", "g_elf_ring_0_1"), "bag full")
	Save.gold = 999999
	Save.gshop = []
	var full_off := Save.gshop_offers()
	var bought := 0
	for oi in full_off.size():
		if full_off[oi] != "" and Save.item_owner("u", full_off[oi]) == "elf" and Save.buy_gshop(oi) != "":
			bought += 1
	check(bought == 0 and Save.gold == 999999, "cannot buy when full %s" % str(full_off))
	var all_b := Save._all_ubags()
	check(all_b.has("elf") and all_b.has("mage"), "all ubags")
	Save.use_class("mage")
	check(Save.ucount("g_mage_armor_0_1") == 1, "switch class swaps bag")
	Save.use_class("elf")
	Save._apply({"gold": 1, "sel_char": "elf", "chars": {"mage": true, "elf": true}, "ubags": {"mage": {"g_mage_helm_0_2": 2, "g_any_neck_0_1": 1}, "elf": {"g_elf_boots_0_1": 1, "g_mage_boots_0_1": 1}}})
	check(Save.ucount("g_elf_boots_0_1") == 1 and Save.ubag_of("mage").get("g_mage_boots_0_1", 0) == 1 and Save.ubag_of("mage").get("g_any_neck_0_1", 0) == 1, "ubags load")
	Save.ubags = {}
	Save.ubag = {}
	# 장비 상점: 지금 직업 장비만
	Save.gold = 100000
	Save.gshop = []
	var offers := Save.gshop_offers()
	check(offers.size() == Save.GSHOP_N, "gshop size")
	for oid in offers:
		check(Data.can_wear(str(oid), "elf"), "gshop class " + str(oid))
	var first: String = offers[0]
	var gshop_g := Save.gold
	check(Save.buy_gshop(0) == first and Save.gold == gshop_g - Save.gprice(first) and Save.ucount(first) >= 1, "gshop buy")
	check(Save.buy_gshop(0) == "", "gshop sold out")
	check(Save.pay_gshop_reroll() and Save.gshop_offers()[0] != "", "gshop reroll")
	Save.gold = 0
	check(not Save.pay_gshop_reroll(), "gshop reroll needs gold")
	# 무기 기술: 모든 무기 종류에 기술이 있고 설명이 나온다
	for wt in Data.WTYPES:
		check(Data.WTECH.has(wt), "wtech " + wt)
	check(Data.weapon_stat_text(Data.witem("w_war_1a")).contains("◆"), "weapon text shows tech")
	# 무기 변종: 같은 그림, 다른 이름·효과
	var vw := Data.witem("w_war_2a~flame")
	check(not vw.is_empty() and vw["var"] == "flame" and float(vw["buff"].get("burn", 0.0)) > 0.0, "variant weapon")
	check(Data.witem("w_war_2a")["buff"].is_empty(), "variant does not touch base")
	check(Data.witem("w_war_2a~nope").is_empty() and Data.witem("bad~flame").is_empty(), "bad variant id")
	var pc := 0
	for w0 in Data.WEAPON_ITEMS:
		if Data.PIERCE_CLASSES.has(w0["cls"]):
			pc += 1
	check(Data.weapon_total() == Data.WEAPON_ITEMS.size() * 9 + pc, "weapon total %d" % Data.weapon_total())
	# 관통: 꿰뚫는 변종은 투사체 직업만, 등급이 높을수록 관통 수가 많다(1~3)
	check(not Data.variant_ids("warrior").has("piercing") and Data.variant_ids("elf").has("piercing"), "piercing variant classes")
	var pw: Array = Data.witems("elf").filter(func(x): return x["type"] == "longbow")
	if not pw.is_empty():
		var lo := Data.wbuff(Data.witem(String(pw[0]["id"]) + "~piercing"))
		check(int(lo.get("pierce", 0)) >= 2, "longbow piercing pierce %s" % str(lo))
	var top: Array = Data.witems("elf", 6)
	if not top.is_empty():
		var tb := Data.witem(String(top[0]["id"]) + "~piercing")
		check(int(tb["buff"].get("pierce", 0)) == 3, "legend piercing +3 %s" % str(tb["buff"]))
	check(Data.wbuff({"type": "shortbow", "buff": {}}).has("no_pierce"), "shortbow no pierce")
	check(Data.weapon_stat_text(Data.witem(String(pw[0]["id"]))).contains("관통") if not pw.is_empty() else true, "pierce text")
	check(Data.wprice(vw) > Data.wprice(Data.witem("w_war_2a")), "variant price")
	# 판매: 산 값의 30%
	Save.gold = 0
	Save.wbag = {}
	Save.add_weapon("w_war_2a~flame", 2)
	var sv := Save.sell_value("w", "w_war_2a~flame")
	check(sv == int(Data.wprice(vw) * Data.SELL_RATE), "sell value")
	check(Save.sell("w", "w_war_2a~flame") == sv and Save.gold == sv and Save.wcount("w_war_2a~flame") == 1, "sell weapon")
	Save.ubag = {}
	Save.add_unique("g_elf_helm_0_3")
	check(Save.sell("u", "g_elf_helm_0_3") > 0 and Save.ucount("g_elf_helm_0_3") == 0, "sell gear")
	check(Save.sell("u", "g_elf_helm_0_3") == 0, "sell nothing")
	Save.items = {"potion": 1}
	check(Save.sell("c", "potion") > 0 and Save.item_count("potion") == 0, "sell consumable")
	# 융합: 재료가 없으면 못 하고, 하면 입력 소모 + 결과 1개
	Save.wbag = {}
	Save.items = {}
	for wid in ["w_war_1a", "w_war_1b", "w_war_2a~flame"]:
		Save.add_weapon(wid)
	check(Save.fuse_weapons(["w_war_1a", "w_war_1b"], []).is_empty(), "fuse needs stone")
	Save.add_consumable("fuse_stone", 50)
	Save.add_consumable("fuse_ward", 1)
	var fr := Save.fuse_weapons(["w_war_1a", "w_war_1b", "w_war_2a~flame"], ["fuse_ward"])
	check(not fr.is_empty() and fr["kind"] != "nerf" and Save.wcount(fr["id"]) == 1 and Save.wbag.size() == 1, "fuse weapons %s" % str(fr))
	check(Save.item_count("fuse_stone") == 49 and Save.item_count("fuse_ward") == 0, "fuse uses mats")
	check(Save.fuse_weapons([fr["id"]], []).is_empty(), "fuse needs 2")
	var kinds := {}
	for _k in 200:
		Save.add_weapon("w_mag_2a", 2)
		var rr := Save.fuse_weapons(["w_mag_2a", "w_mag_2a"], [])
		if rr.is_empty():
			break
		kinds[rr["kind"]] = true
		Save.wbag.erase(rr["id"])
		Save.add_consumable("fuse_stone", 1)
	check(kinds.has("nerf") and kinds.has("similar") and kinds.has("up"), "fuse outcomes %s" % str(kinds.keys()))
	check(Save.fuse_weapons(["w_mag_2a", "w_war_1a"], []).is_empty(), "fuse same class")
	Save.ubag = {}
	Save.add_unique("g_elf_boots_0_2", 3)
	var gr := Save.fuse_gear(["g_elf_boots_0_2", "g_elf_boots_0_2", "g_elf_boots_0_2"], [])
	check(not gr.is_empty() and Save.ucount("g_elf_boots_0_2") == 0 and Data.can_wear(gr["id"], "elf"), "fuse gear %s" % str(gr))
	Save.add_unique("g_elf_boots_0_2")
	Save.add_unique("g_mage_boots_0_2")
	check(Save.fuse_gear(["g_elf_boots_0_2", "g_mage_boots_0_2"], []).is_empty(), "fuse gear same class")
	var od := Data.fuse_odds(2, [])
	check(absf(float(od["nerf"]) + float(od["similar"]) + float(od["up"]) + float(od["unique"]) - 1.0) < 0.001, "odds sum")
	check(float(Data.fuse_odds(2, ["fuse_fate"])["unique"]) > float(od["unique"]) * 2.5, "fate odds")
	# 캐릭터 만들기
	Save.hero_name = ""
	Save.start_char = ""
	Save.chars = {}
	check(not Save.create_hero("   ", "mage"), "empty name")
	check(Save.create_hero("  [용사]  ", "mage") and Save.hero_name == "용사" and Save.char_unlocked("mage") and Save.sel_char == "mage", "create hero")
	check(Save.create_hero("새이름", "elf") and not Save.char_unlocked("elf"), "start class once")
	check(Save.clean_name("가나다라마바사아자차카타파하").length() == Save.NAME_MAX, "name max")
	# 기술마다 다른 효과음 파일 (tools/make_sfx_skills.py)
	var sx := Sfx.new()
	var sk_keys := ["sk_bash", "sk_whirl", "sk_warcry", "ult_quake", "sk_blink", "sk_ball", "sk_prison", "ult_meteor", "sk_vault", "sk_snipe", "sk_vines", "ult_storm", "sk_nova", "sk_taunt", "sk_release", "ult_divine", "sk_harvest", "sk_plague", "sk_golem", "ult_legion", "wt_sword", "wt_axe", "wt_spear", "wt_greatsword", "wt_staff", "wt_wand", "wt_orb", "wt_tome", "wt_shortbow", "wt_longbow", "wt_crossbow", "wt_twinblade", "wt_mace", "wt_hammer", "wt_lance", "wt_sceptre", "wt_dagger", "wt_scythe", "wt_skullstaff", "wt_grimoire", "wt_katana", "wt_flail", "wt_halberd", "wt_gauntlet", "wt_rod", "wt_crystal", "wt_lantern", "wt_scroll", "wt_recurve", "wt_javelin", "wt_blowgun", "wt_chakram", "wt_morningstar", "wt_towershield", "wt_censer", "wt_holysword", "wt_bonewand", "wt_soulchain", "wt_urn", "wt_doll", "full_fury", "full_holy", "full_mana", "full_stamina", "full_soul"]
	for sk in sk_keys:
		check(sx._load_files("sfx_" + sk).size() == 1, "sfx file " + sk)
	for wt in Data.WTYPES:
		check(sk_keys.has("wt_" + wt), "sfx for wtech " + wt)
	sx.free()
	# 스테이지: 36개, 보스 체력 표, 보스 기술 조합과 변이가 모두 정의되어 있다
	check(Data.STAGES.size() == 36 and Data.BOSS_HP.size() == Data.STAGES.size(), "stages 36 + boss hp")
	# 쏘는 몬스터는 근접 몬스터(떼로 나오는 박쥐 2·구더기 19 빼고)보다 체력이 낮다
	var shoot_max := 0.0
	var melee_min := 1e9
	for t in range(0, 29):
		if t >= 11 and t <= 16 or t == 2 or t == 19:
			continue
		if MobAI.SHOOTERS.has(t):
			shoot_max = maxf(shoot_max, Data.MON_HP[t])
		else:
			melee_min = minf(melee_min, Data.MON_HP[t])
	check(shoot_max < melee_min, "shooters weaker than melee (%.0f < %.0f)" % [shoot_max, melee_min])
	for sn in range(1, Data.STAGES.size() + 1):
		var kit := Data.boss_kit(sn)
		check(kit.size() >= 3, "kit size %d" % sn)
		for id in kit:
			check(Data.BOSS_SKILL_DEFS.has(id), "boss skill %s (stage %d)" % [id, sn])
		for md in Data.STAGES[sn - 1].get("mods", []):
			check(Data.STAGE_MODS.has(md), "mod %s" % md)
		check(int(Data.STAGES[sn - 1]["chapter"]) < Data.CHAPTER_NAMES.size(), "chapter name %d" % sn)
		if sn > 1:
			check(Data.BOSS_HP[sn - 1] >= Data.BOSS_HP[sn - 2] or sn == 7, "boss hp rises %d" % sn)
	check(Data.boss_kit(1) == Data.BOSS_KITS[0] and Data.boss_kit(13) != Data.BOSS_KITS[0], "kits differ by chapter")
	check(absf(Data.stage_mod(24, "bcd") - 0.8) < 0.001 and Data.stage_mod(1, "spd") == 1.0, "stage mods")
	# 정령: 행운이 낮으면 만나지 못한다, 예전(구매) 정령은 불러올 때 지운다
	check(Data.spirit_meet_p(0.0) == 0.0 and Data.spirit_meet_p(19.0) == 0.0 and Data.spirit_meet_p(20.0) > 0.0, "spirit luck gate")
	check(Data.spirit_meet_p(60.0) > Data.spirit_meet_p(20.0) and Data.spirit_meet_p(1000.0) <= 0.5, "spirit luck scale")
	Save._apply({"spirits": {"water": 2, "fire": 1}, "spirit_xp": {"fire": 5}, "sel_spirit": "water"})
	check(Save.spirit_level("water") == 0 and Save.spirit_level("fire") == 1 and Save.sel_spirit == "", "old bought spirit removed")
	# 끝없는 출석: 3000일까지 매일 보상이 있고, 이정표는 계속 나온다
	for a_d in range(1, 3001):
		var a_ar := Rewards.attend_reward(a_d)
		check(not a_ar.is_empty() and Rewards.text(a_ar) != "", "attend reward day %d" % a_d)
		for a_r in a_ar:
			check(int(a_r.get("weapon", 1)) <= 5, "attend weapon cap %d" % a_d)
		for a_r in Rewards.streak_reward(a_d):
			check(int(a_r.get("weapon", 1)) <= 5 and (not a_r.has("item") or Data.CONSUMABLES.has(a_r["item"])), "streak reward valid %d" % a_d)
	check(Rewards.next_streak_milestones(0, 3) == [3, 7, 14], "milestones start")
	check(Rewards.next_streak_milestones(999, 1) == [1000], "milestone 1000")
	check(Rewards.next_streak_milestones(5000, 2).size() == 2, "milestones after 5000")
	check(Rewards.next_big_goal(120) == 200 and Rewards.next_big_goal(999) == 1000, "big goal")
	check(Rewards.title(29) == "" and Rewards.title(100) != "" and Rewards.title(2500) != Rewards.title(1000), "titles")
	check(int(Rewards.attend_reward(8)[0].get("gold", 0)) > int(Rewards.attend_reward(1)[0]["gold"]), "week scaling")
	check(Rewards.next_play_milestone(0) == 3 and Rewards.next_play_milestone(100) == 120, "play milestones")
	check(Rewards.merge([{"gold": 5}, {"gold": 7}, {"item": "potion", "n": 1}, {"item": "potion"}]) == [{"gold": 12}, {"item": "potion", "n": 2}], "merge rewards")
	# 연속 출석 계산: 이어짐, 보호권, 끊김, 시계 되돌림, 예전 저장
	var a_at := {"last": "2026-01-01", "days": 10, "streak": 6, "best": 6, "guard": 0}
	var ast := Save.attend_step(a_at, "2026-01-02")
	check(int(ast["streak"]) == 7 and int(ast["state"]["guard"]) == 1 and int(ast["day"]) == 11, "streak + guard a_at 7")
	var ast2 := Save.attend_step(ast["state"], "2026-01-04")
	check(int(ast2["streak"]) == 8 and int(ast2["used_guard"]) == 1 and int(ast2["state"]["guard"]) == 0, "guard saves 1 missed day")
	var ast3 := Save.attend_step(ast2["state"], "2026-01-07")
	check(int(ast3["streak"]) == 1 and bool(ast3["broken"]) and int(ast3["state"]["best"]) == 8, "streak broken keeps best")
	var a_g3 := {"last": "2026-01-01", "days": 30, "streak": 21, "best": 21, "guard": 3}
	var ast4 := Save.attend_step(a_g3, "2026-01-04")
	check(int(ast4["streak"]) == 22 and int(ast4["state"]["guard"]) == 1, "guard covers 2 missed days")
	var ast5 := Save.attend_step(a_g3, "2025-12-30")
	check(bool(ast5["rollback"]) and not ast5.has("day") and ast5["state"]["streak"] == 21, "clock rollback no reward")
	check(not Save.attend_step(a_g3, "2026-01-01").has("day"), "same day no reward")
	var a_old := Save.attend_step({"last": "2026-01-01", "days": 5}, "2026-01-02")
	check(int(a_old["streak"]) == 2 and int(a_old["day"]) == 6, "a_old save converts")
	check(int(Save.attend_step({}, "2026-01-02")["streak"]) == 1, "first attend")
	check(Save.days_between("2026-02-27", "2026-03-01") == 2 and Save.days_between("2024-12-31", "2025-01-01") == 1, "days between")
	# 연속 플레이
	Save.attend = {}
	Save.play_mark("warrior", true, "2026-01-01")
	Save.play_mark("warrior", true, "2026-01-02")
	Save.play_mark("warrior", true, "2026-01-02")
	var a_pt := Save.play_mark("warrior", true, "2026-01-03")
	check(int(Save.attend["play_streak"]) == 3 and a_pt != "", "play streak 3 reward")
	Save.play_mark("warrior", false, "2026-01-04")
	Save.play_mark("warrior", true, "2026-01-06")
	check(int(Save.attend["play_streak"]) == 1 and int(Save.attend["play_best"]) == 3, "play streak broken")
	# 단계 업적: 목표는 끝없이 커지고, 수치가 넘으면 여러 단계가 한 번에 오른다
	for a_gr in Rewards.ACH_GROUPS:
		var a_prev := 0
		var a_lim := 40 if (a_gr.has("grow") or a_gr.has("step")) else (a_gr["goals"] as Array).size()
		for a_k in a_lim:
			var a_gk := Rewards.tier_goal(a_gr, a_k)
			check(a_gk > a_prev, "tier goal rises %s %d" % [a_gr["id"], a_k])
			a_prev = a_gk
		check(Rewards.tier_name(a_gr, 12) != "" and Rewards.tier_desc(a_gr, 0).find("%") < 0, "tier text %s" % a_gr["id"])
	Save.ach = {}
	Save.stats["kills_total"] = 6000
	var a_got := Rewards.check_tiers({}, "warrior")
	var a_kg: Dictionary = Rewards.ACH_GROUPS[0]
	check(Rewards.tier_done(a_kg) == 3 and a_got.size() >= 3, "kill tiers 3")
	check(Rewards.check_tiers({}, "warrior").is_empty(), "tiers not twice")
	Save.stats["kills_total"] = 2000000000
	Rewards.check_tiers({}, "warrior")
	check(Rewards.tier_done(a_kg) <= 3 + Rewards.TIER_CAP, "tier cap")
	Save.ach = {}
	Save.stats["kills_total"] = 0
	print("RESULT fails=%d" % fails)
	quit(1 if fails > 0 else 0)
