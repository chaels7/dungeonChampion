class_name Rewards
## 끝이 없는 보상: 출석(매일·연속), 연속 플레이, 단계 업적. 표가 아니라 공식이라 앱을 업데이트하지 않아도
## 100일, 365일, 1000일, 그 뒤에도 계속 다음 보상이 생긴다. 설계: docs/plans/2026-12-08-attendance-achievements-design.md
## 보상 하나 = {gold, item, n, weapon} (Data.reward_text, Save.grant 형식). 여러 개면 배열.

const GUARD_MAX := 3          # 출석 보호권 최대 개수
const GUARD_EVERY := 7        # 연속 7일마다 보호권 +1
const PLAY_MIN_TIME := 60.0   # 연속 플레이로 치는 최소 판 시간(승리면 짧아도 된다)


# ---------- 매일 출석 ----------
## 누적 day일째 출석 보상: 7일 기본 표 × 주차 배율
static func attend_reward(day: int) -> Array:
	var base: Dictionary = Data.ATTEND[(maxi(day, 1) - 1) % Data.ATTEND.size()]
	var w := (maxi(day, 1) - 1) / Data.ATTEND.size()
	var r := base.duplicate()
	if r.has("gold"):
		r["gold"] = int(round(float(r["gold"]) * minf(4.0, 1.0 + 0.15 * w) / 10.0)) * 10
	if r.has("item"):
		r["n"] = int(r.get("n", 1)) + mini(3, w / 8)
	if r.has("weapon"):
		r["weapon"] = mini(5, int(r["weapon"]) + w / 4)
	return [r]


# ---------- 연속 출석 이정표 ----------
static func is_streak_milestone(n: int) -> bool:
	return n in [3, 7, 14, 21] or (n > 0 and n % 30 == 0) or (n > 0 and n % 100 == 0) or (n > 0 and n % 365 == 0)


## 연속 n일 이정표 보상(이정표가 아니면 빈 배열). 큰 이정표는 겹쳐서 커진다.
static func streak_reward(n: int) -> Array:
	var out: Array = []
	if not is_streak_milestone(n):
		return out
	if n in [3, 7, 14, 21]:
		out.append({"gold": 50 * n})
		if n >= 7:
			out.append({"item": "ult_scroll", "n": 1})
	if n % 30 == 0:
		out.append({"gold": 250 + 50 * mini(n / 30, 20)})
		out.append({"item": "fuse_stone", "n": 1 + mini(4, n / 90)})
	if n % 100 == 0:
		out.append({"gold": 1000 * mini(n / 100, 10)})
		out.append({"weapon": 5})
		out.append({"item": "fuse_fate", "n": 1})
	if n % 365 == 0:
		out.append({"gold": 2500 * (n / 365)})
		out.append({"weapon": 5})
		out.append({"item": "luck_charm", "n": 3})
	if n % 1000 == 0:
		out.append({"gold": 10000 * (n / 1000)})
		out.append({"item": "ult_scroll", "n": 5})
	return merge(out)


## 같은 종류 보상을 합친다(골드끼리, 같은 아이템끼리). 무기는 따로 남긴다
static func merge(rs: Array) -> Array:
	var gold := 0
	var items := {}
	var order: Array = []
	var rest: Array = []
	for r in rs:
		gold += int(r.get("gold", 0))
		if r.has("item"):
			if not items.has(r["item"]):
				order.append(r["item"])
			items[r["item"]] = int(items.get(r["item"], 0)) + int(r.get("n", 1))
		if r.has("weapon"):
			rest.append({"weapon": int(r["weapon"])})
	var out: Array = []
	if gold > 0:
		out.append({"gold": gold})
	for id in order:
		out.append({"item": id, "n": items[id]})
	return out + rest


## n일 뒤의 다음 이정표 count개 (일수 목록)
static func next_streak_milestones(n: int, count: int) -> Array[int]:
	var out: Array[int] = []
	var d := n + 1
	while out.size() < count and d < n + 4000:
		if is_streak_milestone(d):
			out.append(d)
		d += 1
	return out


## 다음 "큰 목표": 100의 배수, 365의 배수, 1000의 배수 중 가장 가까운 것
static func next_big_goal(n: int) -> int:
	var c := [((n / 100) + 1) * 100, ((n / 365) + 1) * 365, ((n / 1000) + 1) * 1000]
	return c.min()


