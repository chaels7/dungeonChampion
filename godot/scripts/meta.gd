class_name Meta
extends RefCounted
## "한 판 더" 요소(2026-12-24): 판 끝 보상 카드, 스테이지 별 3개, 도감, 오늘의 던전, 끝없는 탑.
## 모두 오프라인이고 상태는 Save.meta 하나에 들어간다(JSON이라 숫자는 int()로 읽는다).
##   stars {"스테이지": 비트(1 클리어, 2 체력 절반, 4 시간 안)}, star_claim ["장:단계"],
##   codex {"m"|"w"|"u"|"r": {id: 1}}, codex_claim(받은 단계 수), dd {day, done}, tower {best}

# ---------- 판 끝 보상 카드 ----------
const CARD_N := 3
const CARD_GRADES: Array[String] = ["일반", "희귀", "영웅", "전설"]
const CARD_COLORS: Array[Color] = [Color(0.78, 0.78, 0.8), Color(0.4, 0.7, 1.0), Color(0.8, 0.45, 1.0), Color(1.0, 0.78, 0.25)]
## 등급 가중치: 승리 / 패배(패배는 전설 없음). 행운은 희귀 이상에 곱한다.
const CARD_W_WIN: Array[float] = [55.0, 30.0, 12.0, 3.0]
const CARD_W_LOSE: Array[float] = [80.0, 17.0, 3.0, 0.0]


static func _m() -> Dictionary:
	return Save.meta


static func _sub(key: String) -> Dictionary:
	var m := _m()
	if not (m.get(key) is Dictionary):
		m[key] = {}
	return m[key]


static func card_grade(victory: bool, luck: float, r: float) -> int:
	var w: Array[float] = []
	w.assign(CARD_W_WIN if victory else CARD_W_LOSE)
	var lm := Data.luck_mult(luck)
	var sum := 0.0
	for i in w.size():
		if i > 0:
			w[i] *= lm
		sum += w[i]
	var x := r * sum
	for i in w.size():
		x -= w[i]
		if x < 0.0:
			return i
	return 0


## 등급에 맞는 보상 하나 (Save.grant 형식)
static func card_reward(grade: int, stage: int, rng: RandomNumberGenerator) -> Dictionary:
	var s := maxi(stage, 1)
	var pool: Array = []
	match grade:
		0:
			pool = [{"gold": 20 + 10 * s}, {"gold": 20 + 10 * s}, {"item": "potion", "n": 2}]
		1:
			pool = [{"gold": 60 + 25 * s}, {"item": "fuse_stone", "n": 1}, {"item": "luck_charm", "n": 1}, {"item": "spirit_call", "n": 1}]
		2:
			pool = [{"gold": 150 + 50 * s}, {"item": "ult_scroll", "n": 1}, {"item": "fuse_star", "n": 1}, {"item": "fuse_ward", "n": 1}, {"weapon": mini(3, Data.wgrade_cap(s))}]
		_:
			pool = [{"gold": 400 + 120 * s}, {"item": "fuse_fate", "n": 1}, {"weapon": mini(5 if s >= 13 else 4, Data.wgrade_cap(s))}]
	return pool[rng.randi() % pool.size()]


## 카드 3장: [{grade, r}]
static func roll_cards(stage: int, victory: bool, luck: float, rng: RandomNumberGenerator = null) -> Array:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var out: Array = []
	for i in CARD_N:
		var g := card_grade(victory, luck, rng.randf())
		out.append({"grade": g, "r": card_reward(g, stage, rng)})
	return out


## 고를 수 있는 장수: 승리 1장, 별 3개면 2장. 패배는 버틴 시간이 충분할 때만 1장.
static func card_picks(victory: bool, stars: int, time: float) -> int:
	if victory:
		return 2 if stars >= 3 else 1
	return 1 if time >= Rewards.PLAY_MIN_TIME else 0


# ---------- 스테이지 별 ----------
const STAR_STEPS: Array[int] = [6, 12, 18]


