class_name Ach
## 업적. 모든 판정과 저장이 기기 안에서만 이뤄진다(네트워크 불필요).
## 플랫폼 업적(Game Center, Google Play Games)을 나중에 붙이더라도 이 로컬 기록이 기준이고, 온라인 동기화는 선택 사항이다.

## 업적 달성 시 호출된다. 인자: id
static var on_unlock := Callable()
## 단계 업적 달성 시 호출된다. 인자: 이름, 보상 글자
static var on_tier := Callable()


static func is_unlocked(id: String) -> bool:
	return Save.ach.has(id)


static func unlocked_count() -> int:
	var n := Rewards.tiers_total()
	for a in Data.ACHIEVEMENTS:
		if Save.ach.has(a["id"]):
			n += 1
	return n


## 달성 처리. 새로 달성했으면 true. 즉시 저장한다.
static func unlock(id: String) -> bool:
	if Save.ach.has(id):
		return false
	Save.ach[id] = int(Time.get_unix_time_from_system())
	Save.save_data()
	if on_unlock.is_valid():
		on_unlock.call(id)
	return true


## 진행도 수치. ctx: run_kills, pend_kills, pend_elites, pend_gold, run_time, run_level (없으면 0)
static func value(a: Dictionary, ctx: Dictionary) -> int:
	match a.get("kind", ""):
		"total_kills": return int(Save.stats["kills_total"]) + int(ctx.get("pend_kills", 0))
		"total_gold": return int(Save.stats["gold_total"]) + int(ctx.get("pend_gold", 0))
		"elites": return int(Save.stats["elites_total"]) + int(ctx.get("pend_elites", 0))
		"run_kills": return int(ctx.get("run_kills", 0))
		"run_time": return int(ctx.get("run_time", 0))
		"run_level": return int(ctx.get("run_level", 1))
		"victories": return int(Save.stats["victories"])
		"evolve_count": return (Save.stats["evolved"] as Dictionary).size()
	return 0


## 수치로 판정하는 업적을 검사한다. (이벤트성 업적은 해당 시점에 unlock()을 직접 호출한다)
static func check(ctx: Dictionary) -> void:
	for a in Data.ACHIEVEMENTS:
		if not a.has("kind") or Save.ach.has(a["id"]):
			continue
		if value(a, ctx) >= int(a["goal"]):
			unlock(a["id"])
	# 단계 업적(끝없이 이어지는 목표)
	for g in Rewards.check_tiers(ctx, Save.sel_char):
		if on_tier.is_valid():
			on_tier.call(g[0], g[1])