## 최고 연속 기록으로 정해지는 칭호 (번역 전 문장)
static func title(best: int) -> String:
	if best >= 2000:
		return TranslationServer.translate("천일의 챔피언 ×%d") % (best / 1000)
	if best >= 1000:
		return TranslationServer.translate("천일의 챔피언")
	if best >= 365:
		return TranslationServer.translate("한 해의 전설")
	if best >= 100:
		return TranslationServer.translate("백일의 용사")
	if best >= 30:
		return TranslationServer.translate("꾸준한 모험가")
	return ""


# ---------- 연속 플레이 ----------
static func is_play_milestone(n: int) -> bool:
	return n in [3, 7, 14] or (n > 0 and n % 30 == 0) or (n > 0 and n % 100 == 0)


static func play_reward(n: int) -> Array:
	var out: Array = []
	if not is_play_milestone(n):
		return out
	if n in [3, 7, 14]:
		out.append({"item": "fuse_stone", "n": 1 if n < 14 else 2})
		out.append({"gold": 25 * n})
	if n % 30 == 0:
		out.append({"item": "ult_scroll", "n": 2})
		out.append({"item": "fuse_star", "n": 1})
	if n % 100 == 0:
		out.append({"weapon": 5})
		out.append({"gold": 750 * mini(n / 100, 10)})
	return merge(out)


static func next_play_milestone(n: int) -> int:
	var d := n + 1
	while not is_play_milestone(d) and d < n + 200:
		d += 1
	return d


## 보상 배열을 한 줄 글자로
static func text(rs: Array) -> String:
	var parts: Array[String] = []
	for r in rs:
		parts.append(Data.reward_text(r))
	return ", ".join(parts)


## 보상 배열을 모두 준다(무기는 그 직업 것)
static func grant_all(rs: Array, cls: String) -> String:
	var parts: Array[String] = []
	for r in rs:
		parts.append(Save.grant(r, cls))
	return ", ".join(parts)


# ---------- 단계 업적 ----------
## 그룹: 목표 표(goals)가 끝나면 마지막 값에 grow(×) 또는 step(+)으로 계속 커진다. tab: 0 전투, 1 성장, 2 수집, 3 출석
const ACH_GROUPS := [
	{"id": "kills", "name": "학살자", "desc": "누적 %s마리 처치", "kind": "total_kills", "tab": 0, "goals": [100, 1000, 5000, 10000, 50000, 100000], "grow": 2.0},
	{"id": "elites", "name": "정예 사냥꾼", "desc": "정예 몬스터 누적 %s마리 처치", "kind": "elites", "tab": 0, "goals": [10, 50, 200, 500, 1000], "grow": 2.0},
	{"id": "bosses", "name": "보스 사냥꾼", "desc": "보스 누적 %s번 처치", "kind": "boss_total", "tab": 0, "goals": [1, 10, 25, 50, 100], "step": 100},
	{"id": "wins", "name": "정복자", "desc": "스테이지 %s번 클리어", "kind": "victories", "tab": 0, "goals": [1, 5, 10, 25, 50, 100], "step": 100},
	{"id": "stages", "name": "개척자", "desc": "스테이지 %s까지 클리어", "kind": "stage_clear", "tab": 0, "goals": [3, 6, 12, 18, 24, 30, 36]},
	{"id": "runs", "name": "끈기", "desc": "던전에 %s번 출정", "kind": "runs", "tab": 1, "goals": [5, 20, 50, 100, 250, 500], "step": 500},
	{"id": "level", "name": "경지", "desc": "한 판에서 레벨 %s 달성", "kind": "best_level", "tab": 1, "goals": [15, 30, 50, 75, 100], "step": 50},
	{"id": "mastery", "name": "숙련의 길", "desc": "모든 직업 숙련도 합 %s", "kind": "mastery_sum", "tab": 1, "goals": [10, 25, 50, 75, 100]},
	{"id": "gold", "name": "황금 손", "desc": "누적 골드 %sG 획득", "kind": "total_gold", "tab": 2, "goals": [1000, 5000, 20000, 50000, 100000], "grow": 2.0},
	{"id": "fuses", "name": "연금술사", "desc": "융합 %s번", "kind": "fuses", "tab": 2, "goals": [1, 10, 30, 100], "step": 100},
	{"id": "attend", "name": "단골", "desc": "누적 %s일 출석", "kind": "attend_total", "tab": 3, "goals": [7, 30, 100, 200, 365, 500, 1000], "step": 365},
	{"id": "streak", "name": "한결같은 자", "desc": "연속 %s일 출석", "kind": "attend_best", "tab": 3, "goals": [3, 7, 30, 100, 365, 1000], "step": 1000},
	{"id": "play", "name": "매일의 전사", "desc": "연속 %s일 플레이", "kind": "play_best", "tab": 3, "goals": [3, 7, 14, 30, 100], "step": 100},
]
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
const ACH_TAB_NAMES := ["전투", "성장", "수집", "출석"]
const TIER_CAP := 60   # 한 번 검사에서 올리는 최대 단계 (무한 반복 방지)


