class_name Save
## 영구 강화, 골드, 업적, 통계를 기기 안(user://)에만 저장한다. 네트워크를 쓰지 않는다.
##
## 저장 안전장치 (비행기 모드, 배터리 방전, 앱 강제 종료 대비)
## - 임시 파일에 쓴 뒤 검증하고 교체한다(원자적 저장). 쓰다 끊겨도 기존 저장이 남는다.
## - 교체 전에 직전 저장을 .bak으로 복사한다. 메인 파일이 손상되면 .bak으로 복구한다.
## - 앱이 백그라운드로 가거나 종료될 때, 업적 달성 때, 런 종료 때 즉시 저장한다.

## 저장 경로. 테스트는 use_path로 다른 파일을 쓴다(실제 저장을 건드리지 않게)
static var PATH := "user://save.json"
static var BAK := "user://save.json.bak"
static var TMP := "user://save.json.tmp"


static func use_path(p: String) -> void:
	PATH = p
	BAK = p + ".bak"
	TMP = p + ".tmp"
const VERSION := 6

## 골드. 메모리에는 난수로 섞은 값만 둔다(메모리 검색 도구 방지). 읽고 쓰는 법은 보통 변수와 같다.
## 늘면 "번 골드", 줄면 "쓴 골드" 장부에 자동으로 적힌다. 결제 골드는 credit_purchase만 쓴다.
static var gold: int:
	get:
		return _vault_get()[0]
	set(v):
		var l := _vault_get()
		var dv: int = v - l[0]
		if dv > 0:
			l[1] += dv
		else:
			l[2] -= dv
		_vault_set(v, l[1], l[2], l[3])
## [골드, 번, 쓴, 산] ^ 키, 키, 검사값
static var _vault := PackedInt64Array([0, 0, 0, 0, 0, 0])
## 지급을 마친 결제 토큰 (같은 영수증 두 번 지급 방지)
static var iap_tokens: Array = []
## 서명이 맞지 않는 저장을 불러왔거나 메모리 변조를 찾았는지
static var tampered := false
## 서명 없는 옛 저장을 받아 줄지. 출시 빌드는 받지 않는다
static var allow_unsigned := OS.is_debug_build()
static var ups := {}
## 업적 id -> 달성 시각(unix 초)
static var ach := {}
static var stats := {}
## 선택한 캐릭터와 정령, 보유 캐릭터, 정령 레벨(0 또는 없음 = 미보유), 설정
static var sel_char := "warrior"
static var sel_spirit := ""
static var chars := {}
static var spirits := {}
## 정령 유대 경험치 (현재 레벨 안에서 쌓인 양)
static var spirit_xp := {}
static var settings := {}
## 가방: "종류:등급" -> 개수. 장착 중인 장비는 포함하지 않는다.
static var bag := {}
## 장착 장비: 슬롯(helm, armor, gloves, boots, ring1, ring2) -> 등급. 게임 시작 시 이 장비를 끼고 출정한다.
static var gear := {}
## 직업 무기 아이템: 가방(무기 id -> 개수), 장착(직업 -> 무기 id), 상점 진열(직업 -> [무기 id 3개])
static var wbag := {}
static var wequip := {}
static var wshop := {}
## 무기 상점 진열을 만든 날(Save.today). 날이 바뀌면 모든 직업 진열을 새로 채운다
static var wshop_day := ""
## 스테이지: 깬 최고 스테이지(0 = 아직 없음), 마지막으로 고른 스테이지
static var stage_clear := 0
static var sel_stage := 1
## 상점 소모품 개수 (Data.CONSUMABLES)
static var items := {}
## 일일 임무 {date, list:[{key, n, gold}], prog:{key: 값}, got:[bool], bonus:bool}
static var daily := {}
## 정령 하루 사용: {date, used} (무료 Data.SPIRIT_DAILY판, 넘으면 정령의 부름을 쓴다)
static var spirit_day := {}
## 광고 보고 골드 받은 마지막 날(Save.today). 하루 1번 (Ads)
static var ad_day := ""
## 한 판 더 요소(별, 도감, 오늘의 던전, 탑). 구조는 meta.gd
static var meta := {}
## 출석 {last: 날짜, days: 받은 날 수}
static var attend := {}
## 직업 숙련도 {직업: {lv, xp}}
static var mastery := {}
## 첫 클리어 보상을 받은 스테이지 번호 목록
static var first_clear: Array = []
## 희귀 장비: 가방(id -> 개수), 장착(칸 -> id). 장착하면 gear[칸]에는 Data.UNIQUE_TIER가 들어간다
static var ubag := {}
## 다른 직업의 장비 가방 {직업: {id: 개수}}. 지금 직업 것은 ubag(use_class가 바꿔 낀다)
static var ubags := {}
static var gear_u := {}
## 장비 상점 진열 (이름 장비 id 8개, "" = 팔림)
static var gshop: Array = []
## 직업마다 따로 끼는 장비. gear/gear_u는 지금 직업(gear_cls)의 것이고, 나머지 직업은 여기에 보관한다.
static var gearsets := {}
static var gear_cls := ""
## 주인공 이름 (처음 시작할 때 짓는다). 비어 있으면 캐릭터 만들기 화면을 띄운다
static var hero_name := ""
## 처음 고른 시작 직업
static var start_char := ""
## 마지막 불러오기에서 손상된 저장을 복구했는지 (디버그용)
static var recovered := false
## true면 디스크에 쓰지 않는다 (디버그/테스트 실행이 실제 저장을 오염시키지 않게)
static var readonly := false


static func _vault_check(g: int, e: int, sp: int, b: int, k: int) -> int:
	return hash([g, e, sp, b, k ^ 0x5bd1e995])


static func _vault_set(g: int, e: int, sp: int, b: int) -> void:
	var k := (randi() << 31) ^ randi()
	_vault = PackedInt64Array([g ^ k, e ^ k, sp ^ k, b ^ k, k, _vault_check(g, e, sp, b, k)])


## [골드, 번, 쓴, 산]. 메모리를 건드려 검사값이 맞지 않으면 장부 기준으로 작은 쪽을 남긴다
static func _vault_get() -> Array:
	var k := _vault[4]
	var g := _vault[0] ^ k
	var e := _vault[1] ^ k
	var sp := _vault[2] ^ k
	var b := _vault[3] ^ k
	if _vault_check(g, e, sp, b, k) != _vault[5]:
		tampered = true
		e = maxi(e, 0)
		b = maxi(b, 0)
		g = clampi(g, 0, maxi(0, e + b - sp))
		sp = e + b - g
		_vault_set(g, e, sp, b)
	return [g, e, sp, b]


## 장부 [번, 쓴, 산]
static func ledger() -> Array:
	return _vault_get().slice(1)


## 결제로 산 골드를 넣는다. 이미 지급한 토큰이면 false
static func credit_purchase(token: String, amount: int) -> bool:
	if token == "" or amount <= 0 or iap_tokens.has(token):
		return false
	var l := _vault_get()
	_vault_set(l[0] + amount, l[1], l[2], l[3] + amount)
	iap_tokens.append(token)
	if iap_tokens.size() > 300:
		iap_tokens = iap_tokens.slice(iap_tokens.size() - 300)
	return true


