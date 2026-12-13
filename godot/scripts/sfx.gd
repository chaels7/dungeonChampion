class_name Sfx
extends Node
## 효과음. res://assets/audio/ 에 sfx_*.ogg|wav|mp3 가 있으면 그 파일을 쓰고, 없으면 코드로 합성한 임시음을 쓴다.
## 같은 접두어의 파일(sfx_hit_flesh_1, _2, ...)이 여러 개면 매번 랜덤으로 고른다. 파일명 규칙은 docs/ASSETS.md 5장.
const RATE := 22050
const VOICES := 32
const AUDIO_DIR := "res://assets/audio/"
const EXTS := ["ogg", "wav", "mp3"]
## 내부 키 -> 파일 접두어
const FILES := {
	"hit": "sfx_hit_flesh", "bone": "sfx_hit_bone", "crit": "sfx_hit_crit", "thump": "sfx_hit_thump",
	"kill": "sfx_kill", "swing": "sfx_swing", "arrow": "sfx_arrow", "zap": "sfx_lightning",
	"hurt": "sfx_player_hurt", "dead": "sfx_gameover", "xp": "sfx_xp", "levelup": "sfx_levelup",
	"evolve": "sfx_evolve", "chest": "sfx_chest", "boss": "sfx_boss",
	# 직업 무기, 기술, 궁극기용. 파일이 없으면 FALLBACK의 소리를 쓴다.
	"heavy": "sfx_heavy", "slam": "sfx_slam", "boom": "sfx_boom", "explode": "sfx_explode",
	"fire": "sfx_fire", "ice": "sfx_ice", "magic": "sfx_magic", "holy": "sfx_holy",
	"dark": "sfx_dark", "roar": "sfx_roar", "wind": "sfx_wind", "snipe": "sfx_snipe", "ult": "sfx_ult",
	# 대량·정예 처치, 기술 시전 타격 (tools/make_sfx_punch.py)
	"kill_big": "sfx_kill_big", "cast": "sfx_cast",
}
const FALLBACK := {
	"heavy": "swing", "slam": "boss", "boom": "boss", "explode": "kill", "fire": "arrow",
	"ice": "zap", "magic": "zap", "holy": "evolve", "dark": "kill", "roar": "boss",
	"wind": "swing", "snipe": "arrow", "ult": "boss", "kill_big": "explode", "cast": "heavy",
}
const DUCK_DB := -9.0
var streams := {}
var from_file := {}
var players: Array[AudioStreamPlayer] = []
## 목소리마다 중요한 소리인지(2026-12-13: 기술 소리가 0.5초 만에 타격·처치음에 빼앗겨 끊겼다).
## 낮은 우선순위 소리는 빈 목소리나 다른 낮은 소리 자리만 쓰고, 중요한 소리를 끊지 않는다
var vprio: Array[bool] = []
var last := {}
var voice := 0
var xp_step := 0
var muted := false
var combo := 0
var combo_t := 0.0
## 짧은 시간 안의 처치 수(대량 처치 소리)
var kill_n := 0
var kill_t := 0.0
## SFX/BGM 버스를 만든다. 여러 번 불러도 한 번만 만든다. SFX 버스에는 컴프레서와 리미터를 건다.
static func setup_buses() -> void:
	if AudioServer.get_bus_index("SFX") >= 0:
		return
	var sfx_i := AudioServer.bus_count
	AudioServer.add_bus(sfx_i)
	AudioServer.set_bus_name(sfx_i, "SFX")
	AudioServer.set_bus_send(sfx_i, "Master")
	var comp := AudioEffectCompressor.new()
	comp.threshold = -14.0
	comp.ratio = 4.0
	comp.attack_us = 200.0
	comp.release_ms = 120.0
	AudioServer.add_bus_effect(sfx_i, comp)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(sfx_i, lim)
	var bgm_i := AudioServer.bus_count
	AudioServer.add_bus(bgm_i)
	AudioServer.set_bus_name(bgm_i, "BGM")
	AudioServer.set_bus_send(bgm_i, "Master")
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 20500.0
	AudioServer.add_bus_effect(bgm_i, lp)
	# 1번 효과: 궁극기 때 배경음악을 잠깐 줄이는 용도(duck_bgm)
	AudioServer.add_bus_effect(bgm_i, AudioEffectAmplify.new())
func _ready() -> void:
	setup_buses()
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		players.append(p)
		vprio.append(false)
	for key in FILES:
		var list := _load_files(FILES[key])
		if not list.is_empty():
			streams[key] = list
			from_file[key] = true
	var synth := _synth_set()
	for key in synth:
		if not streams.has(key):
			streams[key] = synth[key]
	for key in FALLBACK:
		if not streams.has(key) and streams.has(FALLBACK[key]):
			streams[key] = streams[FALLBACK[key]]
	if not from_file.is_empty():
		print("Sfx: 파일 효과음 %d종 로드 (%s)" % [from_file.size(), ", ".join(from_file.keys())])