## 그룹의 t단계(0부터) 목표. 표가 끝나면 끝없이 커진다(grow 없고 step 없으면 표의 마지막이 끝)
static func tier_goal(gr: Dictionary, t: int) -> int:
	var gs: Array = gr["goals"]
	if t < gs.size():
		return int(gs[t])
	if gr.has("grow"):
		return int(float(gs[-1]) * pow(float(gr["grow"]), t - gs.size() + 1))
	if gr.has("step"):
		return int(gs[-1]) + int(gr["step"]) * (t - gs.size() + 1)
	return -1


static func tier_name(gr: Dictionary, t: int) -> String:
	var nm := TranslationServer.translate(gr["name"])
	return "%s %s" % [nm, ROMAN[t] if t < ROMAN.size() else str(t + 1)]


static func tier_desc(gr: Dictionary, t: int) -> String:
	var g := tier_goal(gr, t)
	return TranslationServer.translate(gr["desc"]) % _num(g)


static func _num(v: int) -> String:
	var s := str(v)
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += ","
		out += s[i]
	return out


## 단계 보상: 골드 + 3단계마다 궁극 두루마리 + 5단계마다 융합석
static func tier_reward(t: int) -> Array:
	var out: Array = [{"gold": int(round(50.0 * pow(t + 1, 1.5) / 10.0)) * 10}]
	if (t + 1) % 3 == 0:
		out.append({"item": "ult_scroll", "n": 1})
	if (t + 1) % 5 == 0:
		out.append({"item": "fuse_stone", "n": 2})
	return out


static func ach_id(gr: Dictionary, t: int) -> String:
	return "g:%s:%d" % [gr["id"], t]


## 달성한 단계 수(= 다음 단계 번호)
static func tier_done(gr: Dictionary) -> int:
	var t := 0
	while Save.ach.has(ach_id(gr, t)):
		t += 1
	return t


## 그룹 진행 수치
static func value(kind: String, ctx: Dictionary = {}) -> int:
	var st := Save.stats
	match kind:
		"total_kills": return int(st.get("kills_total", 0)) + int(ctx.get("pend_kills", 0))
		"elites": return int(st.get("elites_total", 0)) + int(ctx.get("pend_elites", 0))
		"total_gold": return int(st.get("gold_total", 0)) + int(ctx.get("pend_gold", 0))
		"victories": return int(st.get("victories", 0))
		"runs": return int(st.get("runs", 0))
		"fuses": return int(st.get("fuses", 0))
		"best_level": return maxi(int(st.get("best_level", 1)), int(ctx.get("run_level", 1)))
		"stage_clear": return Save.stage_clear
		"boss_total":
			var n := 0
			for k in (st.get("bosses", {}) as Dictionary):
				n += int(st["bosses"][k])
			return n
		"mastery_sum":
			var m := 0
			for c in Data.CHARACTERS:
				m += Save.mastery_level(c["id"])
			return m
		"attend_total": return int(Save.attend.get("days", 0))
		"attend_best": return int(Save.attend.get("best", 0))
		"play_best": return int(Save.attend.get("play_best", 0))
	return 0


## 모든 그룹을 검사해 새로 달성한 단계를 기록하고 보상을 준다. 새로 달성한 [이름, 보상 글자] 목록을 돌려준다.
static func check_tiers(ctx: Dictionary, cls: String) -> Array:
	var got: Array = []
	for gr in ACH_GROUPS:
		var v := value(gr["kind"], ctx)
		var t := tier_done(gr)
		var guard := 0
		while guard < TIER_CAP:
			var goal := tier_goal(gr, t)
			if goal < 0 or v < goal:
				break
			Save.ach[ach_id(gr, t)] = int(Time.get_unix_time_from_system())
			got.append([tier_name(gr, t), grant_all(tier_reward(t), cls)])
			t += 1
			guard += 1
	if not got.is_empty():
		Save.save_data()
	return got


## 단계 업적 전체 달성 수 (요약용)
static func tiers_total() -> int:
	var n := 0
	for gr in ACH_GROUPS:
		n += tier_done(gr)
	return n