## 오늘 광고 골드를 받을 수 있나. 날짜 문자열(YYYY-MM-DD)은 크기 비교가 되므로 시계를 되돌려도 다시 받지 못한다
static func ad_ready() -> bool:
	return today() > ad_day


## 광고를 끝까지 보고 받은 골드. 장부에서는 번 골드다. 오늘 이미 받았으면 false
static func credit_ad(amount: int) -> bool:
	if amount <= 0 or not ad_ready():
		return false
	var l := _vault_get()
	_vault_set(l[0] + amount, l[1] + amount, l[2], l[3])
	ad_day = today()
	return true


## 저장 서명 키. 한 덩어리로 두지 않고 실행할 때 조립한다
static func _skey() -> PackedByteArray:
	var a := PackedByteArray([0x3f, 0xa2, 0x19, 0xc7, 0x5e, 0x81, 0x0d, 0xf4, 0x66, 0x2b, 0x93, 0xe8, 0x47, 0xb0, 0x1c, 0x75])
	var b := PackedByteArray([0x9a, 0x14, 0xd3, 0x6e, 0x28, 0xfb, 0x52, 0x87, 0xc1, 0x3d, 0xae, 0x09, 0x74, 0xe6, 0x5b, 0x90])
	var out := PackedByteArray()
	for i in 32:
		out.append((a[i % 16] ^ b[(i * 7 + 3) % 16] ^ (i * 0x2f + 0x11)) & 0xff)
	return out


static func _sign(body: String) -> String:
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, _skey(), body.to_utf8_buffer()).hex_encode()


const SIG_MARK := "\n#sig:"


static func default_stats() -> Dictionary:
	return {
		"runs": 0, "deaths": 0, "victories": 0,
		"kills_total": 0, "elites_total": 0, "gold_total": 0,
		"best_time": 0, "best_kills": 0, "best_level": 1,
		"bosses": {}, "evolved": {}, "fuses": 0,
	}


static func default_settings() -> Dictionary:
	return {"sfx": 0.8, "bgm": 0.7, "vibrate": true, "shake": true, "numbers": true, "ult_auto": false, "skill_auto": false, "lang": "auto"}


## 서명까지 맞는 저장만 돌려준다. 읽을 수는 있지만 서명이 없거나 틀리면 {"_bad": 내용}
static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var signed := false
	var at := text.rfind(SIG_MARK)
	if at >= 0:
		var sig := text.substr(at + SIG_MARK.length()).strip_edges()
		text = text.substr(0, at)
		signed = sig == _sign(text)
	var d := _parse(text)
	if d.is_empty() or signed:
		return d
	if at < 0 and allow_unsigned:
		return d  # 개발 빌드: 서명 없는 옛 저장을 받아 준다
	return {"_bad": d}