static func star_bits(victory: bool, hp_ratio: float, time: float, fast_t: float) -> int:
	if not victory:
		return 0
	return 1 | (2 if hp_ratio >= 0.5 else 0) | (4 if time <= fast_t else 0)


static func bit_count(mask: int) -> int:
	return (mask & 1) + ((mask >> 1) & 1) + ((mask >> 2) & 1)


## 예전 저장(별 기록 없음)도 깬 스테이지는 별 1개로 친다
static func star_mask(stage: int) -> int:
	var m := int(_sub("stars").get(str(stage), 0))
	if stage <= Save.stage_clear:
		m |= 1
	return m


static func star_count(stage: int) -> int:
	return bit_count(star_mask(stage))


static func star_text(stage: int) -> String:
	var n := star_count(stage)
	return "★".repeat(n) + "☆".repeat(3 - n)


## 새로 얻은 별 수
static func add_stars(stage: int, mask: int) -> int:
	var old := star_mask(stage)
	var now := old | (mask & 7)
	_sub("stars")[str(stage)] = now
	return bit_count(now) - bit_count(old)


static func chapter_stars(ch: int) -> int:
	var n := 0
	for k in Data.STAGES.size():
		if int(Data.STAGES[k]["chapter"]) == ch:
			n += star_count(k + 1)
	return n


static func star_reward(ch: int, step: int) -> Dictionary:
	match step:
		0:
			return {"gold": 150 * ch, "item": "fuse_stone", "n": 2}
		1:
			return {"gold": 300 * ch, "item": "fuse_star", "n": 1}
	return {"gold": 450 * ch, "item": "fuse_fate", "n": 1, "weapon": 4 if ch < 4 else 5}


static func star_claimed(ch: int, step: int) -> bool:
	var c: Variant = _m().get("star_claim", [])
	return c is Array and c.has("%d:%d" % [ch, step])


## 다음에 받을 보상: {need, text} (다 받았으면 빈 것)
static func star_next(ch: int) -> Dictionary:
	for i in STAR_STEPS.size():
		if not star_claimed(ch, i):
			return {"need": STAR_STEPS[i], "text": Data.reward_text(star_reward(ch, i))}
	return {}


## 별이 모인 장의 보상을 준다. 알림 문장들
static func star_claims(cls: String) -> Array[String]:
	var out: Array[String] = []
	var m := _m()
	if not (m.get("star_claim") is Array):
		m["star_claim"] = []
	var chapters := {}
	for st in Data.STAGES:
		chapters[int(st["chapter"])] = true
	for ch in chapters:
		var n := chapter_stars(ch)
		for i in STAR_STEPS.size():
			if n >= STAR_STEPS[i] and not star_claimed(ch, i):
				m["star_claim"].append("%d:%d" % [ch, i])
				out.append(TranslationServer.translate("%s 별 %d개 보상: %s") % [TranslationServer.translate(Data.CHAPTER_NAMES[ch]), STAR_STEPS[i], Save.grant(star_reward(ch, i), cls)])
	return out


# ---------- 도감 ----------
const CODEX_KINDS: Array[String] = ["m", "w", "u", "r"]
const CODEX_NAMES: Array[String] = ["몬스터", "무기", "세트 장비", "유물"]
const CODEX_TIERS := 10
## 단계(10%)마다 영구 보너스
const CODEX_MIGHT := 0.01
const CODEX_HP := 0.02


## 도감에 적는 id: 무기는 색 변종을 뗀 기본, 세트 장비는 직업을 뗀 원본. 도감 대상이 아니면 ""
static func codex_id(kind: String, id: String) -> String:
	match kind:
		"w":
			var b := id.get_slice("~", 0)
			return b if not Data.witem(b).is_empty() else ""
		"u":
			var b := id.get_slice("@", 0)
			for u in Data.UNIQUE_GEAR:
				if u["id"] == b:
					return b
			return ""
		"m":
			return id if id.is_valid_int() and int(id) >= 0 and int(id) < Data.MON_SPRITE.size() else ""
		"r":
			return id if Data.RELICS.has(id) else ""
	return ""


