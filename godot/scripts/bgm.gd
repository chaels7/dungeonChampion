class_name Bgm
extends Node
## 배경음악. res://assets/audio/bgm_<이름>.ogg|mp3|wav 를 읽어 루프 재생하고, 곡이 바뀌면 크로스페이드한다.
## 이름: title, dungeon, boss (보스별로 bgm_boss_0/1/2 가 있으면 그것을 우선 사용). 파일이 없으면 조용히 넘어간다.
const AUDIO_DIR := "res://assets/audio/"
const EXTS := ["ogg", "mp3", "wav"]
const FADE := 1.6
const SILENT_DB := -60.0
const LOW_HP_RATIO := 0.25
const FILTER_OPEN := 20500.0
const FILTER_LOW := 900.0
## 곡 끝의 페이드아웃 구간(초). 이만큼 남으면 같은 곡을 처음부터 크로스페이드로 다시 튼다.
const TAIL := 4.5
var tracks := {}
var a: AudioStreamPlayer
var b: AudioStreamPlayer
var cur: AudioStreamPlayer
var cur_name := ""
var base_db := -6.0
var tween: Tween
var low_hp := false
## 메뉴 곡은 바뀌었다 돌아와도 멈췄던 자리부터 이어서 튼다(화면을 옮길 때마다 처음부터 나오던 문제)
const RESUME := ["title", "shop"]
var pos_mem := {}
## 짧은 곡(클리어, 게임 오버): jingle_<이름> 을 한 번 틀고 그동안 지금 곡을 DUCK_DB 만큼 낮춘다
const DUCK_DB := -18.0
const DUCK_SEC := 0.4
const JINGLE_GAIN_DB := 2.0
var jp: AudioStreamPlayer
var jtween: Tween
func _ready() -> void:
	Sfx.setup_buses()
	a = _make_player()
	b = _make_player()
	jp = _make_player()
func _process(_delta: float) -> void:
	if cur == null or not cur.playing or cur.stream == null or cur_name == "":
		return
	var length := cur.stream.get_length()
	if length > TAIL * 4.0 and cur.get_playback_position() > length - TAIL:
		_switch(cur.stream)
## 이름에 해당하는 곡을 재생한다. 같은 곡이면 그대로 둔다. "" 이면 페이드아웃만 한다.
func play(name: String) -> void:
	if name != "":
		_stop_jingle()
	if name == cur_name:
		return
	if cur != null and cur.playing and RESUME.has(cur_name):
		pos_mem[cur_name] = cur.get_playback_position()
	cur_name = name
	if name == "":
		_switch(null)
		return
	var s := _track(name)
	if s == null:
		return
	var from: float = float(pos_mem.get(name, 0.0)) if RESUME.has(name) else 0.0
	if from > s.get_length() - TAIL * 2.0:
		from = 0.0
	_switch(s, from)
## s로 크로스페이드한다. null이면 페이드아웃만 한다.
func _switch(s: AudioStream, from: float = 0.0) -> void:
	var next: AudioStreamPlayer = null
	if s != null:
		next = b if cur == a else a
		next.stream = s
		next.volume_db = SILENT_DB
		next.play(from)
	if tween:
		tween.kill()
	if next == null and (cur == null or not cur.playing):
		return
	tween = create_tween().set_parallel(true)
	if cur != null and cur.playing:
		var old := cur
		tween.tween_property(old, "volume_db", SILENT_DB, FADE)
		tween.chain().tween_callback(old.stop)
	if next != null:
		tween.tween_property(next, "volume_db", base_db, FADE)
	if next != null:
		cur = next
## 짧은 곡을 한 번 튼다. 지금 곡은 낮춰서 깔아 두고, 짧은 곡이 끝나면 마저 페이드아웃한다.
## 파일이 없으면 false (부르는 쪽이 예전처럼 play("") 한다).
func jingle(name: String) -> bool:
	var key := "jingle_" + name
	if not tracks.has(key):
		var s := _load(key)
		if s is AudioStreamOggVorbis or s is AudioStreamMP3:
			s.loop = false
		elif s is AudioStreamWAV:
			s.loop_mode = AudioStreamWAV.LOOP_DISABLED
		tracks[key] = s
	var st: AudioStream = tracks[key]
	if st == null:
		return false
	if jtween:
		jtween.kill()
	jp.stream = st
	jp.volume_db = base_db + JINGLE_GAIN_DB
	jp.play()
	if tween:
		tween.kill()
	if cur != null and cur.playing:
		tween = create_tween()
		tween.tween_property(cur, "volume_db", base_db + DUCK_DB, DUCK_SEC)
		tween.tween_interval(maxf(st.get_length() - DUCK_SEC - FADE, 0.0))
		tween.tween_property(cur, "volume_db", SILENT_DB, FADE)
		tween.tween_callback(cur.stop)
	cur_name = ""
	return true
func _stop_jingle() -> void:
	if jp == null or not jp.playing:
		return
	if jtween:
		jtween.kill()
	jtween = create_tween()
	jtween.tween_property(jp, "volume_db", SILENT_DB, 0.5)
	jtween.tween_callback(jp.stop)
## 체력이 낮을 때 BGM을 먹먹하게 만든다.
func set_low_hp(on: bool) -> void:
	if on == low_hp:
		return
	low_hp = on
	var bus := AudioServer.get_bus_index("BGM")
	if bus < 0 or AudioServer.get_bus_effect_count(bus) == 0:
		return
	var fx := AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter
	if fx == null:
		return
	var t := create_tween()
	t.tween_property(fx, "cutoff_hz", FILTER_LOW if on else FILTER_OPEN, 0.6)
func _make_player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = "BGM"
	p.volume_db = SILENT_DB
	add_child(p)
	return p
## 보스별 곡(boss_0 ...)이 없으면 boss 로 대체한다.
func _track(name: String) -> AudioStream:
	if tracks.has(name):
		return tracks[name]
	var s := _load("bgm_" + name)
	if s == null and name.begins_with("boss_"):
		s = _track("boss")
	tracks[name] = s
	return s
func _load(base: String) -> AudioStream:
	for ext in EXTS:
		for suffix in ["", ".import", ".remap"]:
			var path: String = AUDIO_DIR + base + "." + ext
			if FileAccess.file_exists(path + suffix):
				var s = load(path)
				if s is AudioStream:
					_set_loop(s)
					return s
	return null
func _set_loop(s: AudioStream) -> void:
	if s is AudioStreamOggVorbis or s is AudioStreamMP3:
		s.loop = true
	elif s is AudioStreamWAV:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