func _process(delta: float) -> void:
	if combo > 0:
		combo_t -= delta
		if combo_t <= 0.0:
			combo = 0
## prefix, prefix_1, prefix_2 ... 형태의 파일을 모두 읽는다. 내보낸 빌드에서는 목록에 .import/.remap이 붙으므로 떼어 낸다.
func _load_files(prefix: String) -> Array:
	var out: Array = []
	var dir := DirAccess.open(AUDIO_DIR)
	if dir == null:
		return out
	var names := Array(dir.get_files())
	names.sort()
	var seen := {}
	for f: String in names:
		var n := f
		if n.ends_with(".import") or n.ends_with(".remap"):
			n = n.get_basename()
		if seen.has(n) or not EXTS.has(n.get_extension().to_lower()):
			continue
		var b := n.get_basename()
		if b != prefix and not (b.begins_with(prefix + "_") and b.substr(prefix.length() + 1).is_valid_int()):
			continue
		seen[n] = true
		var s = load(AUDIO_DIR + n)
		if s is AudioStream:
			out.append(s)
	return out
func _synth_set() -> Dictionary:
	var d := {}
	if not from_file.has("hit"):
		d["hit"] = [_synth(0.07, 200, 80, 2, 0.22, 0.22, 900), _synth(0.07, 170, 65, 2, 0.22, 0.22, 900), _synth(0.07, 230, 95, 2, 0.22, 0.22, 900)]
	if not from_file.has("bone"):
		d["bone"] = [_synth(0.06, 520, 200, 1, 0.08, 0.2, 2500), _synth(0.06, 430, 170, 1, 0.08, 0.2, 2500)]
	if not from_file.has("crit"):
		d["crit"] = [_mix([_synth(0.12, 900, 300, 1, 0.18, 0.0, 0), _synth(0.18, 120, 50, 0, 0.35, 0.25, 1500)])]
	if not from_file.has("kill"):
		d["kill"] = [_synth(0.1, 340, 90, 1, 0.1, 0.0, 0), _synth(0.1, 400, 100, 1, 0.1, 0.0, 0)]
	if not from_file.has("swing"):
		d["swing"] = [_synth(0.14, 1, 1, 0, 0.0, 0.2, 600)]
	if not from_file.has("arrow"):
		d["arrow"] = [_synth(0.07, 700, 200, 3, 0.07, 0.0, 0)]
	if not from_file.has("zap"):
		d["zap"] = [_synth(0.18, 1400, 120, 3, 0.14, 0.2, 3000)]
	if not from_file.has("hurt"):
		d["hurt"] = [_synth(0.25, 220, 60, 3, 0.3, 0.2, 300)]
	if not from_file.has("dead"):
		d["dead"] = [_synth(0.8, 300, 40, 3, 0.3, 0.0, 0)]
	if not from_file.has("xp"):
		var xs := []
		for s in 13:
			xs.append(_synth(0.06, 600 + s * 60, 900 + s * 60, 0, 0.1, 0.0, 0))
		d["xp"] = xs
	if not from_file.has("levelup"):
		var lv := PackedFloat32Array()
		for f in [523.0, 659.0, 784.0, 1047.0]:
			lv.append_array(_samples(0.2, f, f, 1, 0.12, 0.0, 0))
		d["levelup"] = [_wav(lv)]
	if not from_file.has("evolve"):
		var ev := PackedFloat32Array()
		for f in [392.0, 523.0, 659.0, 784.0, 1047.0, 1319.0]:
			ev.append_array(_samples(0.14, f, f * 1.02, 3, 0.12, 0.0, 0))
		ev.append_array(_samples(0.6, 1047.0, 1047.0, 1, 0.16, 0.12, 2000))
		d["evolve"] = [_wav(ev)]
	if not from_file.has("chest"):
		d["chest"] = [_mix([_synth(0.3, 1319, 1319, 0, 0.16, 0.0, 0), _synth(0.3, 1760, 1760, 0, 0.12, 0.0, 0)])]
	if not from_file.has("boss"):
		d["boss"] = [_mix([_synth(0.9, 90, 60, 3, 0.3, 0.1, 200), _synth(0.9, 135, 90, 1, 0.12, 0.0, 0)])]
	return d