## 처음 본 것이면 true
static func seen(kind: String, id: String) -> bool:
	var cid := codex_id(kind, id)
	if cid == "":
		return false
	var c := _sub("codex")
	if not (c.get(kind) is Dictionary):
		c[kind] = {}
	if c[kind].has(cid):
		return false
	c[kind][cid] = 1
	return true


static func has_seen(kind: String, id: String) -> bool:
	var k: Variant = _sub("codex").get(kind, {})
	return k is Dictionary and k.has(id)


## 그 종류의 모든 id (cls를 주면 그 직업 것만: 무기, 유물)
static func codex_all(kind: String, cls: String = "") -> Array[String]:
	var out: Array[String] = []
	match kind:
		"m":
			for t in Data.MON_SPRITE.size():
				out.append(str(t))
		"w":
			for w in Data.WEAPON_ITEMS:
				if cls == "" or w["cls"] == cls:
					out.append(w["id"])
		"u":
			for u in Data.UNIQUE_GEAR:
				out.append(u["id"])
		"r":
			for id in Data.RELICS:
				if cls == "" or Data.RELICS[id]["cls"] == cls:
					out.append(id)
	return out


static func codex_count(kind: String = "") -> int:
	var n := 0
	var c := _sub("codex")
	for k in CODEX_KINDS:
		if (kind == "" or k == kind) and c.get(k) is Dictionary:
			n += c[k].size()
	return n


static func codex_total(kind: String = "") -> int:
	var n := 0
	for k in CODEX_KINDS:
		if kind == "" or k == kind:
			n += codex_all(k).size()
	return n


## 지금 완성도로 도달한 단계(0~10)
static func codex_reached() -> int:
	return clampi(codex_count() * CODEX_TIERS / maxi(1, codex_total()), 0, CODEX_TIERS)


static func codex_tier() -> int:
	return clampi(int(_m().get("codex_claim", 0)), 0, CODEX_TIERS)


static func codex_reward(tier: int) -> Dictionary:
	return {"gold": 200 * tier, "item": "fuse_star" if tier % 2 == 0 else "fuse_stone", "n": 1 + tier / 4}


static func codex_claims(cls: String) -> Array[String]:
	var out: Array[String] = []
	var r := codex_reached()
	var t := codex_tier()
	while t < r:
		t += 1
		out.append(TranslationServer.translate("도감 %d%% 보상: %s") % [t * 10, Save.grant(codex_reward(t), cls)])
	_m()["codex_claim"] = t
	return out


static func codex_might() -> float:
	return 1.0 + CODEX_MIGHT * codex_tier()


static func codex_hp() -> float:
	return 1.0 + CODEX_HP * codex_tier()


# ---------- 오늘의 던전 ----------
## 규칙 값: spawn(몬스터 수), hp, dmg(몬스터), might, taken(나), xp, gold(판 골드), mspeed(몬스터 속도), ult(궁극기 횟수 +)
const DD_RULES := {
	"horde": {"name": "몬스터 떼", "desc": "몬스터가 1.6배로 몰려온다", "spawn": 1.6},
	"glass": {"name": "유리 대포", "desc": "내 공격력 +50%, 받는 피해 +50%", "might": 1.5, "taken": 1.5},
	"giant": {"name": "거인의 날", "desc": "몬스터 체력 +60%, 경험치 +50%", "hp": 1.6, "xp": 1.5},
	"swift": {"name": "날쌘 무리", "desc": "몬스터가 20% 빠르다", "mspeed": 1.2},
	"feast": {"name": "궁극 축제", "desc": "궁극기 +2회", "ult": 2},
	"rich": {"name": "황금 던전", "desc": "이 판에서 얻는 골드 2배", "gold": 2.0},
	"sage": {"name": "깨달음", "desc": "경험치 +50%", "xp": 1.5},
	"iron": {"name": "강철 몸", "desc": "받는 피해 -30%, 내 공격력 -15%", "taken": 0.7, "might": 0.85},
}
const DD_RULE_N := 2