static func _parse(text: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(text) != OK:  # parse_string과 달리 손상 시 엔진 오류 로그를 남기지 않는다
		return {}
	var d: Variant = j.data
	if d is Dictionary and d.has("gold"):
		return d
	return {}


static func _apply(d: Dictionary) -> void:
	var g := maxi(0, int(d.get("gold", 0)))
	var lg: Variant = d.get("ledger", [])
	if lg is Array and lg.size() == 3:
		var e := maxi(0, int(lg[0]))
		var sp := int(lg[1])
		var b := maxi(0, int(lg[2]))
		if g != e + b - sp:  # 장부와 맞지 않으면 작은 쪽
			g = clampi(g, 0, maxi(0, e + b - sp))
			sp = e + b - g
		_vault_set(g, e, sp, b)
	else:
		_vault_set(g, g, 0, 0)  # 장부가 없던 옛 저장
	iap_tokens = []
	var tk: Variant = d.get("iap", [])
	if tk is Array:
		for t in tk:
			iap_tokens.append(str(t))
	var u: Variant = d.get("ups", {})
	ups = u if u is Dictionary else {}
	var a: Variant = d.get("ach", {})
	ach = a if a is Dictionary else {}
	stats = default_stats()
	var s: Variant = d.get("stats", {})
	if s is Dictionary:
		for k in stats.keys():
			if not s.has(k):
				continue
			if stats[k] is Dictionary:
				stats[k] = s[k] if s[k] is Dictionary else {}
			else:
				stats[k] = int(s[k])
	var c: Variant = d.get("chars", {})
	chars = c if c is Dictionary else {}
	var sp: Variant = d.get("spirits", {})
	spirits = sp if sp is Dictionary else {}
	var sx: Variant = d.get("spirit_xp", {})
	spirit_xp = {}
	if sx is Dictionary:
		for k in sx:
			spirit_xp[str(k)] = maxi(0, int(sx[k]))
	# 예전 버전(골드로 정령 구매)에서 생긴 정령은 유대 기록이 없다. 정령은 던전에서 만나 계약해야 하므로 지운다.
	for k in spirits.keys():
		if not spirit_xp.has(str(k)):
			spirits.erase(k)
	settings = default_settings()
	var st: Variant = d.get("settings", {})
	if st is Dictionary:
		for k in settings.keys():
			if st.has(k) and typeof(st[k]) == typeof(settings[k]):
				settings[k] = st[k]
			elif st.has(k) and settings[k] is float and (st[k] is int or st[k] is float):
				settings[k] = float(st[k])
	wbag = {}
	var wb: Variant = d.get("wbag", {})
	if wb is Dictionary:
		for k in wb:
			if not Data.witem(str(k)).is_empty() and int(wb[k]) > 0:
				wbag[str(k)] = int(wb[k])
	wequip = {}
	var we: Variant = d.get("wequip", {})
	if we is Dictionary:
		for k in we:
			var w := Data.witem(str(we[k]))
			if not w.is_empty() and w["cls"] == str(k):
				wequip[str(k)] = str(we[k])
	wshop = {}
	var ws: Variant = d.get("wshop", {})
	if ws is Dictionary:
		for k in ws:
			if ws[k] is Array:
				var lst: Array = []
				for id in ws[k]:
					lst.append(str(id) if not Data.witem(str(id)).is_empty() else "")
				wshop[str(k)] = lst
	wshop_day = str(d.get("wshop_day", ""))
	items = {}
	var it: Variant = d.get("items", {})
	if it is Dictionary:
		for k in it:
			if Data.CONSUMABLES.has(str(k)) and int(it[k]) > 0:
				items[str(k)] = int(it[k])
	var dl: Variant = d.get("daily", {})
	daily = dl if dl is Dictionary and dl.get("list") is Array and dl.get("got") is Array and dl.get("prog") is Dictionary else {}
	var sdy: Variant = d.get("spirit_day", {})
	spirit_day = sdy if sdy is Dictionary else {}
	ad_day = str(d.get("ad_day", ""))
	var at: Variant = d.get("attend", {})
	attend = at if at is Dictionary else {}
	mastery = {}
	var ms: Variant = d.get("mastery", {})
	if ms is Dictionary:
		for k in ms:
			if ms[k] is Dictionary:
				mastery[str(k)] = {"lv": clampi(int(ms[k].get("lv", 1)), 1, Data.MASTERY_MAX), "xp": maxi(0, int(ms[k].get("xp", 0)))}
	gshop = []
	var gsv: Variant = d.get("gshop", [])
	if gsv is Array:
		for v in gsv:
			gshop.append(str(v) if not Data.unique(str(v)).is_empty() else "")
	var mt: Variant = d.get("meta", {})
	meta = mt if mt is Dictionary else {}
	first_clear = []
	var fc: Variant = d.get("first_clear", [])
	if fc is Array:
		for v in fc:
			first_clear.append(int(v))
	hero_name = clean_name(str(d.get("hero_name", "")))
	start_char = str(d.get("start_char", ""))
	if not Data.char_def(start_char).has("id"):
		start_char = ""
	stage_clear = clampi(int(d.get("stage_clear", 0)), 0, Data.STAGES.size())
	sel_stage = clampi(int(d.get("sel_stage", 1)), 1, mini(stage_clear + 1, Data.STAGES.size()))
	sel_char = str(d.get("sel_char", "warrior"))
	sel_spirit = str(d.get("sel_spirit", ""))
	if not char_unlocked(sel_char):
		sel_char = Data.CHARACTERS[0]["id"]
	if sel_spirit != "" and spirit_level(sel_spirit) == 0:
		sel_spirit = ""
	_load_gear(d)


static func load_data() -> void:
	recovered = false
	tampered = false
	stats = default_stats()
	settings = default_settings()
	_vault_set(0, 0, 0, 0)
	iap_tokens = []
	var bad := {}
	var d := _read(PATH)
	if d.has("_bad"):
		bad = d["_bad"]
		d = {}
	if d.is_empty() and FileAccess.file_exists(PATH):
		# 메인 파일이 있는데 읽을 수 없다 = 손상. 보존해 두고 백업으로 복구한다.
		DirAccess.copy_absolute(PATH, PATH + ".corrupt")
		recovered = true
	for p in [BAK, TMP]:  # TMP: 교체 직전에 끊긴 경우
		if not d.is_empty():
			break
		d = _read(p)
		if d.has("_bad"):
			if bad.is_empty():
				bad = d["_bad"]
			d = {}
		recovered = recovered or not d.is_empty()
	if d.is_empty() and not bad.is_empty():
		# 서명이 맞는 저장이 하나도 없다 = 누군가 고쳤다. 진행은 살리고 골드와 소모품은 없앤다
		tampered = true
		recovered = true
		d = bad
		d["gold"] = 0
		d["ledger"] = [0, 0, 0]
		d["items"] = {}
	if not d.is_empty():
		_apply(d)
		if recovered:
			save_data()  # 복구한 내용으로 메인 파일을 다시 만든다


## 안전하게 저장. 성공하면 true.
static func save_data() -> bool:
	if readonly:
		return true
	var data := {
		"v": VERSION, "gold": gold, "ledger": ledger(), "iap": iap_tokens, "ups": ups, "ach": ach, "stats": stats,
		"sel_char": sel_char, "sel_spirit": sel_spirit, "chars": chars, "spirits": spirits, "spirit_xp": spirit_xp, "settings": settings,
		"gearsets": _all_gearsets(), "wbag": wbag, "wequip": wequip, "wshop": wshop, "wshop_day": wshop_day,
		"stage_clear": stage_clear, "sel_stage": sel_stage,
		"items": items, "daily": daily, "spirit_day": spirit_day, "ad_day": ad_day, "attend": attend, "mastery": mastery, "first_clear": first_clear, "meta": meta,
		"ubags": _all_ubags(), "gshop": gshop, "hero_name": hero_name, "start_char": start_char,
	}
	var f := FileAccess.open(TMP, FileAccess.WRITE)
	if f == null:
		return false
	var body := JSON.stringify(data)
	f.store_string(body + SIG_MARK + _sign(body))
	f.flush()
	f.close()
	var chk := _read(TMP)
	if chk.is_empty() or chk.has("_bad"):
		return false
	if FileAccess.file_exists(PATH):
		DirAccess.copy_absolute(PATH, BAK)
	if DirAccess.rename_absolute(TMP, PATH) != OK:
		# 일부 플랫폼은 덮어쓰기 이동이 안 된다
		DirAccess.remove_absolute(PATH)
		return DirAccess.rename_absolute(TMP, PATH) == OK
	return true


static func level(id: String) -> int:
	return int(ups.get(id, 0))


## 구매 성공 시 true
static func buy(id: String) -> bool:
	var lv := level(id)
	if lv >= int(Data.UPGRADES[id]["max"]):
		return false
	var cost := Data.upgrade_cost(id, lv)
	if gold < cost:
		return false
	gold -= cost
	ups[id] = lv + 1
	save_data()
	return true


# ---------- 캐릭터, 정령, 설정 ----------
static func char_unlocked(id: String) -> bool:
	return int(Data.char_def(id)["cost"]) == 0 or chars.has(id)


## 해금 성공 시 true
static func unlock_char(id: String) -> bool:
	if char_unlocked(id):
		return false
	var cost := int(Data.char_def(id)["cost"])
	if gold < cost:
		return false
	gold -= cost
	chars[id] = true
	save_data()
	return true


## 0이면 계약하지 않음
static func spirit_level(id: String) -> int:
	return int(spirits.get(id, 0))


## 정령과 계약. 처음이면 Lv1, 이미 계약했으면 다음 레벨 필요량의 25%를 유대로 받는다(바로 레벨이 오르지는 않는다). 새 레벨을 돌려준다.
static func contract_spirit(id: String) -> int:
	sel_spirit = id
	if spirit_level(id) == 0:
		spirits[id] = 1
		spirit_xp[id] = 0
	else:
		var lv := spirit_level(id)
		if lv < Data.SPIRIT_MAX:
			add_spirit_xp(id, int(Data.SPIRIT_XP[lv - 1] * Data.SPIRIT_MEET_BONUS))
	save_data()
	return spirit_level(id)


## 다음 레벨까지 필요한 유대(최대 레벨이면 0)
static func spirit_need(id: String) -> int:
	var lv := spirit_level(id)
	return Data.SPIRIT_XP[lv - 1] if lv >= 1 and lv < Data.SPIRIT_MAX else 0


## 다음 레벨 시련: 깨야 하는 스테이지 수(0이면 조건 없음)
static func spirit_gate(id: String) -> int:
	var lv := spirit_level(id)
	return Data.SPIRIT_GATE[lv - 1] if lv >= 1 and lv < Data.SPIRIT_MAX else 0


## 유대를 더한다. 가득 차고 시련을 통과했으면 레벨이 오르고 true. 시련 전에는 가득 찬 채로 멈춘다.
static func add_spirit_xp(id: String, n: int) -> bool:
	var lv := spirit_level(id)
	if lv <= 0 or lv >= Data.SPIRIT_MAX:
		return false
	var need := spirit_need(id)
	var x := mini(int(spirit_xp.get(id, 0)) + n, need)
	if x >= need and stage_clear >= spirit_gate(id):
		spirits[id] = lv + 1
		spirit_xp[id] = 0
		return true
	spirit_xp[id] = x
	return false



static func spirit_count() -> int:
	var n := 0
	for sd in Data.SPIRITS:
		if spirit_level(sd["id"]) > 0:
			n += 1
	return n


static func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	save_data()


# ---------- 가방, 장착, 대장간 ----------
## 모든 장비는 id 아이템(Data.unique): 생성 장비 g_*, 직업 세트 u_*@직업. 가방 ubag {id: 개수}.
## 장착은 직업마다 따로: gear(칸 -> 등급), gear_u(칸 -> id)는 지금 직업 것, 다른 직업은 gearsets에 보관.

## 저장을 불러올 때: 직업별 장착 + 가방. 예전 저장(v4 이하)의 등급 장비·이름 장비·세트 장비는 지금 직업의 새 장비로 바꾼다.
static func _load_gear(d: Dictionary) -> void:
	var cls := sel_char
	# 직업마다 가방: 새 저장은 ubags, 예전 저장(ubag 하나)은 아이템 직업대로 나누고 공용은 지금 직업에
	var all := {}
	var ubs: Variant = d.get("ubags", {})
	if ubs is Dictionary:
		for c in ubs:
			if Data.CLASS_STATS.has(str(c)) and ubs[c] is Dictionary:
				for k in ubs[c]:
					var nid := convert_gear_id(str(k), str(c))
					if nid != "" and int(ubs[c][k]) > 0:
						_put(all, _owner_of(nid, str(c)), nid, int(ubs[c][k]))
	var ub: Variant = d.get("ubag", {})
	if ub is Dictionary:
		for k in ub:
			var nid := convert_gear_id(str(k), cls)
			if nid != "" and int(ub[k]) > 0:
				_put(all, _owner_of(nid, cls), nid, int(ub[k]))
	# 예전 등급 장비 가방 "종류:등급"
	var bg: Variant = d.get("bag", {})
	if bg is Dictionary:
		for k in bg:
			var parts := str(k).split(":")
			if parts.size() == 2 and int(bg[k]) > 0:
				var nid := convert_tier_item(parts[0], int(parts[1]), cls)
				if nid != "":
					_put(all, cls, nid, int(bg[k]))
	ubag = {}
	ubags = all
	bag = {}
	gearsets = {}
	var gs: Variant = d.get("gearsets", {})
	if gs is Dictionary:
		for c in gs:
			if Data.CLASS_STATS.has(str(c)) and gs[c] is Dictionary:
				gearsets[str(c)] = _clean_set(gs[c], str(c))
	else:
		gs = {}
	if (gs as Dictionary).is_empty():
		# 예전 저장: 한 벌의 장착(gear 등급 + gear_u id)을 지금 직업 것으로 바꾼다
		var old := {}
		var gr: Variant = d.get("gear", {})
		var gu: Variant = d.get("gear_u", {})
		if gr is Dictionary:
			for sl in gr:
				var kind: String = Data.SLOT_KIND.get(str(sl), "")
				if kind == "":
					continue
				if gu is Dictionary and gu.has(sl):
					old[str(sl)] = convert_gear_id(str(gu[sl]), cls)
				else:
					old[str(sl)] = convert_tier_item(kind, int(gr[sl]), cls)
		gearsets[cls] = _clean_set({"gear_u": old}, cls)
	gear_cls = ""
	gear = {}
	gear_u = {}
	use_class(cls)
	for i in gshop.size():
		gshop[i] = convert_gear_id(str(gshop[i]), cls)


static func _clean_set(v: Dictionary, cls: String) -> Dictionary:
	var g := {}
	var gu := {}
	var src: Variant = v.get("gear_u", {})
	if src is Dictionary:
		for sl in Data.SLOTS:
			if src.has(sl):
				var id := str(src[sl])
				var u := Data.unique(id)
				if not u.is_empty() and Data.can_wear(id, cls) and Data.SLOT_KIND[sl] == u["kind"]:
					gu[sl] = id
					g[sl] = Data.utier(id)
	return {"gear": g, "gear_u": gu}


static func _all_gearsets() -> Dictionary:
	var out := gearsets.duplicate(true)
	if gear_cls != "":
		out[gear_cls] = {"gear": gear.duplicate(), "gear_u": gear_u.duplicate()}
	return out


## 지금 직업을 바꾼다: 낀 장비와 장비 가방을 그 직업 것으로 교체 (sel_char를 바꾸는 곳에서 부른다)
static func use_class(cls: String) -> void:
	if cls == gear_cls:
		return
	if gear_cls != "":
		gearsets[gear_cls] = {"gear": gear.duplicate(), "gear_u": gear_u.duplicate()}
		ubags[gear_cls] = ubag
	var st: Dictionary = gearsets.get(cls, {"gear": {}, "gear_u": {}})
	gear = (st.get("gear", {}) as Dictionary).duplicate()
	gear_u = (st.get("gear_u", {}) as Dictionary).duplicate()
	gearsets.erase(cls)
	ubag = ubags.get(cls, {})
	ubags.erase(cls)
	gear_cls = cls


static func _all_ubags() -> Dictionary:
	var out := ubags.duplicate(true)
	if gear_cls != "":
		out[gear_cls] = ubag.duplicate()
	return out


## 장비가 들어갈 가방의 주인: 직업 장비는 그 직업, 공용 장신구는 지금(얻은) 직업
static func _owner_of(id: String, cur: String) -> String:
	var c := str(Data.unique(id).get("cls", "any"))
	return cur if c == "any" or c == "" else c


static func _put(all: Dictionary, owner: String, id: String, n: int) -> void:
	if not all.has(owner):
		all[owner] = {}
	all[owner][id] = int(all[owner].get(id, 0)) + n


## 직업 cls의 장비 가방(지금 직업이면 ubag)
static func ubag_of(cls: String) -> Dictionary:
	return ubag if cls == gear_cls else ubags.get(cls, {})


## 가방 용량과 쓰는 양 (낀 것은 빼고): 그 직업 무기 + 그 직업 장비 가방
static func bag_cap(cls: String) -> int:
	return int(Data.BAG_CAP.get(cls, 50)) + Data.BAG_UPGRADE * level("bag")


static func bag_load(cls: String) -> int:
	var n := 0
	for id in wbag:
		var w := Data.witem(id)
		if not w.is_empty() and w["cls"] == cls:
			n += Data.item_size("w", id) * int(wbag[id])
	var ub := ubag_of(cls)
	for id in ub:
		n += Data.item_size("u", id) * int(ub[id])
	return n


## 이 아이템이 들어갈 자리가 있나. kind "w"/"u"
static func bag_room(cls: String, kind: String, id: String, n: int = 1) -> bool:
	return bag_load(cls) + Data.item_size(kind, id) * n <= bag_cap(cls)


## 무기·장비 아이템의 주인 직업 (공용 장신구는 지금 직업)
static func item_owner(kind: String, id: String) -> String:
	if kind == "w":
		return str(Data.witem(id).get("cls", ""))
	return _owner_of(id, gear_cls if gear_cls != "" else sel_char)


## 예전 등급 장비(종류, 등급) → 새 장비 id. 반지는 공용, 나머지는 그 직업 기본형 0번
static func convert_tier_item(kind: String, tier: int, cls: String) -> String:
	tier = clampi(tier, 1, Data.MAX_TIER)
	if kind == "ring" or kind == "neck":
		return Data.gear_id("any", kind, 0, tier)
	if not Data.CLASS_KINDS.has(kind):
		return ""
	return Data.gear_id(cls, kind, 0, tier)


## 이름 장비 효과 → 비슷한 접두어
const NAMED_TO_AFFIX := {"burn": "fire", "frost": "frost", "chain": "storm", "stun": "storm", "dodge": "shadow", "execute": "shadow",
	"xp": "sage", "luck": "lucky", "gold": "lucky", "thorns": "ward", "shield": "ward", "kill_scd": "time", "res_gain": "time",
	"kb": "giant", "crit_heal": "giant", "kill_heal": "giant", "crit_dmg": "fire", "rage": "fire", "kill_burst": "fire", "elite": "storm"}


## 예전 장비 id → 새 id (이미 새 id면 그대로, 모르는 것은 "")
static func convert_gear_id(id: String, cls: String) -> String:
	if id.begins_with("g_"):
		return id if not Data.gitem(id).is_empty() else ""
	if id.contains("@"):
		return id if not Data.unique(id).is_empty() else ""
	if id.begins_with("u_"):
		var nid := id + "@" + cls
		return nid if not Data.unique(nid).is_empty() else ""
	if id.begins_with("n_"):
		var u := Data.unique(id)
		if u.is_empty():
			return ""
		var kind: String = u["kind"]
		var eff: String = u["st"].keys()[0]
		var c := "any" if kind == "ring" else cls
		return Data.gear_id(c, kind, 0, int(u["tier"]), NAMED_TO_AFFIX.get(eff, ""))
	return ""


static func ucount(id: String) -> int:
	return int(ubag.get(id, 0))


## 장비를 주인 직업의 가방에 넣는다(용량은 부르는 쪽이 bag_room으로 확인한다)
static func add_unique(id: String, n: int = 1) -> void:
	if Data.unique(id).is_empty():
		return
	Meta.seen("u", id)
	var owner := _owner_of(id, gear_cls if gear_cls != "" else sel_char)
	if owner == gear_cls or gear_cls == "":
		ubag[id] = ucount(id) + n
	else:
		if not ubags.has(owner):
			ubags[owner] = {}
		ubags[owner][id] = int(ubags[owner].get(id, 0)) + n


static func _take_unique(id: String) -> bool:
	var c := ucount(id)
	if c <= 0:
		return false
	if c == 1:
		ubag.erase(id)
	else:
		ubag[id] = c - 1
	return true


## 칸에 있던 장비를 가방으로 돌려보낸다
static func _return_slot(sl: String) -> void:
	if gear_u.has(sl):
		ubag[gear_u[sl]] = int(ubag.get(gear_u[sl], 0)) + 1
		gear_u.erase(sl)
	gear.erase(sl)


static func unequip(slot: String) -> void:
	if not gear_u.has(slot):
		return
	_return_slot(slot)
	save_data()


## 장비가 들어갈 칸. 반지는 빈 칸 → 낮은 등급 칸
static func slot_for(kind: String) -> String:
	if kind != "ring":
		return kind
	if not gear_u.has("ring1"):
		return "ring1"
	if not gear_u.has("ring2"):
		return "ring2"
	return "ring1" if int(gear.get("ring1", 0)) <= int(gear.get("ring2", 0)) else "ring2"


## 장비를 낀다(지금 직업). 다른 직업 장비는 낄 수 없다. 장착한 칸(실패 시 "")
static func equip_unique(id: String) -> String:
	var u := Data.unique(id)
	if u.is_empty() or ucount(id) <= 0 or not Data.can_wear(id, gear_cls):
		return ""
	var sl := slot_for(u["kind"])
	_take_unique(id)
	_return_slot(sl)
	gear[sl] = Data.utier(id)
	gear_u[sl] = id
	save_data()
	return sl


## 합성 가능: 생성 장비(g_*)이고 신화 미만, 같은 것 FORGE_N개
static func can_combine_gear(id: String) -> bool:
	var u := Data.gitem(id)
	return not u.is_empty() and int(u["tier"]) < Data.MAX_TIER and ucount(id) >= Data.FORGE_N


## 같은 장비 FORGE_N개 → 한 등급 위 1개(접두어 유지). 만든 id(실패 시 "")
static func combine_gear(id: String) -> String:
	if not can_combine_gear(id):
		return ""
	var u := Data.gitem(id)
	for i in Data.FORGE_N:
		_take_unique(id)
	var nid := Data.gear_id(u["cls"], u["kind"], int(u["ti"]), int(u["tier"]) + 1, u["affix"])
	add_unique(nid)
	save_data()
	return nid


# ---------- 직업 무기 아이템 ----------
## 직업이 끼고 있는 무기 id. 아무것도 없으면 하 등급 기본 무기(가방에서 빼지 않는 공짜 무기).
static func weapon_of(cls: String) -> String:
	return str(wequip.get(cls, Data.STARTER_WEAPON.get(cls, "")))


static func wcount(id: String) -> int:
	return int(wbag.get(id, 0))


static func add_weapon(id: String, n: int = 1) -> void:
	if Data.witem(id).is_empty():
		return
	Meta.seen("w", id)
	wbag[id] = wcount(id) + n


static func _take_weapon(id: String) -> bool:
	var c := wcount(id)
	if c <= 0:
		return false
	if c == 1:
		wbag.erase(id)
	else:
		wbag[id] = c - 1
	return true


## 가방의 무기를 그 직업에 낀다. 끼고 있던 무기는 가방으로(기본 무기도 한 자루로 돌아간다).
static func equip_weapon(id: String) -> bool:
	var w := Data.witem(id)
	if w.is_empty() or not _take_weapon(id):
		return false
	var cls: String = w["cls"]
	add_weapon(weapon_of(cls))
	wequip[cls] = id
	save_data()
	return true


## 직업 cls의 grade 등급 무기 개수(가방)
static func wgrade_count(cls: String, grade: int) -> int:
	var n := 0
	for id in bag_weapons(cls, grade):
		n += wcount(id)
	return n


## 가방에 있는 그 직업 무기 id (변종 포함). grade 0이면 모든 등급, 등급 높은 순
static func bag_weapons(cls: String, grade: int = 0) -> Array[String]:
	var out: Array[String] = []
	for id in wbag:
		var w := Data.witem(id)
		if not w.is_empty() and w["cls"] == cls and (grade == 0 or int(w["g"]) == grade):
			out.append(id)
	out.sort_custom(func(a, b):
		var ga := int(Data.witem(a)["g"])
		var gb := int(Data.witem(b)["g"])
		return ga > gb if ga != gb else a < b)
	return out


## 같은 직업, 같은 등급 무기 FORGE_N개 → 한 등급 위 무작위 무기 1개. 만든 무기 id(실패 시 "")
static func combine_weapons(cls: String, grade: int) -> String:
	if grade >= Data.WGRADE_MAX or wgrade_count(cls, grade) < Data.FORGE_N:
		return ""
	var need := Data.FORGE_N
	# 개수가 많은 것부터 쓴다
	var lst := bag_weapons(cls, grade)
	lst.sort_custom(func(a, b): return wcount(a) > wcount(b))
	for id in lst:
		while need > 0 and _take_weapon(id):
			need -= 1
	var ups := Data.witems(cls, grade + 1)
	var made: String = Data.vary(ups[randi() % ups.size()]["id"], 0.3)
	add_weapon(made)
	save_data()
	return made


## 무기 상점 진열: 직업마다 하루 WSHOP_N칸. 날이 바뀌면(기기 날짜) 새로 채운다. 칸 값 ""는 팔림.
const WSHOP_N := 12
static func shop_offers(cls: String) -> Array:
	if wshop_day != today():
		wshop_day = today()
		wshop = {}
	if not wshop.has(cls) or (wshop[cls] as Array).size() != WSHOP_N:
		reroll_shop(cls)
	return wshop[cls]


## 진열을 채운다: 그 직업 무기 종류마다 한 칸씩(8) + 무작위 4칸, 등급 순으로 정렬.
## 깬 스테이지가 높을수록 좋은 등급이 나올 확률이 오른다. 전설은 3스테이지를 깬 뒤부터 드물게.
static func reroll_shop(cls: String) -> void:
	var types: Array = Data.CLASS_WTYPES.get(cls, []).duplicate()
	types.shuffle()
	while types.size() < WSHOP_N:
		types.append(Data.CLASS_WTYPES[cls][randi() % Data.CLASS_WTYPES[cls].size()])
	var lst: Array = []
	for t in types:
		var g := Data.roll_wgrade(stage_clear + 1, false, true)
		var pool := Data.witems(cls, g).filter(func(w): return w["type"] == t)
		if pool.is_empty():
			pool = Data.witems(cls, g)
		if pool.is_empty():
			pool = Data.witems(cls, 1)
		lst.append(Data.vary(pool[randi() % pool.size()]["id"], 0.35))
	lst.sort_custom(func(a, b): return int(Data.witem(a)["g"]) < int(Data.witem(b)["g"]))
	wshop[cls] = lst


static func buy_offer(cls: String, idx: int) -> String:
	var offers := shop_offers(cls)
	if idx < 0 or idx >= offers.size() or offers[idx] == "":
		return ""
	var id: String = offers[idx]
	var price: int = Data.wprice(Data.witem(id))
	if gold < price or not bag_room(cls, "w", id):
		return ""
	gold -= price
	add_weapon(id)
	offers[idx] = ""
	save_data()
	return id


# ---------- 소모품 ----------
static func item_count(id: String) -> int:
	return int(items.get(id, 0))


static func add_consumable(id: String, n: int = 1) -> void:
	if Data.CONSUMABLES.has(id):
		items[id] = item_count(id) + n


static func use_consumable(id: String, n: int = 1) -> int:
	var c := mini(item_count(id), n)
	if c <= 0:
		return 0
	if item_count(id) - c <= 0:
		items.erase(id)
	else:
		items[id] = item_count(id) - c
	return c


static func buy_consumable(id: String) -> bool:
	var cost := int(Data.CONSUMABLES[id]["cost"])
	if gold < cost:
		return false
	gold -= cost
	add_consumable(id)
	save_data()
	return true


## 보상을 준다. cls: 무기 보상을 받을 직업. 받은 내용 글자를 돌려준다
static func grant(r: Dictionary, cls: String) -> String:
	gold += int(r.get("gold", 0))
	if r.has("item"):
		add_consumable(str(r["item"]), int(r.get("n", 1)))
	var txt := Data.reward_text(r)
	if r.has("weapon"):
		var pool := Data.witems(cls, int(r["weapon"]))
		if not pool.is_empty():
			var w: Dictionary = pool[randi() % pool.size()]
			add_weapon(w["id"])
			txt = txt.replace(TranslationServer.translate("[%s] 무기") % TranslationServer.translate(Data.WGRADE_NAMES[int(r["weapon"]) - 1]), "[%s] %s" % [TranslationServer.translate(Data.WGRADE_NAMES[int(r["weapon"]) - 1]), Data.wname(w)])
	return txt


static func today() -> String:
	return Time.get_date_string_from_system()


# ---------- 정령 하루 사용 ----------
## 오늘 남은 무료 횟수 (날짜가 바뀌면 다시 찬다)
static func spirit_free_left() -> int:
	if str(spirit_day.get("date", "")) != today():
		return Data.SPIRIT_DAILY
	return maxi(0, Data.SPIRIT_DAILY - int(spirit_day.get("used", 0)))


## 판 시작에 정령을 데려가며 1회 쓴다. 무료가 남았으면 "free", 정령의 부름을 썼으면 "call", 못 데려가면 ""
static func spirit_use() -> String:
	if spirit_free_left() > 0:
		if str(spirit_day.get("date", "")) != today():
			spirit_day = {"date": today(), "used": 0}
		spirit_day["used"] = int(spirit_day.get("used", 0)) + 1
		return "free"
	if use_consumable("spirit_call") > 0:
		return "call"
	return ""


# ---------- 일일 임무 ----------
## 날짜가 바뀌었으면 새 임무 3개를 뽑는다
static func daily_refresh() -> void:
	var d := today()
	if daily.get("date", "") == d and (daily.get("list", []) as Array).size() == Data.DAILY_N:
		return
	var pool: Array = Data.DAILY_POOL.duplicate()
	pool.shuffle()
	var lst: Array = []
	for i in Data.DAILY_N:
		var e: Dictionary = pool[i]
		var ns: Array = e["n"]
		lst.append({"key": e["key"], "n": int(ns[randi() % ns.size()]), "gold": int(e["gold"])})
	daily = {"date": d, "list": lst, "prog": {}, "got": [false, false, false], "bonus": false}


static func daily_add(key: String, v: float) -> void:
	if v <= 0.0:
		return
	daily_refresh()
	var pr: Dictionary = daily["prog"]
	pr[key] = float(pr.get(key, 0.0)) + v


static func daily_prog(i: int) -> float:
	var e: Dictionary = daily["list"][i]
	return float((daily["prog"] as Dictionary).get(e["key"], 0.0))


static func daily_done(i: int) -> bool:
	return daily_prog(i) >= float(daily["list"][i]["n"])


## 받을 수 있는 임무 보상 수 (메뉴 알림 표시)
static func daily_ready() -> int:
	daily_refresh()
	var n := 0
	for i in Data.DAILY_N:
		if daily_done(i) and not bool(daily["got"][i]):
			n += 1
	var all := true
	for i in Data.DAILY_N:
		all = all and bool(daily["got"][i])
	if all and not bool(daily.get("bonus", false)):
		n += 1
	return n


static func daily_claim(i: int, cls: String) -> String:
	daily_refresh()
	if i < 0:
		for k in Data.DAILY_N:
			if not bool(daily["got"][k]):
				return ""
		if bool(daily.get("bonus", false)):
			return ""
		daily["bonus"] = true
		var t := grant(Data.DAILY_BONUS, cls)
		save_data()
		return t
	if not daily_done(i) or bool(daily["got"][i]):
		return ""
	daily["got"][i] = true
	var t2 := grant({"gold": int(daily["list"][i]["gold"])}, cls)
	save_data()
	return t2


# ---------- 출석 ----------
## 날짜 문자열(YYYY-MM-DD) 사이 일수 b - a. 읽을 수 없으면 0
static func days_between(a: String, b: String) -> int:
	if a == "" or b == "":
		return 0
	var ua := Time.get_unix_time_from_datetime_string(a + "T12:00:00")
	var ub := Time.get_unix_time_from_datetime_string(b + "T12:00:00")
	return int(round(float(ub - ua) / 86400.0))


## 하루 하나씩 증가하는 출석 계산 (저장·보상 없이, 테스트용으로 분리). 오늘 날짜 d를 받아 새 attend 사전과 정보를 돌려준다.
## 결과: {state: 새 attend, day: 누적, streak, gap, used_guard, broken, rollback}
static func attend_step(a: Dictionary, d: String) -> Dictionary:
	var st := a.duplicate()
	var last := String(st.get("last", ""))
	# 예전 저장(last, days만): 연속 1일로 시작
	if not st.has("streak"):
		st["streak"] = 1 if last != "" else 0
		st["best"] = maxi(int(st.get("best", 0)), int(st["streak"]))
		st["guard"] = 0
	var gap := days_between(last, d) if last != "" else 1
	var res := {"gap": gap, "used_guard": 0, "broken": false, "rollback": false}
	if last == d:
		res["state"] = st
		return res
	if gap < 0:
		# 시계를 뒤로 돌렸다: 보상도 변화도 없다
		res["rollback"] = true
		res["state"] = st
		return res
	var streak := int(st["streak"])
	var guard := int(st.get("guard", 0))
	if gap <= 1:
		streak += 1
	else:
		var miss := gap - 1
		if miss <= guard:
			guard -= miss
			res["used_guard"] = miss
			streak += 1
		else:
			streak = 1
			res["broken"] = true
	if streak > 0 and streak % Rewards.GUARD_EVERY == 0:
		guard = mini(Rewards.GUARD_MAX, guard + 1)
	st["last"] = d
	st["days"] = int(st.get("days", 0)) + 1
	st["streak"] = streak
	st["best"] = maxi(int(st.get("best", 0)), streak)
	st["guard"] = guard
	res["state"] = st
	res["day"] = int(st["days"])
	res["streak"] = streak
	return res


## 오늘 처음이면 출석 보상(매일 + 연속 이정표)을 주고 {day, streak, text, milestone, guard_used, broken}를 돌려준다. 이미 받았으면 빈 사전
static func attend_check(cls: String) -> Dictionary:
	var r := attend_step(attend, today())
	attend = r["state"]
	if not r.has("day"):
		return {}
	var day := int(r["day"])
	var streak := int(r["streak"])
	var t := Rewards.grant_all(Rewards.attend_reward(day), cls)
	var ms := ""
	var mr := Rewards.streak_reward(streak)
	if not mr.is_empty():
		ms = Rewards.grant_all(mr, cls)
	save_data()
	return {"day": day, "week_day": (day - 1) % Data.ATTEND.size() + 1, "streak": streak, "text": t, "milestone": ms,
		"guard_used": int(r["used_guard"]), "broken": bool(r["broken"])}


## 판이 끝날 때: 의미 있는 판(60초 이상 또는 승리)이면 오늘 플레이로 기록. 연속 플레이 이정표 보상 글자(없으면 "")
static func play_mark(cls: String, ok: bool, d: String = "") -> String:
	if not ok:
		return ""
	if d == "":
		d = today()
	var last := String(attend.get("play_last", ""))
	if last == d:
		return ""
	var gap := days_between(last, d) if last != "" else 1
	if gap < 0:
		return ""
	var n := int(attend.get("play_streak", 0))
	n = n + 1 if gap == 1 else 1
	attend["play_last"] = d
	attend["play_streak"] = n
	attend["play_best"] = maxi(int(attend.get("play_best", 0)), n)
	var rs := Rewards.play_reward(n)
	var t := ""
	if not rs.is_empty():
		t = TranslationServer.translate("연속 플레이 %d일 보상: %s") % [n, Rewards.grant_all(rs, cls)]
	save_data()
	return t


# ---------- 직업 숙련도 ----------
static func mastery_level(cls: String) -> int:
	return int((mastery.get(cls, {}) as Dictionary).get("lv", 1))


static func mastery_xp(cls: String) -> int:
	return int((mastery.get(cls, {}) as Dictionary).get("xp", 0))


## 경험치를 더하고, 오른 레벨마다 보상을 주고 알림 글자 목록을 돌려준다
static func add_mastery(cls: String, xp: int) -> Array[String]:
	var out: Array[String] = []
	if xp <= 0:
		return out
	var lv := mastery_level(cls)
	var cur := mastery_xp(cls) + xp
	while lv < Data.MASTERY_MAX and cur >= Data.mastery_need(lv):
		cur -= Data.mastery_need(lv)
		lv += 1
		var line := TranslationServer.translate("%s 숙련도 Lv%d!") % [TranslationServer.translate(Data.char_def(cls)["name"]), lv]
		if Data.MASTERY_REWARD.has(lv):
			line += "  " + grant(Data.MASTERY_REWARD[lv], cls)
		out.append(line)
	if lv >= Data.MASTERY_MAX:
		cur = 0
	mastery[cls] = {"lv": lv, "xp": cur}
	return out



# ---------- 장비 상점 (이름 장비) ----------
const GSHOP_N := 8
const GSHOP_REROLL := 150


## 진열은 지금 직업 장비 + 공용. 다른 직업 장비가 진열돼 있으면(직업을 바꿨으면) 새로 진열한다.
static func gshop_offers(luck: float = 0.0) -> Array:
	var bad := gshop.size() != GSHOP_N
	for id in gshop:
		if str(id) != "" and not Data.can_wear(str(id), gear_cls):
			bad = true
	if bad:
		reroll_gshop(luck)
	return gshop


## 진열 교체: 깬 스테이지가 높을수록 높은 등급이 잘 나온다
static func reroll_gshop(luck: float = 0.0) -> void:
	gshop = []
	for i in GSHOP_N:
		gshop.append(Data.roll_gear(gear_cls if gear_cls != "" else sel_char, Data.roll_shop_tier(stage_clear, luck), luck))


static func gprice(id: String) -> int:
	return roundi(Data.gear_price(id) * Data.GSHOP_MARKUP)


static func buy_gshop(idx: int) -> String:
	var offers := gshop_offers()
	if idx < 0 or idx >= offers.size() or offers[idx] == "":
		return ""
	var id: String = offers[idx]
	if gold < gprice(id) or not bag_room(item_owner("u", id), "u", id):
		return ""
	gold -= gprice(id)
	add_unique(id)
	offers[idx] = ""
	save_data()
	return id


static func pay_gshop_reroll() -> bool:
	if gold < GSHOP_REROLL:
		return false
	gold -= GSHOP_REROLL
	reroll_gshop(float(level("luck")) * 5.0)
	save_data()
	return true


# ---------- 캐릭터 만들기 ----------
const NAME_MAX := 12


static func clean_name(n: String) -> String:
	n = n.strip_edges().replace("\n", " ").replace("[", "").replace("]", "")
	return n.substr(0, NAME_MAX)


## 이름을 짓고 시작 직업을 고른다. 고른 직업은 바로 해금된다(처음 한 번만).
static func create_hero(nm: String, cls: String) -> bool:
	nm = clean_name(nm)
	if nm == "":
		return false
	hero_name = nm
	if cls != "" and start_char == "" and Data.char_def(cls).has("id"):
		start_char = cls
		chars[cls] = true
		sel_char = cls
		use_class(cls)
	save_data()
	return true


# ---------- 판매 ----------
## 판매 가격. kind: "w" 무기 id, "u" 희귀·이름 장비 id, "g" 일반 장비 "종류:등급", "c" 소모품 id
static func sell_value(kind: String, id: String) -> int:
	match kind:
		"w":
			var w := Data.witem(id)
			return 0 if w.is_empty() else Data.sell_price(Data.wprice(w))
		"u":
			var u := Data.unique(id)
			if u.is_empty():
				return 0
			return Data.sell_price(Data.gear_price(id))
		"c":
			return Data.sell_price(int(Data.CONSUMABLES[id]["cost"])) if Data.CONSUMABLES.has(id) else 0
	return 0


## 가방에서 하나를 판다. 받은 골드(못 팔면 0). 장착 중인 것은 가방에 없으므로 팔리지 않는다.
static func sell(kind: String, id: String) -> int:
	var v := sell_value(kind, id)
	if v <= 0:
		return 0
	var ok := false
	match kind:
		"w": ok = _take_weapon(id)
		"u":
			if ucount(id) > 0:
				ubag[id] = ucount(id) - 1
				if int(ubag[id]) <= 0:
					ubag.erase(id)
				ok = true
		"c": ok = use_consumable(id) > 0
	if not ok:
		return 0
	gold += v
	save_data()
	return v


# ---------- 융합 ----------
## 무기 융합: 같은 직업 무기 2~5개 + 융합석 1개(+ 촉매) → 무작위 결과. ids는 가방의 무기 id(같은 것을 여러 번 넣을 수 있다).
## 결과: nerf(한 등급 아래), similar(같은 등급 다른 무기), up(한 등급 위), unique(유니크 등급 변종, 유니크끼리면 전설)
## 반환 {id, kind} (실패하면 빈 사전)
static func fuse_weapons(ids: Array, mats: Array) -> Dictionary:
	if ids.size() < Data.FUSE_MIN or ids.size() > Data.FUSE_MAX or not _fuse_ready(mats):
		return {}
	var need := {}
	var cls := ""
	var gsum := 0
	for id in ids:
		var w := Data.witem(str(id))
		if w.is_empty() or (cls != "" and w["cls"] != cls):
			return {}
		cls = w["cls"]
		gsum += int(w["g"])
		need[id] = int(need.get(id, 0)) + 1
	for id in need:
		if wcount(id) < int(need[id]):
			return {}
	for id in ids:
		_take_weapon(str(id))
	_use_mats(mats)
	var g := clampi(roundi(float(gsum) / ids.size()), 1, Data.WGRADE_MAX)
	var kind := Data.roll_fuse(Data.fuse_odds(ids.size(), mats))
	var rg := g
	var vp := 0.0
	match kind:
		"unique":
			rg = 6 if g >= 5 else 5
			vp = 1.0
		"up":
			rg = mini(g + 1, 5) if g < 5 else (6 if randf() < 0.3 else 5)
			vp = 0.5
		"similar":
			vp = 0.6
		"nerf":
			rg = maxi(1, g - 1)
	var pool := Data.witems(cls, rg)
	var made: String = pool[randi() % pool.size()]["id"]
	if kind == "similar" and pool.size() > 1:
		for _i in 6:
			if not ids.has(made) and not ids.has(made.split("~")[0]):
				break
			made = pool[randi() % pool.size()]["id"]
	made = Data.vary(made, vp)
	add_weapon(made)
	save_data()
	return {"id": made, "kind": kind}


## 장비 융합: 같은 직업(또는 공용) 장비 2~5개 + 융합석. 등급은 평균(세트 = 4).
## nerf 한 등급 아래, similar 같은 등급 다른 장비, up 한 등급 위, unique 그 직업 세트 장비. 결과는 지금 직업 장비 또는 공용.
static func fuse_gear(uids: Array, mats: Array) -> Dictionary:
	if uids.size() < Data.FUSE_MIN or uids.size() > Data.FUSE_MAX or not _fuse_ready(mats):
		return {}
	var need := {}
	var tsum := 0
	var cls := ""
	for id in uids:
		var u := Data.unique(str(id))
		if u.is_empty():
			return {}
		var c := str(u.get("cls", "any"))
		if c != "any":
			if cls != "" and c != cls:
				return {}
			cls = c
		tsum += Data.utier(str(id))
		need[id] = int(need.get(id, 0)) + 1
	for id in need:
		if ucount(id) < int(need[id]):
			return {}
	for id in uids:
		_take_unique(str(id))
	_use_mats(mats)
	if cls == "":
		cls = gear_cls if gear_cls != "" else sel_char
	var t := clampi(roundi(float(tsum) / uids.size()), 1, Data.MAX_TIER)
	var kind := Data.roll_fuse(Data.fuse_odds(uids.size(), mats))
	var made := ""
	match kind:
		"unique":
			var tpl: Dictionary = Data.UNIQUE_GEAR[randi() % Data.UNIQUE_GEAR.size()]
			made = tpl["id"] + "@" + cls
		"up":
			made = Data.roll_gear(cls, mini(t + 1, Data.MAX_TIER), 40.0)
		"similar":
			made = Data.roll_gear(cls, t, 20.0)
			for _i in 6:
				if not uids.has(made):
					break
				made = Data.roll_gear(cls, t, 20.0)
		_:
			made = Data.roll_gear(cls, maxi(1, t - 1))
	add_unique(made)
	save_data()
	return {"id": made, "kind": kind}


static func _fuse_ready(mats: Array) -> bool:
	if item_count("fuse_stone") < 1:
		return false
	for m in mats:
		if not Data.FUSE_MATS.has(m) or item_count(m) < 1:
			return false
	return true


static func _use_mats(mats: Array) -> void:
	use_consumable("fuse_stone")
	for m in mats:
		use_consumable(m)