## wave: 0 사인, 1 사각, 2 삼각, 3 톱니
func _samples(dur: float, f0: float, f1: float, wave: int, tone_vol: float, noise_vol: float, hp: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var lp := 0.0
	var a := clampf(hp / RATE * 6.0, 0.01, 0.95)
	for i in n:
		var t := float(i) / n
		var env := pow(0.001, t)
		var f := f0 * pow(maxf(f1, 1.0) / maxf(f0, 1.0), t)
		phase += f / RATE
		var ph := fmod(phase, 1.0)
		var w := 0.0
		match wave:
			0: w = sin(ph * TAU)
			1: w = 1.0 if ph < 0.5 else -1.0
			2: w = absf(ph * 4.0 - 2.0) - 1.0
			_: w = ph * 2.0 - 1.0
		var s := w * tone_vol * env
		if noise_vol > 0.0:
			var nz := randf() * 2.0 - 1.0
			lp += (nz - lp) * a
			s += (nz - lp if hp > 0.0 else nz) * noise_vol * env
		out[i] = s
	return out


func _synth(dur: float, f0: float, f1: float, wave: int, tone_vol: float, noise_vol: float, hp: float) -> AudioStreamWAV:
	return _wav(_samples(dur, f0, f1, wave, tone_vol, noise_vol, hp))


func _mix(list: Array) -> AudioStreamWAV:
	var n := 0
	for s in list:
		n = maxi(n, s.data.size() / 2)
	var acc := PackedFloat32Array()
	acc.resize(n)
	for s in list:
		var d: PackedByteArray = s.data
		for i in d.size() / 2:
			acc[i] += float(d.decode_s16(i * 2)) / 32767.0
	return _wav(acc)


func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w


func _gate(key: String, gap_ms: int) -> bool:
	if muted:
		return false
	var now := Time.get_ticks_msec()
	if now - int(last.get(key, -100000)) < gap_ms:
		return false
	last[key] = now
	return true


func _active_voices() -> int:
	var n := 0
	for p in players:
		if p.playing:
			n += 1
	return n
## low_priority: 보이스가 많이 차 있으면 건너뛴다(중요한 소리가 끊기지 않게).
func _play(key: String, vol_db: float = 0.0, pitch: float = 1.0, idx: int = -1, low_priority: bool = false) -> void:
	if not streams.has(key):
		return
	if low_priority and _active_voices() >= VOICES - 6:
		return
	var list: Array = streams[key]
	var vi := _pick_voice(low_priority)
	if vi < 0:
		return
	var p := players[vi]
	vprio[vi] = not low_priority
	p.stream = list[randi() % list.size()] if idx < 0 or idx >= list.size() else list[idx]
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.play()
## 쓸 목소리: 빈 것 → 낮은 소리가 쓰던 것(가장 오래된 차례) → 중요한 소리면 차례대로. 낮은 소리는 중요한 소리를 끊지 못한다(-1)
func _pick_voice(low: bool) -> int:
	for k in VOICES:
		var i := (voice + k) % VOICES
		if not players[i].playing:
			voice = (i + 1) % VOICES
			return i
	for k in VOICES:
		var i := (voice + k) % VOICES
		if not vprio[i]:
			voice = (i + 1) % VOICES
			return i
	if low:
		return -1
	var j := voice
	voice = (voice + 1) % VOICES
	return j


func hit(crit: bool, bone: bool) -> void:
	combo = mini(combo + 1, 15)
	combo_t = 0.6
	var up := combo * 0.012
	if crit:
		if _gate("crit", 60):
			_play("crit", -2.0, 1.0 + randf() * 0.06)
			_play("thump", -3.0, 0.95 + randf() * 0.1)
	elif _gate("hit", 35):
		_play("bone" if bone else "hit", -4.0, 0.9 + randf() * 0.25 + up, -1, true)
		if not bone:
			_play("thump", -9.0, 0.9 + randf() * 0.2, -1, true)
## 처치: 으깨지는 소리(4종 무작위). 0.25초 안에 5마리 이상이거나 정예면 큰 폭발음을 겹친다.
func kill(elite: bool = false) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - kill_t > 0.25:
		kill_n = 0
		kill_t = now
	kill_n += 1
	if elite or kill_n == 5:
		if _gate("kill_big", 500):
			_play("kill_big", -1.0 if elite else -2.0, 0.92 + randf() * 0.16)
	if _gate("kill", 45):
		_play("kill", -3.0, 0.9 + randf() * 0.22)


## 직업 기술을 쓸 때 겹치는 저음 타격 (기술 고유 소리와 함께)
func cast() -> void:
	if _gate("cast", 120):
		_play("cast", -3.0, 0.95 + randf() * 0.1)


func swing() -> void:
	if _gate("swing", 80):
		_play("swing", -6.0, 0.92 + randf() * 0.16)


func arrow() -> void:
	if _gate("arrow", 50):
		_play("arrow", -8.0, 0.9 + randf() * 0.2)


func zap() -> void:
	if _gate("zap", 100):
		_play("zap", -6.0, 0.94 + randf() * 0.12)


## 이름으로 재생(heavy, fire, ice, magic, holy, dark, roar, wind, snipe, slam, boom, explode).
## 같은 소리는 gap_ms 안에 다시 울리지 않는다. 높낮이를 조금씩 흔들어 반복감을 줄인다.
func play(key: String, vol_db: float = -4.0, gap_ms: int = 60) -> void:
	if _gate(key, gap_ms):
		_play(key, vol_db, 0.94 + randf() * 0.12)


## 기술마다 다른 소리: 파일 sfx_<key>(_N).wav(tools/make_sfx_skills.py)가 있으면 그것을, 없으면 alt(기존 공용 소리)를 쓴다.
## key 예: sk_bash(직업 기술), ult_meteor(궁극기), wt_sword(무기 기술), full_mana(자원 가득)
func skill(key: String, alt: String, vol_db: float = -4.0, gap_ms: int = 60) -> void:
	if _ensure(key, alt) and _gate(key, gap_ms):
		_play(key, vol_db, 0.95 + randf() * 0.1)


## 겹치는 소리 층(2026-12-13, tools/make_sfx_layers.py): 직업 시전음 cl_<직업>, 기합 vo_<직업>, 기술 타격 imp_<직업>,
## 기본 공격 ba_<종류>, 궁극기 덧소리 ul_<직업>. 파일이 없으면 조용히 건너뛴다. low면 목소리가 모자랄 때 빠진다
func layer(key: String, vol_db: float = -6.0, gap_ms: int = 60, low: bool = false, pitch: float = 1.0) -> void:
	if _ensure(key, "") and _gate(key, gap_ms):
		_play(key, vol_db, pitch * (0.94 + randf() * 0.12), -1, low)


## 몬스터 죽는 소리(2026-12-12): 종류마다 묶음(sfx_mdie_<묶음>)과 높낮이가 다르다(Data.MON_DIE). 파일이 없으면 처치음.
## 한꺼번에 많이 죽으면 간격(gap_ms)으로 거르고, 목소리가 모자라면 낮은 우선순위라 빠진다
func mdie(fam: String, pitch: float, vol_db: float = -6.0, gap_ms: int = 70) -> void:
	var key := "mdie_" + fam
	if _ensure(key, "kill") and _gate("mdie" if gap_ms > 0 else key, gap_ms):
		_play(key, vol_db, pitch * (0.95 + randf() * 0.1), -1, gap_ms > 0)


## 궁극기 고유 소리 (skill과 같은 규칙)
func ult_skill(key: String, alt: String) -> void:
	ult(key if _ensure(key, alt) else alt)


func _ensure(key: String, alt: String) -> bool:
	if not streams.has(key):
		var list := _load_files("sfx_" + key)
		streams[key] = list if not list.is_empty() else streams.get(alt, [])
	return not (streams[key] as Array).is_empty()


## 궁극기: 낮은 쿵 소리 + 고유 소리, 배경음악을 잠깐 줄인다.
func ult(key: String) -> void:
	if muted:
		return
	_play("ult", 0.0)
	if key != "":
		_play(key, 0.0)
	duck_bgm(2.0)


func duck_bgm(hold: float) -> void:
	var bus := AudioServer.get_bus_index("BGM")
	if bus < 0 or AudioServer.get_bus_effect_count(bus) < 2:
		return
	var amp := AudioServer.get_bus_effect(bus, 1) as AudioEffectAmplify
	if amp == null:
		return
	var t := create_tween()
	t.tween_property(amp, "volume_db", DUCK_DB, 0.08)
	t.tween_interval(hold)
	t.tween_property(amp, "volume_db", 0.0, 0.8)


func xp(step: int) -> void:
	if not _gate("xp", 40):
		return
	if from_file.has("xp") and streams["xp"].size() < 8:
		_play("xp", -9.0, minf(1.0 + step * 0.05, 1.8), -1, true)
	else:
		_play("xp", -9.0, 1.0, mini(step, 12), true)
func level_up() -> void:
	_play("levelup", -4.0)


func hurt() -> void:
	if _gate("hurt", 100):
		_play("hurt", -2.0)


func dead() -> void:
	_play("dead", -2.0)


func evolve() -> void:
	_play("evolve", -2.0)


func chest() -> void:
	_play("chest", -4.0)


func boss() -> void:
	if _gate("boss", 300):
		_play("boss", -2.0)