## 오늘의 던전: {stage, rules[id]}. 날짜로 정해져 하루 동안 같다. 스테이지는 내가 깬 곳 중 하나.
static func dd_today(day: String = "") -> Dictionary:
	if day == "":
		day = Save.today()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("dd:" + day)
	var ids: Array = DD_RULES.keys()
	var rules: Array[String] = []
	while rules.size() < DD_RULE_N:
		var id: String = ids[rng.randi() % ids.size()]
		if not rules.has(id):
			rules.append(id)
	return {"stage": 1 + rng.randi() % clampi(Save.stage_clear, 1, Data.STAGES.size()), "rules": rules}


## 규칙들을 곱해 하나로: {spawn, hp, dmg, might, taken, xp, gold, mspeed, ult, kills}
static func mode_k(rules: Array) -> Dictionary:
	var k := {"spawn": 1.0, "hp": 1.0, "dmg": 1.0, "might": 1.0, "taken": 1.0, "xp": 1.0, "gold": 1.0, "mspeed": 1.0, "ult": 0, "kills": 1.0}
	for id in rules:
		var r: Dictionary = DD_RULES.get(id, {})
		for key in r:
			if key == "ult":
				k["ult"] = int(k["ult"]) + int(r[key])
			elif k.has(key):
				k[key] = float(k[key]) * float(r[key])
	return k


static func dd_open() -> bool:
	return Save.stage_clear >= 1


static func dd_done() -> bool:
	var d := _sub("dd")
	return str(d.get("day", "")) == Save.today() and bool(d.get("done", false))


static func dd_reward(stage: int) -> Dictionary:
	return {"gold": 150 + 40 * stage, "item": "fuse_stone", "n": 1}


## 오늘 처음 깼으면 보상 문장, 아니면 ""
static func dd_clear(stage: int, cls: String) -> String:
	if dd_done():
		return ""
	_m()["dd"] = {"day": Save.today(), "done": true}
	return Save.grant(dd_reward(stage), cls)


# ---------- 끝없는 탑 ----------
const TOWER_HP := 0.12
const TOWER_DMG := 0.05
const TOWER_KILLS := 0.5


static func tower_open() -> bool:
	return Save.stage_clear >= 3


static func tower_best() -> int:
	return maxi(0, int(_sub("tower").get("best", 0)))


## 지금 도전할 층
static func tower_floor() -> int:
	return tower_best() + 1


## 층의 스테이지: 내가 깬 스테이지들을 차례로 돈다
static func tower_stage(n: int) -> int:
	return (maxi(n, 1) - 1) % clampi(Save.stage_clear, 1, Data.STAGES.size()) + 1


## 한 바퀴 돌 때마다가 아니라 층마다 조금씩 세진다
static func tower_k(n: int) -> Dictionary:
	var k := mode_k([])
	k["hp"] = 1.0 + TOWER_HP * (maxi(n, 1) - 1)
	k["dmg"] = 1.0 + TOWER_DMG * (maxi(n, 1) - 1)
	k["kills"] = TOWER_KILLS
	return k


static func tower_reward(n: int) -> Dictionary:
	var r := {"gold": 40 + 15 * n}
	if n % 5 == 0:
		r["item"] = "fuse_star"
		r["n"] = 1
	if n % 10 == 0:
		r["weapon"] = clampi(3 + n / 20, 3, 5)
	return r


## 층을 깼다: 기록을 올리고 보상 문장을 준다(이미 깬 층이면 "")
static func tower_clear(n: int, cls: String) -> String:
	if n <= tower_best():
		return ""
	_sub("tower")["best"] = n
	return Save.grant(tower_reward(n), cls)
