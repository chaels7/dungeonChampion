class_name Ui
extends CanvasLayer
## HUD, 타이틀, 레벨업 카드, 게임오버, 가상 조이스틱

class JoyDraw:
	extends Control
	var active := false
	var base := Vector2.ZERO
	var knob := Vector2.ZERO
	var tex: Texture2D
	var r_base := Rect2()
	var r_knob := Rect2()
	func _draw() -> void:
		if not active:
			return
		if tex == null or r_base.size == Vector2.ZERO:
			draw_arc(base, 60.0, 0.0, TAU, 40, Color(0.91, 0.88, 0.78, 0.4), 3.0)
			draw_circle(base + knob, 26.0, Color(0.91, 0.88, 0.78, 0.5))
			return
		draw_texture_rect_region(tex, Rect2(base - Vector2(66, 66), Vector2(132, 132)), r_base, Color(1, 1, 1, 0.75))
		draw_texture_rect_region(tex, Rect2(base + knob - Vector2(30, 30), Vector2(60, 60)), r_knob, Color(1, 1, 1, 0.9))


## 기술 버튼의 쿨타임 표시: 쿨타임 중에는 어둡게 덮고 테두리를 시계 방향으로 채운다
class SkillRing:
	extends Control
	var remain := 0.0
	var col := Color.WHITE
	var pulse := 0.0
	func _draw() -> void:
		var c := size / 2.0
		var r := size.x / 2.0 - 3.0
		if remain > 0.0:
			draw_circle(c, r, Color(0.0, 0.0, 0.0, 0.55))
			draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - remain), 40, col, 5.0)
		else:
			draw_arc(c, r, 0.0, TAU, 40, Color(col.r, col.g, col.b, 0.55 + 0.45 * pulse), 4.0)


var atlas: AtlasData
var hud: Control
var xp_bar: XpFlask
var lvl_flash: ColorRect
var lvl_flash_ms := -10000
var hp_bar: HpBar
var hp_label: Label
var hp_ms := 0
var lvl_label: Label
var time_label: Label
var kills_label: Label
var dbg_label: Label
var overlay: Control
var fade_rect: ColorRect
var hurt_rect: ColorRect   # 피격 붉은 가장자리(main.hurt_fx)
var low_layer: CanvasLayer  # 저체력 화면 전체 효과(게임 화면만, HUD 아래)
var low_rect: ColorRect
var banner: Label
var banner_sub: Label
var cur_bg: Control   # 지금 메뉴 배경(MenuBg)
var joy := JoyDraw.new()
var pick_cb: Callable
var choice_count := 0
var loadout: RichTextLabel
var toast_label: Label
var toast_tween: Tween
var boss_box: Control
var boss_fill: ColorRect
var boss_name: Label
var loadout_cache := ""
var eq_slots: Array = []  # {panel, style, icon, label}
## HUD 일시정지 버튼을 누르면 호출된다
var on_pause := Callable()
## 판 중 장비·아이템 보기 버튼 (누르면 일시정지)
var on_bag := Callable()
## 강화 버튼(판 중 강화 점수)
var on_stat := Callable()
var stat_btn: Button
var stat_n := -1
## 강화 안내 말풍선(처음 하는 사람에게 강화 버튼을 누르라고 알려 준다)
var stat_hint: Label
## 연속 처치 콤보와 지금 사건(fun.gd). 왼쪽 위 자원 막대 아래
var combo_lbl: Label
var evt_lbl: Label
var combo_shown := 0
var combo_kick := 0.0
var banner_node: Control
var bag_btn: Button
var hud_hidden := false
var pause_btn: Button
## 궁극기 버튼 (오른쪽 아래). 누르면 on_ult 호출
var on_ult := Callable()
var ult_btn: Button
var ult_fill: ColorRect
var ult_label: Label
var ult_style: StyleBoxFlat
const ULT_SIZE := 112.0
const HP_W := 210.0
var cg_box: Control
var cg_fill: ColorRect
var cg_label: Label
var cg_icon: TextureRect
var cg_tfill: NinePatchRect
var cg_frame: NinePatchRect
var ult_icon: TextureRect
var ult_frame: TextureRect
var ult_id := ""
var ult_cnt: Label
## 기술 자원 바 (투기, 마나, 영혼)
var rs_box: Control
var rs_fill: ColorRect
var rs_back: ColorRect
var rs_label: Label
## 판 목표 (보스까지 처치 n/N)
var obj_box: Control
var obj_fill: ColorRect
var obj_label: Label
## 직업 기술 버튼 3개 (궁극기 버튼 왼쪽 위 부채꼴). 누르면 on_skill(k)
var on_skill := Callable()
var sk_btns: Array = []  # {btn, icon, ring, cd, col}
var sk_ids := ""
const SK_SIZE := 84.0
## 궁극기 버튼 중심에서 본 기술 버튼 중심
const SK_OFF: Array[Vector2] = [Vector2(-130, 8), Vector2(-98, -94), Vector2(6, -130)]


## 경험치 물약병 (오른쪽 위 레벨 자리). 경험치만큼 물약이 차오르고(물결, 거품), 가득 차면 번쩍이며 레벨 숫자가 커졌다 돌아온다
## 체력바 (2026-12-09 "체력이 잘 안 보인다"): 하트, 체력에 따라 초록→노랑→빨강, 방금 잃은 체력은 밝은 띠로 남았다가 줄어든다,
## 10% 눈금, 위쪽 광택, 두꺼운 테두리. 35% 아래면 깜빡이고 하트가 뛴다.
class HpBar extends Control:
	var ratio := 1.0
	var trail := 1.0      # 방금 잃은 체력 띠 (천천히 ratio로 내려온다)
	var trail_hold := 0.0
	var heal_t := 0.0     # 회복하면 잠깐 초록빛
	var pulse := 0.0
	const HEART := 30.0

	static func hp_color(r: float) -> Color:
		if r > 0.6:
			return Color(0.32, 0.86, 0.36).lerp(Color(0.95, 0.85, 0.25), clampf((0.85 - r) / 0.25, 0.0, 1.0))
		if r > 0.3:
			return Color(0.95, 0.85, 0.25).lerp(Color(1.0, 0.5, 0.18), (0.6 - r) / 0.3)
		return Color(1.0, 0.5, 0.18).lerp(Color(0.95, 0.12, 0.12), clampf((0.3 - r) / 0.2, 0.0, 1.0))

	func set_hp(r: float, dt: float) -> void:
		if r < ratio - 0.0001:
			trail = maxf(trail, ratio)
			trail_hold = 0.45
		elif r > ratio + 0.0001:
			heal_t = 0.4
		ratio = r
		if trail_hold > 0.0:
			trail_hold -= dt
		else:
			trail = maxf(ratio, trail - dt * 0.6)
		heal_t = maxf(0.0, heal_t - dt)
		pulse += dt
		queue_redraw()

	func _draw() -> void:
		var hx := HEART + 4.0
		var w := size.x - hx
		var h := size.y
		var bx := hx
		# 테두리(검정 + 금빛 안선)와 바탕
		draw_rect(Rect2(bx - 3, -3, w + 6, h + 6), Color(0.02, 0.01, 0.03, 0.95))
		draw_rect(Rect2(bx - 1, -1, w + 2, h + 2), Color(0.85, 0.7, 0.4), false, 2.0)
		draw_rect(Rect2(bx, 0, w, h), Color(0.16, 0.05, 0.07))
		var low := ratio < 0.35 and ratio > 0.0
		var col := hp_color(ratio)
		if low:
			var bl := 0.5 + 0.5 * sin(pulse * (8.0 + 10.0 * (1.0 - ratio / 0.35)))
			col = col.lerp(Color(1.0, 0.85, 0.8), bl * 0.6)
		if heal_t > 0.0:
			col = col.lerp(Color(0.6, 1.0, 0.6), heal_t / 0.4 * 0.6)
		# 잃은 체력 띠
		if trail > ratio:
			draw_rect(Rect2(bx + w * ratio, 0, w * (trail - ratio), h), Color(1.0, 0.95, 0.75, 0.9))
		draw_rect(Rect2(bx, 0, w * ratio, h), col)
		# 광택(위)과 그늘(아래)
		draw_rect(Rect2(bx, 1, w * ratio, h * 0.3), Color(1, 1, 1, 0.28))
		draw_rect(Rect2(bx, h * 0.75, w * ratio, h * 0.25), Color(0, 0, 0, 0.22))
		# 10% 눈금
		for k in range(1, 10):
			var x := bx + w * k / 10.0
			draw_line(Vector2(x, h * (0.55 if k != 5 else 0.3)), Vector2(x, h), Color(0, 0, 0, 0.45), 1.5)
		# 하트 (낮을수록 크게 뛴다)
		var beat := 1.0
		if low:
			var ph := fmod(pulse * lerpf(1.0, 2.0, 1.0 - ratio / 0.35), 1.0)
			beat = 1.0 + 0.22 * exp(-ph * 8.0)
		var c := Vector2(HEART / 2.0, h / 2.0)
		var s := HEART * 0.5 * beat
		var pts := PackedVector2Array()
		for i in 24:
			var t := float(i) / 24.0 * TAU
			var x := 16.0 * pow(sin(t), 3)
			var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
			pts.append(c + Vector2(x, y) * s / 17.0)
		var outline := PackedVector2Array()
		for p in pts:
			outline.append(c + (p - c) * 1.18)
		draw_colored_polygon(outline, Color(0.02, 0.01, 0.03))
		draw_colored_polygon(pts, Color(0.95, 0.15, 0.2) if ratio > 0.0 else Color(0.3, 0.3, 0.3))
		draw_circle(c + Vector2(-s * 0.35, -s * 0.3), s * 0.18, Color(1, 1, 1, 0.6))


class XpFlask extends Control:
	const SZ := 74.0
	var font: Font
	var target := 0.0
	var shown := 0.0
	var level := 1
	var flash := 0.0
	var pop := 0.0
	var t := 0.0
	var bubbles: Array = []   # [x, y, r, speed]
	var on_level := Callable()   # 레벨이 오를 때(화면 번쩍)
	var atl: AtlasData        # 정식 그림 xp_flask_0..7, xp_flask_lvup_0..3 (docs/atlas/51)이 있으면 그것을 쓴다

	func set_xp(r: float, lv: int) -> void:
		if lv != level:
			if lv > level:
				flash = 1.0
				pop = 1.0
				if on_level.is_valid() and level > 0:
					on_level.call()
				shown = 1.0   # 꽉 찬 모습에서 번쩍인 뒤 비운다
			level = lv
		target = r

	func _process(delta: float) -> void:
		t += delta
		if flash > 0.55:
			pass   # 번쩍이는 동안은 가득 찬 채로
		elif target < shown and flash > 0.0:
			shown = lerpf(shown, 0.0, minf(1.0, delta * 12.0))
		else:
			shown = target if target < shown else lerpf(shown, target, minf(1.0, delta * 8.0))
		flash = maxf(0.0, flash - delta * 1.4)
		pop = maxf(0.0, pop - delta * 2.2)
		if randf() < delta * (2.0 + 6.0 * shown) and shown > 0.05:
			bubbles.append([randf_range(-0.55, 0.55), 1.0, randf_range(1.2, 2.6), randf_range(0.35, 0.7)])
		for bb in bubbles:
			bb[1] -= delta * bb[3]
		bubbles = bubbles.filter(func(bb): return bb[1] > 1.0 - shown + 0.04)
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(SZ * 0.5, SZ * 0.6)    # 둥근 몸통 중심
		var rad := SZ * 0.36
		var neck := Rect2(c.x - 8.0, 2.0, 16.0, c.y - rad + 4.0)
		var sc := 1.0 + 0.18 * sin(pop * PI)
		draw_set_transform(c, 0.0, Vector2(sc, sc))
		var o := -c
		if atl != null and atl.has_frame("xp_flask_0"):
			var fid := "xp_flask_%d" % clampi(int(round(shown * 7.0)), 0, 7)
			if flash > 0.0 and atl.has_frame("xp_flask_lvup_0"):
				var nl := 8 if atl.has_frame("xp_flask_lvup_7") else 4
				fid = "xp_flask_lvup_%d" % clampi(int((1.0 - flash) * nl), 0, nl - 1)
			# 배율은 빈 병(0번) 키에 맞춰 고정: 빛줄기가 있는 프레임도 병 크기가 같다
			var base := atl.region("xp_flask_0")
			var k := (SZ - 2.0) / maxf(1.0, base.size.y)
			var rg := atl.region(fid)
			draw_texture_rect_region(atl.texture, Rect2(Vector2(SZ * 0.5, SZ * 0.5) - c - rg.size * k * 0.5, rg.size * k), rg)
			_draw_text(rad)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		# 빛 (가득 찰수록, 번쩍일 때 크게)
		var gl := 0.15 + 0.25 * shown + 0.6 * flash
		draw_circle(Vector2.ZERO, rad + 7.0 + 6.0 * flash, Color(0.4, 1.0, 0.55, gl * 0.35))
		# 병 뒤판(유리 안쪽)
		draw_rect(Rect2(neck.position + o, neck.size), Color(0.1, 0.09, 0.14, 0.85))
		draw_circle(Vector2.ZERO, rad, Color(0.08, 0.07, 0.12, 0.9))
		# 물약: 원 안에서 수면 아래만 칠한다 (가로줄로 채워 물결 수면)
		if shown > 0.005:
			var top := rad - 2.0 * rad * shown
			var y := -rad
			var liq := Color(0.2, 0.85, 0.4)
			var liq2 := Color(0.55, 1.0, 0.6)
			while y < rad:
				var hw := sqrt(maxf(0.0, rad * rad - y * y)) - 1.5
				if hw > 0.0:
					var x0 := -hw
					var x1 := hw
					# 수면 물결: 왼쪽 끝과 오른쪽 끝의 높이가 다르게 흔들린다
					var wave := 2.0 * sin(t * 3.0 + y * 0.2)
					if y >= top + wave:
						var k := clampf((y - top) / maxf(1.0, rad * 2.0 * shown), 0.0, 1.0)
						draw_line(Vector2(x0, y), Vector2(x1, y), liq2.lerp(liq.darkened(0.35), k), 2.0)
					elif y >= top - 2.5:
						# 수면 반짝 띠
						var s0 := x0 + (x1 - x0) * (0.5 + 0.5 * sin(t * 2.0))
						draw_line(Vector2(x0, y + 2.0), Vector2(x1, y + 2.0), Color(0.75, 1.0, 0.75, 0.8), 1.5)
						draw_line(Vector2(s0 - 4.0, y + 2.0), Vector2(s0 + 4.0, y + 2.0), Color(1, 1, 1, 0.9), 1.5)
				y += 2.0
			for bb in bubbles:
				var by: float = -rad + 2.0 * rad * float(bb[1])
				draw_arc(Vector2(float(bb[0]) * rad, by), float(bb[2]), 0.0, TAU, 10, Color(0.9, 1.0, 0.9, 0.75), 1.0)
		# 유리 테두리, 목, 코르크
		draw_arc(Vector2.ZERO, rad, 0.0, TAU, 40, Color(0.82, 0.88, 0.95, 0.9), 2.5)
		draw_rect(Rect2(neck.position + o, neck.size), Color(0.82, 0.88, 0.95, 0.9), false, 2.0)
		draw_rect(Rect2(neck.position + o + Vector2(-2.0, -1.0), Vector2(neck.size.x + 4.0, 6.0)), Color(0.55, 0.36, 0.18))
		# 유리 반사
		draw_arc(Vector2(-rad * 0.35, -rad * 0.35), rad * 0.45, PI * 1.05, PI * 1.45, 8, Color(1, 1, 1, 0.55), 2.0)
		# 번쩍
		if flash > 0.0:
			draw_circle(Vector2.ZERO, rad + 2.0, Color(1.0, 1.0, 0.8, flash * 0.85))
			for i in 8:
				var ang := TAU * i / 8.0 + t * 1.5
				draw_line(Vector2.from_angle(ang) * (rad + 4.0), Vector2.from_angle(ang) * (rad + 10.0 + 14.0 * flash), Color(1.0, 0.95, 0.5, flash), 2.0)
		_draw_text(rad)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_text(rad: float) -> void:
		# 레벨 숫자
		if font == null:
			font = get_theme_font("font", "Label")
		if font != null:
			var txt := str(level)
			var fsz := 20 if level < 100 else 16
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
			var p := Vector2(-tw * 0.5, 13.0)
			draw_string_outline(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, 5, Color(0.04, 0.1, 0.05))
			draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1.0, 0.97, 0.8))
			var lv := "Lv"
			var lvw := font.get_string_size(lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			draw_string_outline(font, Vector2(-lvw * 0.5, -9.0), lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, Color(0.04, 0.1, 0.05))
			draw_string(font, Vector2(-lvw * 0.5, -9.0), lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.85, 1.0, 0.85))
			if flash > 0.3:
				var up := "LEVEL UP!"
				var uw := font.get_string_size(up, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
				var up_p := Vector2(-uw * 0.5, rad + 16.0 - 8.0 * (1.0 - flash))
				draw_string_outline(font, up_p, up, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0.2, 0.1, 0.0))
				draw_string(font, up_p, up, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.9, 0.35, minf(1.0, flash * 1.5)))


func setup(a: AtlasData) -> void:
	atlas = a
	if a.has_frame("ui_joy_base") and a.has_frame("ui_joy_knob_0"):
		joy.tex = a.texture
		joy.r_base = a.region("ui_joy_base")
		joy.r_knob = a.region("ui_joy_knob_0")
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)

	hp_bar = HpBar.new()
	hp_bar.position = Vector2(10, 14)
	hp_bar.size = Vector2(HP_W + HpBar.HEART + 4.0, 30)
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hp_bar)
	hp_label = _label("", 14, hp_bar)
	hp_label.position = Vector2(HpBar.HEART + 4.0, -2)
	hp_label.size = Vector2(HP_W, 34)
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.add_theme_color_override("font_color", Color.WHITE)
	hp_label.add_theme_constant_override("outline_size", 6)

	lvl_label = _label("Lv 1", 15, hud)   # 예전 글자 레벨(숨김, 물약병이 대신한다)
	lvl_label.visible = false
	xp_bar = XpFlask.new()
	xp_bar.atl = a
	# 레벨 업 때 화면 전체가 금빛-흰빛으로 번쩍인다(HUD 아래, 게임 화면 위)
	lvl_flash = ColorRect.new()
	lvl_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	lvl_flash.color = Color(1.0, 0.95, 0.7, 0.0)
	lvl_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(lvl_flash)
	hud.move_child(lvl_flash, 0)
	xp_bar.on_level = func():
		# 연달아 오를 때 너무 자주 번쩍이지 않게 1초에 한 번
		var now := Time.get_ticks_msec()
		if now - lvl_flash_ms < 1000:
			return
		lvl_flash_ms = now
		var tw := lvl_flash.create_tween()
		lvl_flash.color.a = 0.5
		tw.tween_property(lvl_flash, "color:a", 0.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	xp_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	xp_bar.offset_left = -12.0 - XpFlask.SZ
	xp_bar.offset_right = -12.0
	xp_bar.offset_top = 6.0
	xp_bar.offset_bottom = 6.0 + XpFlask.SZ
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(xp_bar)
	kills_label = _label("☠ 0", 15, hud)
	kills_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	kills_label.offset_left = -330.0
	kills_label.offset_right = -88.0
	kills_label.offset_top = 14.0
	kills_label.offset_bottom = 42.0
	kills_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_label = _label("00:00", 20, hud)
	time_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	time_label.offset_left = -90.0
	time_label.offset_right = 90.0
	time_label.offset_top = 12.0
	time_label.offset_bottom = 46.0
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_font_size_override("font_size", fs(14))
	time_label.modulate = Color(1, 1, 1, 0.6)
	time_label.offset_top = 8.0
	time_label.offset_bottom = 30.0
	obj_box = Control.new()
	obj_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	obj_box.offset_left = -170.0
	obj_box.offset_right = 170.0
	obj_box.offset_top = 32.0
	obj_box.offset_bottom = 56.0
	obj_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(obj_box)
	var obg := ColorRect.new()
	obg.color = Color(0.08, 0.06, 0.12, 0.8)
	obg.size = Vector2(340, 24)
	obg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obj_box.add_child(obg)
	obj_fill = ColorRect.new()
	obj_fill.color = Color(0.85, 0.3, 0.25, 0.85)
	obj_fill.size = Vector2(0, 24)
	obj_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obj_box.add_child(obj_fill)
	obj_label = _label("", 13, obj_box)
	obj_label.size = Vector2(340, 24)
	obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	obj_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dbg_label = _label("", 11, hud)
	dbg_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	dbg_label.offset_left = 8.0
	dbg_label.offset_right = 608.0
	dbg_label.offset_top = -22.0
	dbg_label.offset_bottom = -4.0
	dbg_label.modulate = Color(1, 1, 1, 0.55)
	loadout = RichTextLabel.new()
	loadout.bbcode_enabled = true
	loadout.fit_content = true
	loadout.scroll_active = false
	loadout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loadout.position = Vector2(12, 92)
	# 판 중 왼쪽 무기·기술 글자 목록은 숨긴다(사용자 요청). 장비·아이템 창에서 본다
	loadout.visible = false
	# 직업 고유 게이지 (체력바 아래)
	cg_box = Control.new()
	cg_box.position = Vector2(12 + HpBar.HEART + 4.0, 52)
	cg_box.size = Vector2(HP_W, 18)
	cg_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cg_box.visible = false
	hud.add_child(cg_box)
	var cgb := ColorRect.new()
	cgb.color = Color(0.08, 0.06, 0.12, 0.85)
	cgb.size = Vector2(HP_W, 18)
	cgb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cg_box.add_child(cgb)
	cg_fill = ColorRect.new()
	cg_fill.size = Vector2(0, 18)
	cg_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cg_box.add_child(cg_fill)
	cg_label = _label("", 11, cg_box)
	cg_label.size = Vector2(HP_W, 18)
	cg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# 정식 게이지 그림(ui_gauge_fill_*, ui_gauge_frame)이 있으면 set_class_gauge에서 켠다
	cg_tfill = NinePatchRect.new()
	cg_tfill.size = Vector2(0, 18)
	cg_tfill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cg_tfill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cg_tfill.visible = false
	cg_box.add_child(cg_tfill)
	cg_box.move_child(cg_tfill, cg_label.get_index())
	cg_frame = NinePatchRect.new()
	cg_frame.position = Vector2(-3, -3)
	cg_frame.size = Vector2(HP_W + 6.0, 24)
	cg_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cg_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cg_frame.visible = false
	if atlas.has_frame("ui_gauge_frame"):
		cg_frame.texture = _atlas_tex("ui_gauge_frame")
		cg_frame.patch_margin_left = 6
		cg_frame.patch_margin_right = 6
		cg_frame.patch_margin_top = 5
		cg_frame.patch_margin_bottom = 5
		cg_frame.draw_center = false
		cg_frame.visible = true
	cg_box.add_child(cg_frame)
	rs_box = Control.new()
	rs_box.position = Vector2(12 + HpBar.HEART + 4.0, 73)
	rs_box.size = Vector2(HP_W, 15)
	rs_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rs_box.visible = false
	hud.add_child(rs_box)
	var rsb := ColorRect.new()
	rs_back = rsb
	rsb.color = Color(0.06, 0.05, 0.1, 0.85)
	rsb.size = Vector2(HP_W, 15)
	rsb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rs_box.add_child(rsb)
	rs_fill = ColorRect.new()
	rs_fill.size = Vector2(0, 15)
	rs_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rs_box.add_child(rs_fill)
	rs_label = _label("", 11, rs_box)
	rs_label.size = Vector2(HP_W, 15)
	rs_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rs_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cg_box.move_child(cg_frame, cg_label.get_index())
	cg_icon = TextureRect.new()
	cg_icon.position = Vector2(HP_W + 4.0, -3.0)
	cg_icon.size = Vector2(24, 24)
	cg_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cg_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cg_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cg_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cg_box.add_child(cg_icon)
	loadout.size = Vector2(260, 10)
	loadout.add_theme_font_size_override("normal_font_size", 16)
	loadout.add_theme_font_size_override("bold_font_size", 16)
	loadout.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.11))
	loadout.add_theme_constant_override("outline_size", 4)
	hud.add_child(loadout)

	pause_btn = Button.new()
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.offset_left = -66.0
	pause_btn.offset_right = -12.0
	pause_btn.offset_top = 84.0
	pause_btn.offset_bottom = 138.0
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	if atlas.has_frame("ui_btn_pause_0"):
		pause_btn.icon = _atlas_tex("ui_btn_pause_0")
		pause_btn.expand_icon = true
		pause_btn.flat = true
	else:
		pause_btn.text = "II"
	pause_btn.pressed.connect(func():
		if on_pause.is_valid():
			on_pause.call())
	hud.add_child(pause_btn)

	ult_btn = Button.new()
	ult_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ult_btn.offset_left = -ULT_SIZE - 18.0
	ult_btn.offset_right = -18.0
	ult_btn.offset_top = -ULT_SIZE - 18.0
	ult_btn.offset_bottom = -18.0
	ult_btn.focus_mode = Control.FOCUS_NONE
	ult_btn.clip_contents = true
	ult_style = StyleBoxFlat.new()
	ult_style.bg_color = Color(0.1, 0.08, 0.16, 0.8)
	ult_style.set_border_width_all(4)
	ult_style.border_color = Color(0.35, 0.32, 0.45)
	ult_style.set_corner_radius_all(int(ULT_SIZE / 2.0))
	for st in ["normal", "hover", "pressed", "disabled"]:
		ult_btn.add_theme_stylebox_override(st, ult_style)
	ult_fill = ColorRect.new()
	ult_fill.color = Color(1.0, 0.6, 0.2, 0.45)
	ult_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ult_fill.position = Vector2(0, ULT_SIZE)
	ult_fill.size = Vector2(ULT_SIZE, 0)
	ult_btn.add_child(ult_fill)
	# 정식 UI(ui_ult_*)가 있으면 set_ult에서 아이콘과 테두리 그림을 채운다
	ult_icon = TextureRect.new()
	ult_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	ult_icon.offset_left = 22.0
	ult_icon.offset_top = 18.0
	ult_icon.offset_right = -22.0
	ult_icon.offset_bottom = -26.0
	ult_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ult_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ult_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ult_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ult_btn.add_child(ult_icon)
	ult_frame = TextureRect.new()
	ult_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	ult_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ult_frame.stretch_mode = TextureRect.STRETCH_SCALE
	ult_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ult_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ult_btn.add_child(ult_frame)
	ult_label = _label("", 15, ult_btn)
	ult_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	ult_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ult_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ult_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ult_cnt = _label("", 17, ult_btn)
	ult_cnt.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ult_cnt.offset_top = 2.0
	ult_cnt.offset_bottom = 26.0
	ult_cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ult_cnt.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	ult_cnt.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	ult_cnt.add_theme_constant_override("outline_size", 5)
	ult_btn.pressed.connect(func():
		if on_ult.is_valid():
			on_ult.call())
	hud.add_child(ult_btn)

	var eq_row := HBoxContainer.new()
	eq_row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	eq_row.offset_left = 12.0
	eq_row.offset_top = -80.0
	eq_row.offset_bottom = -32.0
	eq_row.add_theme_constant_override("separation", 6)
	eq_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 판 중에는 장비 칸을 늘어놓지 않는다(사용자 요청). 아이콘 갱신용으로만 남기고 숨긴다
	eq_row.visible = false
	hud.add_child(eq_row)
	bag_btn = Button.new()
	bag_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bag_btn.offset_left = -66.0
	bag_btn.offset_right = -12.0
	bag_btn.offset_top = 144.0
	bag_btn.offset_bottom = 198.0
	bag_btn.focus_mode = Control.FOCUS_NONE
	bag_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	bag_btn.icon = _atlas_tex("icon_chest")
	bag_btn.expand_icon = true
	bag_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag_btn.tooltip_text = TranslationServer.translate("장비 · 아이템")
	bag_btn.pressed.connect(func():
		if on_bag.is_valid():
			on_bag.call())
	hud.add_child(bag_btn)
	style_btn(bag_btn, "normal")
	# 강화 버튼: 남은 강화 점수를 보여 주고, 누르면 강화 창(기본 공격·기술·궁극기)
	stat_btn = Button.new()
	stat_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	stat_btn.offset_left = -66.0
	stat_btn.offset_right = -12.0
	stat_btn.offset_top = 204.0
	stat_btn.offset_bottom = 258.0
	# 글자(언어)에 따라 버튼이 넓어지면 왼쪽으로 늘어난다(예전엔 오른쪽으로 늘어 화면 밖으로 8px 나갔다)
	stat_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	stat_btn.focus_mode = Control.FOCUS_NONE
	stat_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	stat_btn.add_theme_font_size_override("font_size", fs(14))
	stat_btn.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	stat_btn.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.11))
	stat_btn.add_theme_constant_override("outline_size", 4)
	stat_btn.text = TranslationServer.translate("강화")
	stat_btn.pressed.connect(func():
		if on_stat.is_valid():
			on_stat.call())
	hud.add_child(stat_btn)
	style_btn(stat_btn, "normal")
	# 강화 안내(2026-12-13 "처음 하는 사람은 스탯 올리는 걸 모를 수 있다"): 버튼 왼쪽 말풍선 + 화살표, 좌우로 통통 튄다
	stat_hint = Label.new()
	stat_hint.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	stat_hint.offset_right = -74.0
	stat_hint.offset_left = -330.0
	stat_hint.offset_top = 206.0
	stat_hint.offset_bottom = 256.0
	stat_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stat_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stat_hint.add_theme_font_size_override("font_size", fs(13))
	stat_hint.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	stat_hint.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	stat_hint.add_theme_constant_override("outline_size", 6)
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.12, 0.08, 0.04, 0.85)
	hsb.border_color = Color(1.0, 0.8, 0.3)
	hsb.set_border_width_all(2)
	hsb.set_corner_radius_all(8)
	hsb.set_content_margin_all(6)
	stat_hint.add_theme_stylebox_override("normal", hsb)
	stat_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_hint.visible = false
	hud.add_child(stat_hint)
	combo_lbl = Label.new()
	combo_lbl.position = Vector2(14, 118)
	combo_lbl.size = Vector2(520, 40)
	combo_lbl.pivot_offset = Vector2(0, 20)
	combo_lbl.add_theme_font_size_override("font_size", fs(20))
	combo_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	combo_lbl.add_theme_constant_override("outline_size", 8)
	combo_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combo_lbl.visible = false
	hud.add_child(combo_lbl)
	evt_lbl = Label.new()
	evt_lbl.position = Vector2(14, 162)
	evt_lbl.size = Vector2(380, 30)
	evt_lbl.add_theme_font_size_override("font_size", fs(14))
	evt_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	evt_lbl.add_theme_constant_override("outline_size", 6)
	evt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	evt_lbl.visible = false
	hud.add_child(evt_lbl)
	var short := {"helm": "투구", "armor": "갑옷", "gloves": "장갑", "boots": "장화", "offhand": "보조", "ring": "반지", "neck": "목걸이"}
	for slot in Data.SLOTS:
		var panel := Panel.new()
		panel.custom_minimum_size = Vector2(42, 42)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.1, 0.08, 0.16, 0.75)
		sb.set_border_width_all(2)
		sb.border_color = Color(0.3, 0.28, 0.38)
		panel.add_theme_stylebox_override("panel", sb)
		var icon := TextureRect.new()
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 4.0
		icon.offset_top = 4.0
		icon.offset_right = -4.0
		icon.offset_bottom = -4.0
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(icon)
		var lb := _label(short[Data.SLOT_KIND[slot]], 11, panel)
		lb.set_anchors_preset(Control.PRESET_FULL_RECT)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lb.modulate = Color(1, 1, 1, 0.35)
		lb.clip_text = true
		eq_row.add_child(panel)
		eq_slots.append({"panel": panel, "style": sb, "icon": icon, "label": lb})

	toast_label = _label("", 18, hud)
	toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_label.offset_left = -300.0
	toast_label.offset_right = 300.0
	toast_label.offset_top = 110.0
	toast_label.offset_bottom = 140.0
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.modulate.a = 0.0

	boss_box = Control.new()
	boss_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_box.offset_left = -220.0
	boss_box.offset_right = 220.0
	boss_box.offset_top = 52.0
	boss_box.offset_bottom = 90.0
	boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_box.visible = false
	hud.add_child(boss_box)
	var bb := ColorRect.new()
	bb.color = Color(0.19, 0.04, 0.09)
	bb.position = Vector2(0, 20)
	bb.size = Vector2(440, 14)
	boss_box.add_child(bb)
	boss_fill = ColorRect.new()
	boss_fill.color = Color(0.85, 0.15, 0.2)
	boss_fill.size = Vector2(440, 14)
	bb.add_child(boss_fill)
	boss_name = _label("", 14, boss_box)
	boss_name.size = Vector2(440, 20)
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.visible = false

	joy.set_anchors_preset(Control.PRESET_FULL_RECT)
	joy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joy)

	# 피격 붉은 가장자리: 가운데는 비우고 화면 테두리만 붉게. 세기는 set_hurt(0~1)
	hurt_rect = ColorRect.new()
	hurt_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	hurt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hs := Shader.new()
	hs.code = """shader_type canvas_item;
uniform float amt = 0.0;
void fragment() {
	vec2 d = (UV - 0.5) * vec2(1.0, 0.8);
	float e = smoothstep(0.62 - 0.22 * amt, 0.98, length(d) * 1.55);
	COLOR = vec4(0.8, 0.02, 0.04, e * amt);
}"""
	var hm := ShaderMaterial.new()
	hm.shader = hs
	hurt_rect.material = hm
	hurt_rect.visible = false
	add_child(hurt_rect)

	# 저체력: 게임 화면 전체가 색이 빠지고 어두워지며 붉게 물든다(심장 박동에 맞춰 출렁임). HUD는 그대로 보이게 UI 아래 층
	layer = 2
	low_layer = CanvasLayer.new()
	low_layer.layer = 1
	add_child(low_layer)
	low_rect = ColorRect.new()
	low_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	low_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := Shader.new()
	ls.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float low = 0.0;
uniform float beat = 0.0;
void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float g = dot(c, vec3(0.3, 0.59, 0.11));
	vec3 grey = mix(c, vec3(g), 0.35 + 0.45 * low);
	vec3 red = grey * vec3(1.0, 0.55, 0.55) + vec3(0.12, 0.0, 0.0) * g;
	vec3 o = mix(grey, red, 0.35 + 0.4 * low);
	vec2 d = (UV - 0.5) * vec2(1.0, 0.8);
	float dark = 0.12 + 0.25 * low + 0.12 * beat;
	o *= 1.0 - dark * (0.55 + 0.9 * dot(d, d) * 2.0);
	COLOR = vec4(o, 1.0);
}"""
	var lm := ShaderMaterial.new()
	lm.shader = ls
	low_rect.material = lm
	low_rect.visible = false
	low_layer.add_child(low_rect)

	# 죽음 연출용 어둠(게임 화면과 HUD 위, 메뉴 아래)과 클리어 글자
	fade_rect = ColorRect.new()
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.visible = false
	add_child(fade_rect)
	banner = _label("", 64, self)
	banner.set_anchors_preset(Control.PRESET_CENTER)
	banner.offset_left = -480.0
	banner.offset_right = 480.0
	banner.offset_top = -120.0
	banner.offset_bottom = -20.0
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.add_theme_constant_override("outline_size", 12)
	banner.pivot_offset = Vector2(480, 50)
	banner.visible = false
	banner_sub = _label("", 22, self)
	banner_sub.set_anchors_preset(Control.PRESET_CENTER)
	banner_sub.offset_left = -480.0
	banner_sub.offset_right = 480.0
	banner_sub.offset_top = -20.0
	banner_sub.offset_bottom = 20.0
	banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_sub.visible = false

	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	var oth := Theme.new()
	apply_button_theme(oth)
	overlay.theme = oth   # 메뉴의 모든 버튼이 던전 풍 판을 쓴다(글꼴은 창 테마에서 이어받는다)
	add_child(overlay)


## 글자 크기 변환. 휴대폰에서 읽기 쉽도록 작은 글자를 키운다(28 이상 제목은 그대로).
static func fs(size: int) -> int:
	return size if size >= 28 else roundi(size * 1.22 + 3.5)


func _label(text: String, size: int, parent: Node) -> Label:
	size = fs(size)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.91, 0.88, 0.78))
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.11))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func show_hud(v: bool) -> void:
	hud.visible = v


## 강화 버튼: 남은 점수(n). 점수가 있으면 금빛으로 고동친다. hint면 왼쪽에 안내 말풍선을 띄운다
## 콤보 숫자(10 이상일 때만), 단계 이름, 덤, 지금 사건 남은 시간. 숫자가 오를 때 살짝 튄다
func set_combo(n: int, tier_name: String, col: Color, bonus: String, evt: String, evt_col: Color) -> void:
	if combo_lbl == null:
		return
	combo_lbl.visible = n >= 10
	if combo_lbl.visible:
		if n > combo_shown:
			combo_kick = 1.0
		combo_lbl.text = TranslationServer.translate("콤보 %d") % n + ("  " + tier_name if tier_name != "" else "") + ("  " + bonus if bonus != "" else "")
		combo_lbl.add_theme_color_override("font_color", col)
		combo_kick = maxf(0.0, combo_kick - get_process_delta_time() * 6.0)
		var s := 1.0 + 0.12 * combo_kick
		combo_lbl.scale = Vector2(s, s)
	combo_shown = n
	evt_lbl.visible = evt != ""
	if evt_lbl.visible:
		evt_lbl.text = "⚑ " + evt
		evt_lbl.add_theme_color_override("font_color", evt_col)


## 콤보 단계에 올랐을 때: 화면 가운데 위에 단계 이름이 크게 튀어나왔다 사라진다
func combo_pop(text: String, col: Color) -> void:
	var vs := get_viewport().get_visible_rect().size
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs(34))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.0))
	l.add_theme_constant_override("outline_size", 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(vs.x, 60)
	l.position = Vector2(0, vs.y * 0.36)
	l.pivot_offset = Vector2(vs.x * 0.5, 30)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.scale = Vector2(0.4, 0.4)
	hud.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.15, 1.15), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector2.ONE, 0.1)
	tw.tween_interval(0.5)
	tw.parallel().tween_property(l, "position:y", vs.y * 0.33, 0.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


func combo_break(n: int) -> void:
	var l := Label.new()
	l.text = TranslationServer.translate("콤보 끊김 (%d)") % n
	l.add_theme_font_size_override("font_size", fs(14))
	l.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	l.add_theme_constant_override("outline_size", 6)
	l.position = Vector2(14, 128)
	l.size = Vector2(380, 30)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", 150.0, 0.9)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9)
	tw.tween_callback(l.queue_free)


## 사건·시너지 알림: 화면 가운데에 큰 제목 + 설명, 2.6초
## 궁극기 컷인(docs/atlas/66): 영웅 띠 그림이 오른쪽에서 밀려 들어와 0.45초 멈췄다 왼쪽으로 빠진다.
## 그림(assets/ui/cutin_<직업>.png)이 없으면 아무것도 안 한다. 판 중 노드는 하나만(연달아 쓰면 앞의 것을 지움)
const CUTIN_COL := {"warrior": Color(1.0, 0.45, 0.2), "mage": Color(0.4, 0.7, 1.0), "elf": Color(0.55, 1.0, 0.45),
	"paladin": Color(1.0, 0.85, 0.35), "necromancer": Color(0.45, 1.0, 0.55)}
var cutin_node: Control
var _cutin_tex := {}


func ult_cutin(cls: String, title: String) -> void:
	if not _cutin_tex.has(cls):
		var path := "res://assets/ui/cutin_%s.png" % cls
		_cutin_tex[cls] = load(path) if ResourceLoader.exists(path) else null
	var tex: Texture2D = _cutin_tex[cls]
	if tex == null:
		return
	if cutin_node and is_instance_valid(cutin_node):
		cutin_node.queue_free()
	var vs := get_viewport().get_visible_rect().size
	var col: Color = CUTIN_COL.get(cls, Color.WHITE)
	var bh: float = vs.y * 0.3
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.position = Vector2(0, vs.y * 0.28)
	root.size = Vector2(vs.x, bh)
	hud.add_child(root)
	cutin_node = root
	var band := ColorRect.new()
	band.color = Color(0.03, 0.02, 0.05, 0.62)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.size = Vector2(vs.x, bh * 0.78)
	band.position = Vector2(0, bh * 0.11)
	root.add_child(band)
	for k in 2:
		var ln := ColorRect.new()
		ln.color = col
		ln.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ln.size = Vector2(vs.x, 3)
		ln.position = Vector2(0, bh * 0.11 + (bh * 0.78 - 3) * k)
		root.add_child(ln)
	var pic := TextureRect.new()
	pic.texture = tex
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ph: float = bh
	var pw: float = ph * tex.get_width() / float(tex.get_height())
	pic.size = Vector2(pw, ph)
	var px: float = vs.x - pw - vs.x * 0.02
	pic.position = Vector2(px + vs.x * 0.5, 0)
	root.add_child(pic)
	var l := Label.new()
	l.text = title
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs(30))
	l.add_theme_color_override("font_color", col.lightened(0.35))
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.0))
	l.add_theme_constant_override("outline_size", 9)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(maxf(px - vs.x * 0.05, vs.x * 0.3), bh)
	l.position = Vector2(vs.x * 0.05 - vs.x * 0.3, 0)
	l.modulate.a = 0.0
	root.add_child(l)
	var tw := root.create_tween().set_ignore_time_scale(true)
	tw.set_parallel(true)
	tw.tween_property(pic, "position:x", px, 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "position:x", vs.x * 0.05, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 1.0, 0.12)
	tw.chain().tween_interval(0.45)
	tw.chain().tween_property(root, "position:x", -vs.x * 0.35, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(root, "modulate:a", 0.0, 0.16)
	tw.chain().tween_callback(root.queue_free)


func big_banner(title: String, sub: String, col: Color) -> void:
	if banner_node and is_instance_valid(banner_node):
		banner_node.queue_free()
	var vs := get_viewport().get_visible_rect().size
	var root := VBoxContainer.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.size = Vector2(vs.x, 110)
	root.position = Vector2(0, vs.y * 0.17)
	root.pivot_offset = Vector2(vs.x * 0.5, 55)
	hud.add_child(root)
	banner_node = root
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.03, 0.03, 0.7)
	bg.border_color = col
	bg.border_width_top = 2
	bg.border_width_bottom = 2
	bg.set_content_margin_all(8)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", bg)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(panel)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	for k in 2:
		var l := Label.new()
		l.text = title if k == 0 else sub
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", fs(30 if k == 0 else 14))
		l.add_theme_color_override("font_color", col if k == 0 else Color(1, 1, 1, 0.9))
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.0))
		l.add_theme_constant_override("outline_size", 8 if k == 0 else 5)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	root.scale = Vector2(1.0, 0.1)
	var tw := root.create_tween()
	tw.tween_property(root, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.3)
	tw.tween_property(root, "modulate:a", 0.0, 0.4)
	tw.tween_callback(root.queue_free)


func set_sp(n: int, hint: bool = false) -> void:
	if stat_btn == null:
		return
	if stat_hint != null:
		stat_hint.visible = hint and n > 0
		if stat_hint.visible:
			stat_hint.text = TranslationServer.translate("강화 점수 +%d\n눌러서 공격·기술 올리기 ▶") % n
			var bx := 8.0 * absf(sin(Time.get_ticks_msec() / 180.0))
			stat_hint.offset_right = -74.0 - bx
			stat_hint.offset_left = -330.0 - bx
	if n != stat_n:
		stat_n = n
		stat_btn.text = (TranslationServer.translate("강화") + "\n+%d" % n) if n > 0 else TranslationServer.translate("강화")
	if n > 0:
		var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 160.0)
		stat_btn.modulate = Color(1.0 + 0.35 * k, 1.0 + 0.25 * k, 1.0, 1.0)
	else:
		stat_btn.modulate = Color(1, 1, 1, 0.7)


func update_hud(hp: float, max_hp: float, xp: float, need: float, level: int, t: float, kills: int, gold: int) -> void:
	max_hp = maxf(max_hp, 1.0)
	var hpr := clampf(hp / max_hp, 0.0, 1.0)
	var now := Time.get_ticks_msec()
	var hdt := clampf((now - hp_ms) / 1000.0, 0.0, 0.1)
	hp_ms = now
	# 체력에 따라 초록→노랑→빨강, 35% 아래면 깜빡임(HpBar)
	hp_bar.set_hp(hpr, hdt)
	hp_label.text = "%d/%d" % [ceili(maxf(hp, 0.0)), int(max_hp)]
	xp_bar.set_xp(clampf(xp / maxf(need, 1.0), 0.0, 1.0), level)
	lvl_label.text = "Lv %d" % level
	time_label.text = "%02d:%02d" % [int(t) / 60, int(t) % 60]
	kills_label.text = TranslationServer.translate("처치 %d   %dG") % [kills, gold]


## equip: slot -> tier(1~4). 장비 슬롯 아이콘 갱신
func set_equipment(equip: Dictionary, equip_u: Dictionary = {}) -> void:
	for i in Data.SLOTS.size():
		var slot: String = Data.SLOTS[i]
		var kind: String = Data.SLOT_KIND[slot]
		var tier := int(equip.get(slot, 0))
		var uid := str(equip_u.get(slot, ""))
		var e: Dictionary = eq_slots[i]
		var sb: StyleBoxFlat = e["style"]
		if tier == 0:
			e["icon"].texture = null
			e["label"].visible = true
			sb.border_color = Color(0.3, 0.28, 0.38)
		else:
			var at := AtlasTexture.new()
			at.atlas = atlas.texture
			at.region = atlas.region(gicon(uid) if uid != "" else item_icon(kind, tier))
			e["icon"].texture = at
			e["icon"].modulate = gicon_color(uid) if uid != "" else Color.WHITE
			e["label"].visible = false
			sb.border_color = Data.TIER_COLORS[tier - 1]


## 직업 기술 버튼 갱신. defs: Data.ACTIVES의 직업 목록, cds: 남은 쿨타임, act: Actives(remain(k))
func set_skills(defs: Array, cds: PackedFloat32Array, act, time: float) -> void:
	var ids := ""
	var evo: Array = []
	for k in defs.size():
		var ev: bool = act.evo[k] if k < act.evo.size() else false
		var aw: bool = act.awk[k] if k < act.awk.size() else false
		evo.append(2 if aw else (1 if ev else 0))
		ids += String(defs[k]["id"]) + ("+" if ev else "") + ("*" if aw else "") + ","
	if ids != sk_ids:
		sk_ids = ids
		_build_skills(defs, evo)
	var pulse := 0.5 + 0.5 * sin(time * 6.0)
	for k in sk_btns.size():
		var e: Dictionary = sk_btns[k]
		var ring: SkillRing = e["ring"]
		var rem: float = act.remain(k)
		if ring.remain != rem or (rem <= 0.0 and absf(ring.pulse - pulse) > 0.05):
			ring.remain = rem
			ring.pulse = pulse
			ring.queue_redraw()
		var lbl: Label = e["cd"]
		var lock: int = act.lock_level(k)
		var txt := ("Lv%d" % lock) if lock > 0 else ("%d" % ceili(cds[k]) if cds[k] > 0.0 else "")
		if lbl.text != txt:
			lbl.text = txt
		var ic: TextureRect = e["icon"]
		var c: Color = e["col"]
		var dim := 0.2 if lock > 0 else 0.45
		var poor: bool = lock == 0 and not act.affordable(k)
		if poor and rem <= 0.0:
			dim = 0.35
			rem = 0.01
		ic.modulate = c if rem <= 0.0 else Color(c.r * dim, c.g * dim, c.b * dim, 1.0)
		var cl: Label = e["cost"]
		var cv: float = act.cost(k)
		var ctxt := ("%d" % int(cv)) if cv > 0.0 and lock == 0 else ""
		if cl.text != ctxt:
			cl.text = ctxt
		if cv > 0.0:
			var rc: Color = Data.RESOURCES[act.res_kind]["color"]
			cl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3) if poor else rc.lightened(0.3))


func _build_skills(defs: Array, evo: Array = []) -> void:
	for e in sk_btns:
		(e["btn"] as Node).queue_free()
	sk_btns.clear()
	var ucx := -18.0 - ULT_SIZE / 2.0
	for k in defs.size():
		var d: Dictionary = defs[k]
		var b := Button.new()
		b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		var c: Vector2 = Vector2(ucx, ucx) + SK_OFF[k]
		b.offset_left = c.x - SK_SIZE / 2.0
		b.offset_right = c.x + SK_SIZE / 2.0
		b.offset_top = c.y - SK_SIZE / 2.0
		b.offset_bottom = c.y + SK_SIZE / 2.0
		b.focus_mode = Control.FOCUS_NONE
		var col: Color = d.get("color", Color.WHITE)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.1, 0.08, 0.16, 0.8)
		st.set_border_width_all(3)
		st.border_color = Color(col.r * 0.6, col.g * 0.6, col.b * 0.6)
		# 진화한 기술: 금색 두꺼운 테두리
		if k < evo.size() and int(evo[k]) >= 1:
			st.set_border_width_all(5)
			st.border_color = Color(1.0, 0.82, 0.3)
		# 각성한 기술: 보라빛 더 두꺼운 테두리 + 금색 그림자
		if k < evo.size() and int(evo[k]) >= 2:
			st.set_border_width_all(6)
			st.border_color = Color(0.8, 0.55, 1.0)
			st.shadow_color = Color(1.0, 0.8, 0.3, 0.7)
			st.shadow_size = 6
		st.set_corner_radius_all(int(SK_SIZE / 2.0))
		for s in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(s, st)
		# 정식 아이콘(skill_icon_<id>)이 있으면 그대로, 없으면 임시 아이콘에 색을 입힌다
		var formal := "skill_icon_" + String(d["id"])
		var ic := TextureRect.new()
		var tmp: String = d.get("tmp", "fx_puff")
		var name := formal if atlas.has_frame(formal) else (tmp if atlas.has_frame(tmp) else tmp + "_0")
		ic.texture = _atlas_tex(name)
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		ic.offset_left = 16.0
		ic.offset_top = 16.0
		ic.offset_right = -16.0
		ic.offset_bottom = -16.0
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
		var icol := Color.WHITE if name == formal else col
		var ring := SkillRing.new()
		ring.set_anchors_preset(Control.PRESET_FULL_RECT)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.col = col
		b.add_child(ring)
		var costl := _label("", 12, b)
		costl.set_anchors_preset(Control.PRESET_TOP_WIDE)
		costl.offset_top = 1.0
		costl.offset_bottom = 18.0
		costl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		costl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		costl.add_theme_constant_override("outline_size", 4)
		var cdl := _label("", 22, b)
		cdl.set_anchors_preset(Control.PRESET_FULL_RECT)
		cdl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cdl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var idx := k
		b.pressed.connect(func():
			if on_skill.is_valid():
				on_skill.call(idx))
		hud.add_child(b)
		sk_btns.append({"btn": b, "icon": ic, "ring": ring, "cd": cdl, "col": icol, "cost": costl})


## 기술 버튼 k의 화면 가운데 (방향 지정 끌기의 기준)
func skill_center(k: int) -> Vector2:
	if k < 0 or k >= sk_btns.size():
		return Vector2.ZERO
	var b: Button = sk_btns[k]["btn"]
	return b.get_global_rect().get_center()


## 다른 손가락으로 누른 위치가 기술 버튼이면 그 번호, 아니면 -1
func skill_hit(pos: Vector2) -> int:
	if not hud.visible:
		return -1
	for k in sk_btns.size():
		var b: Button = sk_btns[k]["btn"]
		if b.visible and b.get_global_rect().grow(8.0).has_point(pos):
			return k
	return -1


## 궁극기 버튼 갱신. ratio 0~1(준비된 정도), ready면 빛난다, active면 발동 중, left: 남은 쿨타임(초)
func set_ult(ult_name: String, ratio: float, ready: bool, active: bool, time: float, id: String = "", left: float = 0.0, charges: int = -1) -> void:
	ult_btn.visible = ult_name != ""
	if ult_name == "":
		return
	var ct := ("×%d" % charges) if charges >= 0 and charges < 90 else ("∞" if charges >= 90 else "")
	if ult_cnt.text != ct:
		ult_cnt.text = ct
		ult_cnt.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3) if charges != 0 else Color(0.9, 0.35, 0.3))
	if id != ult_id:
		ult_id = id
		var ic := "ui_ult_" + id
		ult_icon.texture = _atlas_tex(ic) if id != "" and atlas.has_frame(ic) else null
		var framed := atlas.has_frame("ui_ult_frame_0")
		ult_style.set_border_width_all(0 if framed else 4)
		# 둥근 테두리 그림이 있으면 네모난 채움 대신 아이콘 밝기로 진행도를 보여 준다
		ult_fill.visible = not framed
		ult_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if ult_icon.texture else VERTICAL_ALIGNMENT_CENTER
	var fr := "ui_ult_frame_1" if (ready or active) else "ui_ult_frame_0"
	if atlas.has_frame(fr) and ult_frame.get_meta("id", "") != fr:
		ult_frame.texture = _atlas_tex(fr)
		ult_frame.set_meta("id", fr)
	if ult_icon.texture:
		# 아이콘이 이름을 대신한다. 아래에 진행도만 쓴다
		ult_name = ""
		var v := 1.0 if (ready or active) else lerpf(0.3, 0.8, clampf(ratio, 0.0, 1.0))
		ult_icon.modulate = Color(v, v, v, 1.0)
	var h := ULT_SIZE * clampf(ratio, 0.0, 1.0)
	ult_fill.position = Vector2(0, ULT_SIZE - h)
	ult_fill.size = Vector2(ULT_SIZE, h)
	if active:
		ult_label.text = ult_name
		ult_style.border_color = Color(1.0, 1.0, 1.0)
		ult_btn.modulate = Color(1, 1, 1, 1)
	elif charges == 0:
		ult_label.text = ""
		ult_style.border_color = Color(0.3, 0.2, 0.2)
		ult_btn.modulate = Color(0.6, 0.5, 0.5, 0.7)
		if ult_icon.texture:
			ult_icon.modulate = Color(0.3, 0.3, 0.3, 1.0)
	elif ready:
		ult_label.text = (ult_name + "\n준비!").strip_edges()
		var k := 0.5 + 0.5 * sin(time * 8.0)
		ult_style.border_color = Color(1.0, 0.86, 0.3).lerp(Color(1.0, 0.5, 0.2), k)
		ult_btn.modulate = Color(1.1 + 0.2 * k, 1.1 + 0.2 * k, 1.1, 1)
	else:
		ult_label.text = ("%s\n%d" % [ult_name, ceili(left)]).strip_edges()
		ult_style.border_color = Color(0.35, 0.32, 0.45)
		ult_btn.modulate = Color(1, 1, 1, 0.85)


## HUD 버튼(일시정지, 궁극기) 위의 위치면 true. 이동 조이스틱이 이 위치에서 시작하지 않게 한다.
func hud_blocks(pos: Vector2) -> bool:
	if not hud.visible:
		return false
	return pause_btn.get_global_rect().has_point(pos) or (bag_btn != null and bag_btn.get_global_rect().has_point(pos)) or (stat_btn != null and stat_btn.get_global_rect().has_point(pos)) or special_hit(pos) or (ult_btn.visible and ult_btn.get_global_rect().has_point(pos)) or skill_hit(pos) >= 0


func ult_hit(pos: Vector2) -> bool:
	return hud.visible and ult_btn.visible and ult_btn.get_global_rect().grow(10.0).has_point(pos)


## 직업 고유 게이지. name이 ""이면 숨긴다
func set_class_gauge(name: String, ratio: float, col: Color, text: String, icon: String = "") -> void:
	cg_box.visible = name != ""
	if name == "":
		return
	var has_icon := icon != "" and atlas.has_frame(icon)
	if has_icon and cg_icon.get_meta("id", "") != icon:
		cg_icon.texture = _atlas_tex(icon)
		cg_icon.set_meta("id", icon)
	cg_icon.visible = has_icon
	var fill := icon.replace("_icon_", "_fill_")
	var tex_fill := icon != "" and atlas.has_frame(fill)
	if tex_fill and cg_tfill.get_meta("id", "") != fill:
		cg_tfill.texture = _atlas_tex(fill)
		cg_tfill.set_meta("id", fill)
	cg_tfill.visible = tex_fill
	cg_fill.visible = not tex_fill
	var w := HP_W * clampf(ratio, 0.0, 1.0)
	if tex_fill:
		cg_tfill.size.x = w
		# 원소 게이지는 흰 그림에 지금 원소 색을 입힌다
		cg_tfill.modulate = col if fill.ends_with("element") else Color.WHITE
	cg_fill.size.x = w
	cg_fill.color = Color(col.r, col.g, col.b, 0.85)
	var s := name + ("  " + text if text != "" else "")
	if cg_label.text != s:
		cg_label.text = s


## 직업 특수기 버튼(2026-12-11): 직업 게이지가 가득 차면 빛나고 누르면 on_special. 기술 버튼 왼쪽 아래
var on_special := Callable()
var sp_btn: Button
var sp_ring: SkillRing
var sp_icon: TextureRect
var sp_lbl: Label
const SP_SIZE := 80.0


func _make_special() -> void:
	sp_btn = Button.new()
	sp_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	var c := Vector2(-18.0 - ULT_SIZE / 2.0 - 232.0, -18.0 - ULT_SIZE / 2.0 + 8.0)
	sp_btn.offset_left = c.x - SP_SIZE / 2.0
	sp_btn.offset_right = c.x + SP_SIZE / 2.0
	sp_btn.offset_top = c.y - SP_SIZE / 2.0
	sp_btn.offset_bottom = c.y + SP_SIZE / 2.0
	sp_btn.focus_mode = Control.FOCUS_NONE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.1, 0.07, 0.14, 0.82)
	st.set_corner_radius_all(int(SP_SIZE / 2.0))
	st.set_border_width_all(3)
	st.border_color = Color(0.4, 0.36, 0.5)
	for x in ["normal", "hover", "pressed", "disabled"]:
		sp_btn.add_theme_stylebox_override(x, st)
	sp_btn.set_meta("st", st)
	sp_icon = TextureRect.new()
	sp_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	sp_icon.offset_left = 16.0
	sp_icon.offset_top = 12.0
	sp_icon.offset_right = -16.0
	sp_icon.offset_bottom = -20.0
	sp_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sp_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sp_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp_btn.add_child(sp_icon)
	sp_ring = SkillRing.new()
	sp_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	sp_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp_btn.add_child(sp_ring)
	sp_lbl = _label("", 10, sp_btn)
	sp_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sp_lbl.offset_top = -22.0
	sp_lbl.offset_bottom = -2.0
	sp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sp_btn.pressed.connect(func():
		if on_special.is_valid():
			on_special.call())
	hud.add_child(sp_btn)


## name이 비면 숨긴다. ratio 0~1, ready면 빛난다
func set_special(name: String, ratio: float, ready: bool, col: Color, icon: String) -> void:
	if sp_btn == null:
		if name == "":
			return
		_make_special()
	sp_btn.visible = name != ""
	if name == "":
		return
	if sp_icon.get_meta("id", "") != icon and atlas.has_frame(icon):
		sp_icon.texture = _atlas_tex(icon)
		sp_icon.set_meta("id", icon)
	if sp_lbl.text != name:
		sp_lbl.text = name
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 140.0)
	sp_ring.col = col
	sp_ring.remain = 0.0 if ready else 1.0 - clampf(ratio, 0.0, 1.0)
	sp_ring.pulse = pulse
	sp_ring.queue_redraw()
	var st: StyleBoxFlat = sp_btn.get_meta("st")
	if ready:
		st.border_color = Color(1.0, 0.86, 0.3).lerp(col, 0.5 * pulse)
		sp_btn.modulate = Color(1.15 + 0.25 * pulse, 1.1 + 0.2 * pulse, 1.05, 1.0)
		sp_btn.scale = Vector2.ONE * (1.0 + 0.05 * pulse)
		sp_btn.pivot_offset = Vector2(SP_SIZE, SP_SIZE) / 2.0
		sp_icon.modulate = Color.WHITE
	else:
		st.border_color = Color(0.4, 0.36, 0.5)
		sp_btn.modulate = Color(1, 1, 1, 0.8)
		sp_btn.scale = Vector2.ONE
		sp_icon.modulate = Color(0.45, 0.45, 0.5)


## 수호 칼날 버튼(2026-12-16): 레벨 4부터 보인다. 누르면 on_guard. 도는 동안은 남은 시간 고리, 끝나면 쿨타임 숫자
var on_guard := Callable()
var gd_btn: Button
var gd_ring: SkillRing
var gd_icon: TextureRect
var gd_lbl: Label
var gd_cd: Label
const GD_SIZE := 72.0
const GD_POS := Vector2(-290.0, -172.0)


func _make_guard() -> void:
	gd_btn = Button.new()
	gd_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	gd_btn.offset_left = GD_POS.x - GD_SIZE / 2.0
	gd_btn.offset_right = GD_POS.x + GD_SIZE / 2.0
	gd_btn.offset_top = GD_POS.y - GD_SIZE / 2.0
	gd_btn.offset_bottom = GD_POS.y + GD_SIZE / 2.0
	gd_btn.focus_mode = Control.FOCUS_NONE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.1, 0.16, 0.82)
	st.set_corner_radius_all(int(GD_SIZE / 2.0))
	st.set_border_width_all(3)
	st.border_color = Color(0.4, 0.5, 0.6)
	for x in ["normal", "hover", "pressed", "disabled"]:
		gd_btn.add_theme_stylebox_override(x, st)
	gd_btn.set_meta("st", st)
	gd_icon = TextureRect.new()
	gd_icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	gd_icon.offset_left = 14.0
	gd_icon.offset_top = 10.0
	gd_icon.offset_right = -14.0
	gd_icon.offset_bottom = -18.0
	gd_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gd_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gd_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gd_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gd_btn.add_child(gd_icon)
	gd_ring = SkillRing.new()
	gd_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	gd_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gd_btn.add_child(gd_ring)
	gd_cd = _label("", 20, gd_btn)
	gd_cd.set_anchors_preset(Control.PRESET_FULL_RECT)
	gd_cd.offset_bottom = -8.0
	gd_cd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gd_cd.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gd_cd.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	gd_cd.add_theme_constant_override("outline_size", 4)
	gd_lbl = _label("", 10, gd_btn)
	gd_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	gd_lbl.offset_top = -20.0
	gd_lbl.offset_bottom = -2.0
	gd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gd_btn.pressed.connect(func():
		if on_guard.is_valid():
			on_guard.call())
	hud.add_child(gd_btn)


## name이 비면 숨긴다. cd_ratio: 남은 쿨타임 비율, active: 도는 동안 남은 비율(0이면 쉬는 중), cd_left: 남은 쿨타임(초)
func set_guard(name: String, cd_ratio: float, ready: bool, active: float, cd_left: float, col: Color, icon: String) -> void:
	if gd_btn == null:
		if name == "":
			return
		_make_guard()
	gd_btn.visible = name != ""
	if name == "":
		return
	if gd_icon.get_meta("id", "") != icon:
		var ic := icon if atlas.has_frame(icon) else icon + "_0"
		if atlas.has_frame(ic):
			gd_icon.texture = _atlas_tex(ic)
		gd_icon.set_meta("id", icon)
	if gd_lbl.text != name:
		gd_lbl.text = name
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 140.0)
	var st: StyleBoxFlat = gd_btn.get_meta("st")
	gd_ring.col = col
	gd_ring.pulse = pulse
	var txt := ""
	if active > 0.0:
		# 도는 중: 고리가 남은 시간만큼 차 있다가 줄어든다
		gd_ring.remain = 1.0 - clampf(active, 0.0, 1.0)
		st.border_color = col
		gd_icon.modulate = Color(1.3, 1.3, 1.3)
		gd_btn.modulate = Color.WHITE
		gd_btn.scale = Vector2.ONE
	elif ready:
		gd_ring.remain = 0.0
		st.border_color = Color(0.75, 0.95, 1.0).lerp(col, 0.5 * pulse)
		gd_icon.modulate = Color.WHITE
		gd_btn.modulate = Color(1.1 + 0.2 * pulse, 1.1 + 0.2 * pulse, 1.1, 1.0)
		gd_btn.scale = Vector2.ONE * (1.0 + 0.05 * pulse)
		gd_btn.pivot_offset = Vector2(GD_SIZE, GD_SIZE) / 2.0
	else:
		gd_ring.remain = clampf(cd_ratio, 0.0, 1.0)
		st.border_color = Color(0.4, 0.5, 0.6)
		gd_icon.modulate = Color(0.4, 0.42, 0.48)
		gd_btn.modulate = Color(1, 1, 1, 0.85)
		gd_btn.scale = Vector2.ONE
		txt = "%d" % ceili(cd_left)
	if gd_cd.text != txt:
		gd_cd.text = txt
	gd_ring.queue_redraw()


func guard_hit(pos: Vector2) -> bool:
	return gd_btn != null and gd_btn.visible and hud.visible and gd_btn.get_global_rect().grow(6.0).has_point(pos)


func special_hit(pos: Vector2) -> bool:
	return sp_btn != null and sp_btn.visible and hud.visible and sp_btn.get_global_rect().grow(6.0).has_point(pos)


## 네크로맨서 시체 일으키기 쿨타임 표시(체력바 옆): info = [남은 비율, 내 해골 수, 최대] (빈 배열이면 숨김)
var raise_box: Control
var raise_ring: SkillRing
var raise_lbl: Label


func set_raise(info: Array) -> void:
	if raise_box == null:
		if info.is_empty():
			return
		raise_box = Control.new()
		raise_box.position = Vector2(12 + HpBar.HEART + 4.0 + HP_W + 10.0, 30.0)
		raise_box.size = Vector2(56, 56)
		raise_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(raise_box)
		var bg := Panel.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.06, 0.1, 0.07, 0.8)
		st.set_corner_radius_all(28)
		bg.add_theme_stylebox_override("panel", st)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		raise_box.add_child(bg)
		var ic := TextureRect.new()
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		ic.offset_left = 10.0
		ic.offset_top = 8.0
		ic.offset_right = -10.0
		ic.offset_bottom = -12.0
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for cand in ["icon_skeleton", "mon_skeleton_move_0", "icon_kills"]:
			if atlas.has_frame(cand):
				ic.texture = _atlas_tex(cand)
				break
		ic.modulate = Color(0.7, 1.0, 0.7)
		raise_box.add_child(ic)
		raise_ring = SkillRing.new()
		raise_ring.col = Color(0.45, 1.0, 0.5)
		raise_ring.set_anchors_preset(Control.PRESET_FULL_RECT)
		raise_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		raise_box.add_child(raise_ring)
		raise_lbl = _label("", 10, raise_box)
		raise_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		raise_lbl.offset_top = -16.0
		raise_lbl.offset_bottom = 4.0
		raise_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		raise_lbl.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	raise_box.visible = not info.is_empty()
	if info.is_empty():
		return
	raise_ring.remain = float(info[0])
	raise_ring.pulse = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 200.0)
	raise_ring.queue_redraw()
	var tx := "%d/%d" % [int(info[1]), int(info[2])]
	if raise_lbl.text != tx:
		raise_lbl.text = tx


## 판 목표 진행. text가 비면 숨긴다(보스전 중에는 보스 체력바가 대신한다)
func set_objective(text: String, ratio: float) -> void:
	obj_box.visible = text != ""
	if text == "":
		return
	obj_fill.size.x = 340.0 * clampf(ratio, 0.0, 1.0)
	if obj_label.text != text:
		obj_label.text = text


func set_res(name: String, ratio: float, col: Color, text: String, poor: bool = false) -> void:
	rs_box.visible = name != ""
	if name == "":
		return
	# 게이지가 모자라 기술을 못 쓰는 동안 바탕이 붉게 고동친다
	var pk := (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)) if poor else 0.0
	rs_back.color = Color(0.06 + 0.5 * pk, 0.05, 0.1, 0.85)
	rs_fill.size.x = HP_W * clampf(ratio, 0.0, 1.0)
	rs_fill.color = Color(col.r, col.g, col.b, 0.85)
	var s := name + "  " + text
	if rs_label.text != s:
		rs_label.text = s


func set_loadout(bbcode: String) -> void:
	if bbcode == loadout_cache:
		return
	loadout_cache = bbcode
	loadout.text = bbcode


## 레벨 업 글자: 화면 위쪽에 "LEVEL UP!"이 크게 튀어나왔다가 떠오르며 사라진다. 아래 줄에 새 레벨과 오른 능력치.
var lv_banner: Control
func level_banner(lv: int, stats: String) -> void:
	if lv_banner and is_instance_valid(lv_banner):
		lv_banner.queue_free()
	var vs := get_viewport().get_visible_rect().size
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size = Vector2(vs.x, 110)
	root.position = Vector2(0, vs.y * 0.27)  # 알림(toast) 줄 아래
	root.pivot_offset = Vector2(vs.x * 0.5, 40)
	hud.add_child(root)
	lv_banner = root
	# 뒤 빛 띠
	var band := TextureRect.new()
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(1.0, 0.8, 0.3, 0.0))
	gr.set_color(1, Color(1.0, 0.8, 0.3, 0.0))
	gr.add_point(0.5, Color(1.0, 0.85, 0.35, 1.0))
	gt.gradient = gr
	gt.width = 128
	gt.height = 4
	band.texture = gt
	band.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	band.stretch_mode = TextureRect.STRETCH_SCALE
	band.position = Vector2(vs.x * 0.5 - 260, 14)
	band.size = Vector2(520, 50)
	band.modulate.a = 0.0
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(band)
	var t := _label(tr("레벨 업!"), 40, root)
	t.size = Vector2(vs.x, 60)
	t.position = Vector2(0, 8)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	t.add_theme_color_override("font_outline_color", Color(0.35, 0.12, 0.02))
	t.add_theme_constant_override("outline_size", 10)
	var sub := _label(("Lv %d" % lv) + ("   " + stats if stats != "" else ""), 15, root)
	sub.size = Vector2(vs.x, 30)
	sub.position = Vector2(0, 70)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(1.0, 0.96, 0.8))
	sub.modulate.a = 0.0
	root.scale = Vector2(1.7, 1.7)
	root.modulate.a = 0.0
	var tw := root.create_tween()
	tw.tween_property(root, "modulate:a", 1.0, 0.1)
	tw.parallel().tween_property(root, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(band, "modulate:a", 0.5, 0.12)
	tw.tween_property(band, "modulate:a", 0.0, 0.6)
	tw.parallel().tween_property(sub, "modulate:a", 1.0, 0.25)
	tw.tween_interval(0.7)
	tw.tween_property(root, "position:y", root.position.y - 26.0, 0.45).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(root, "modulate:a", 0.0, 0.45)
	tw.tween_callback(root.queue_free)


func toast(text: String, color: Color = Color.WHITE) -> void:
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", color)
	toast_label.modulate.a = 1.0
	if toast_tween:
		toast_tween.kill()
	toast_tween = create_tween()
	toast_tween.tween_interval(2.2)
	toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.5)


var boss_show_ms := -100000
func show_boss(name: String) -> void:
	boss_name.text = name
	boss_fill.size.x = 0.0
	boss_show_ms = Time.get_ticks_msec()
	boss_box.visible = true


## 등장 직후 1.2초 동안은 체력바가 왼쪽부터 차오른다
func set_boss_hp(ratio: float) -> void:
	var k := clampf(float(Time.get_ticks_msec() - boss_show_ms) / 1200.0, 0.0, 1.0)
	boss_fill.size.x = 440.0 * ratio * (1.0 - (1.0 - k) * (1.0 - k))


# ---------- 보스 등장 연출 (boss.announce → boss._land) ----------
var boss_fx: Control
func _boss_fx_new() -> Control:
	if boss_fx and is_instance_valid(boss_fx):
		boss_fx.queue_free()
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.size = get_viewport().get_visible_rect().size
	hud.add_child(root)
	boss_fx = root
	return root


func _fx_label(parent: Control, text: String, size: int, col: Color, outline: int) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.0, 0.0))
	l.add_theme_constant_override("outline_size", outline)
	parent.add_child(l)
	return l


## 경고: 붉은 장막이 고동치고, 위아래 경고 띠가 서로 반대로 흐르고, 가운데 글자가 깜빡인다
func boss_warning(text: String, dur: float) -> void:
	var root := _boss_fx_new()
	var vs := root.size
	var veil := ColorRect.new()
	veil.color = Color(0.7, 0.0, 0.0, 0.0)
	veil.size = vs
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(veil)
	var vt := veil.create_tween().set_loops()
	vt.tween_property(veil, "color:a", 0.26, 0.22)
	vt.tween_property(veil, "color:a", 0.04, 0.22)
	for k in 2:
		var band := ColorRect.new()
		band.color = Color(0.78, 0.06, 0.05, 0.9)
		band.size = Vector2(vs.x, 30)
		band.position = Vector2(0, vs.y * (0.2 if k == 0 else 0.8) - 15.0)
		band.pivot_offset = Vector2(vs.x * 0.5, 15)
		band.clip_contents = true
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(band)
		var wl := _fx_label(band, "WARNING  //  ".repeat(24), 15, Color(1.0, 0.9, 0.3), 4)
		wl.position = Vector2(0.0 if k == 0 else -260.0, 3)
		band.scale = Vector2(1.0, 0.0)
		var bt := band.create_tween()
		bt.tween_property(band, "scale:y", 1.0, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		wl.create_tween().tween_property(wl, "position:x", -260.0 if k == 0 else 0.0, dur + 0.3)
	var c := _fx_label(root, text, 32, Color(1.0, 0.3, 0.22), 10)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.size = Vector2(vs.x, 60)
	c.position = Vector2(0, vs.y * 0.3)
	c.pivot_offset = Vector2(vs.x * 0.5, 30)
	c.scale = Vector2(1.6, 1.6)
	var ct := c.create_tween()
	ct.tween_property(c, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var cb := c.create_tween().set_loops()
	cb.tween_property(c, "modulate:a", 0.45, 0.22)
	cb.tween_property(c, "modulate:a", 1.0, 0.22)
	var rt := root.create_tween()
	rt.tween_interval(dur)
	rt.tween_property(root, "modulate:a", 0.0, 0.18)
	rt.tween_callback(root.queue_free)


## 이름 카드: 위아래 검은 띠가 닫히고, 이름이 크게 내려찍히고, 밑줄이 양쪽으로 뻗는다
func boss_title(name: String, sub: String, col: Color, dur: float) -> void:
	var root := _boss_fx_new()
	var vs := root.size
	for k in 2:
		var bar := ColorRect.new()
		bar.color = Color(0.0, 0.0, 0.0, 0.7)
		bar.size = Vector2(vs.x, 28)
		bar.position = Vector2(0, -28.0 if k == 0 else vs.y)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(bar)
		bar.create_tween().tween_property(bar, "position:y", 0.0 if k == 0 else vs.y - 28.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var y0 := vs.y * 0.64
	var sl := _fx_label(root, sub, 16, Color(1.0, 1.0, 1.0, 0.92), 6)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.size = Vector2(vs.x, 26)
	sl.position = Vector2(0, y0 - 34.0)
	sl.modulate.a = 0.0
	var st := sl.create_tween()
	st.tween_interval(0.25)
	st.tween_property(sl, "modulate:a", 1.0, 0.25)
	var nl := _fx_label(root, name, 56, col, 12)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nl.size = Vector2(vs.x, 70)
	nl.position = Vector2(0, y0 - 6.0)
	nl.pivot_offset = Vector2(vs.x * 0.5, 35)
	nl.scale = Vector2(2.6, 2.6)
	nl.modulate.a = 0.0
	var nt := nl.create_tween().set_parallel()
	nt.tween_property(nl, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	nt.tween_property(nl, "modulate:a", 1.0, 0.1)
	var line := ColorRect.new()
	line.color = col
	line.size = Vector2(vs.x * 0.5, 3)
	line.position = Vector2(vs.x * 0.25, y0 + 62.0)
	line.pivot_offset = Vector2(vs.x * 0.25, 1.5)
	line.scale = Vector2(0.0, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(line)
	var lt := line.create_tween()
	lt.tween_interval(0.15)
	lt.tween_property(line, "scale:x", 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var rt := root.create_tween()
	rt.tween_interval(dur)
	rt.tween_property(root, "modulate:a", 0.0, 0.35)
	rt.tween_callback(root.queue_free)


## 화면 전체가 한 번 번쩍인다 (보스 착지·단계 전환·처치)
func screen_flash(col: Color, alpha: float, dur: float) -> void:
	var f := ColorRect.new()
	f.color = Color(col.r, col.g, col.b, alpha)
	f.size = get_viewport().get_visible_rect().size
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(f)
	var t := f.create_tween()
	t.tween_property(f, "color:a", 0.0, dur)
	t.tween_callback(f.queue_free)


func hide_boss() -> void:
	boss_box.visible = false


func set_debug(text: String) -> void:
	dbg_label.text = text


func set_joystick(active: bool, base: Vector2, knob: Vector2) -> void:
	if joy.active != active or joy.knob != knob or joy.base != base:
		joy.active = active
		joy.base = base
		joy.knob = knob
		joy.queue_redraw()


# ---------- 오버레이 ----------
## menu_bg: 메뉴 화면은 메인과 같은 던전 배경(움직임 포함). 판 중 화면(일시정지, 레벨 업 등)은 false로 게임 위에 어둡게만 덮는다.
## 같은 화면을 다시 그릴 때(menu_key가 같을 때) 목록 스크롤 위치를 지킨다. 화면이 key를 바꾸고 싶으면 _begin 전에 menu_key를 정한다
var menu_key := ""
var _last_key := ""


func _begin(title: String, size: int, menu_bg: bool = true) -> VBoxContainer:
	var key := menu_key if menu_key != "" else title
	menu_key = ""
	if key == _last_key and overlay.visible:
		_keep_scroll.call_deferred(_scrolls(overlay).map(func(sc): return [sc.scroll_vertical, sc.scroll_horizontal]))
	_last_key = key
	for c in overlay.get_children():
		c.queue_free()
	cur_bg = null
	if menu_bg:
		var mb := MenuBg.new()
		if ResourceLoader.exists(TITLE_BG):
			mb.tex = load(TITLE_BG)
		mb.dim = 0.62
		mb.set_anchors_preset(Control.PRESET_FULL_RECT)
		mb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mb.process_mode = Node.PROCESS_MODE_ALWAYS
		overlay.add_child(mb)
		cur_bg = mb
	else:
		var dim := ColorRect.new()
		dim.color = Color(0.04, 0.02, 0.06, 0.78)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	overlay.add_child(box)
	var t := _label(title, size, box)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	overlay.visible = true
	_fit_screen.call_deferred(box)
	return box


## 화면 폭 맞추기: 메뉴를 다 만든 뒤 상자가 화면보다 넓으면, 가장 넓은 줄을 따라 내려가 긴 글자(다른 언어, 긴 이름)를
## 찾아 줄바꿈하거나(글) … 로 줄인다(버튼). 넘칠 때만 손대므로 한국어 화면은 그대로다.
func _fit_screen(box: Control) -> void:
	if not is_instance_valid(box) or box.is_queued_for_deletion():
		return
	# 화면 전체 폭 기준(화면 폭과 같은 띠가 있는 화면이 많아 여백을 빼면 멀쩡한 화면도 넘친다고 본다)
	var vw := get_viewport().get_visible_rect().size.x
	if box.get_combined_minimum_size().x - vw > 0.5:
		# 1단계: 정해 둔 폭보다 글이 길어 넓어진 버튼(탭, 합성 버튼 ...)은 글자를 줄여 정해 둔 폭에 맞춘다
		for bt in _fit_buttons(box):
			var fnt := bt.get_theme_font("font")
			var sz := bt.get_theme_font_size("font_size")
			var room := bt.custom_minimum_size.x - 20.0 - (34.0 if bt.icon != null else 0.0)
			while sz > 9 and fnt != null and fnt.get_string_size(bt.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > room:
				sz -= 1
			bt.add_theme_font_size_override("font_size", sz)
			if bt.get_combined_minimum_size().x > bt.custom_minimum_size.x + 1.0:
				bt.clip_text = true
				bt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				if bt.tooltip_text == "":
					bt.tooltip_text = bt.text
	for _i in 12:
		var over := box.get_combined_minimum_size().x - vw
		if over <= 0.5:
			return
		var leaf := _fit_culprit(box, box.get_combined_minimum_size().x - over)
		if leaf == null:
			return
		var w := leaf.get_combined_minimum_size().x
		var want := maxf(80.0, w - over - 2.0)
		var before := box.get_combined_minimum_size().x
		var saved := [leaf.custom_minimum_size, leaf.get("autowrap_mode"), leaf.get("clip_text"), leaf.get("text_overrun_behavior")]
		if leaf is Label:
			var lb := leaf as Label
			if lb.autowrap_mode != TextServer.AUTOWRAP_OFF and lb.custom_minimum_size.x <= want:
				return
			lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lb.custom_minimum_size.x = want
		elif leaf is Button:
			var bt := leaf as Button
			if bt.clip_text and bt.custom_minimum_size.x <= want:
				return
			bt.clip_text = true
			bt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			bt.custom_minimum_size.x = want
			if bt.tooltip_text == "":
				bt.tooltip_text = bt.text
		elif leaf is RichTextLabel:
			(leaf as RichTextLabel).custom_minimum_size.x = want
		else:
			return
		if box.get_combined_minimum_size().x >= before - 0.5:
			# 이 글자가 폭을 정하는 게 아니었다(고정 폭 패널 등): 되돌리고 멈춘다
			leaf.custom_minimum_size = saved[0]
			if leaf is Label:
				leaf.set("autowrap_mode", saved[1])
			elif leaf is Button:
				leaf.set("clip_text", saved[2])
				leaf.set("text_overrun_behavior", saved[3])
			return


## 글이 폭(w)에 들어가도록 글자 크기를 줄인다(가장 작게 lo)
func _fit_label_font(l: Label, w: float, lo: int) -> void:
	var f := l.get_theme_font("font")
	if f == null:
		return
	var sz := l.get_theme_font_size("font_size")
	while sz > lo and f.get_string_size(tr(l.text), HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
		sz -= 1
	l.add_theme_font_size_override("font_size", sz)


## 버튼 글이 폭(w)에 들어가도록 글자 크기를 줄인다(가장 작게 lo). 그래도 길면 … 로 자른다.
func _fit_btn_font(b: Button, w: float, hi: int, lo: int) -> void:
	var f := b.get_theme_font("font")
	if f == null:
		return
	var room := w - 24.0 - (34.0 if b.icon != null else 0.0)
	var sz := hi
	while sz > lo and f.get_string_size(tr(b.text), HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > room:
		sz -= 1
	b.add_theme_font_size_override("font_size", sz)
	if f.get_string_size(tr(b.text), HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > room:
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = b.text


## 정해 둔 폭(custom_minimum_size.x)보다 글 때문에 넓어진 버튼들
func _fit_buttons(root: Node) -> Array[Button]:
	var out: Array[Button] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Button:
			var b := n as Button
			if b.custom_minimum_size.x > 0.0 and b.text != "" and not b.clip_text and b.get_combined_minimum_size().x > b.custom_minimum_size.x + 1.0:
				out.append(b)
		for ch in n.get_children():
			stack.push_back(ch)
	return out


## limit보다 넓은 c 안에서, 폭을 결정하는 글자 노드를 찾는다(스크롤 안은 보지 않는다)
func _fit_culprit(c: Control, limit: float) -> Control:
	var guard := 0
	while guard < 40:
		guard += 1
		if c is Label or c is Button or c is RichTextLabel:
			return c
		if c is ScrollContainer:
			return null
		var cw := c.get_combined_minimum_size().x
		var best: Control = null
		var bw := -1.0
		# 가로줄(HBox, 격자)에서는 정해 둔 폭보다 글 때문에 가장 많이 넓어진 칸을 먼저 본다(없으면 가장 넓은 칸)
		var row := c is HBoxContainer or c is GridContainer
		var bscore := 0.5
		for ch in c.get_children():
			if ch is Control and (ch as Control).visible and not ch.is_queued_for_deletion() and not (ch as Control).top_level and not (ch is ScrollContainer):
				var w := (ch as Control).get_combined_minimum_size().x
				var grown := w - (ch as Control).custom_minimum_size.x
				if row and grown > bscore:
					bscore = grown
					bw = w
					best = ch
		if best == null:
			for ch in c.get_children():
				if ch is Control and (ch as Control).visible and not ch.is_queued_for_deletion() and not (ch as Control).top_level:
					var w := (ch as Control).get_combined_minimum_size().x
					if w > bw and not (ch is ScrollContainer):
						bw = w
						best = ch
		if best == null:
			return null
		limit = bw - (cw - limit)
		c = best
	return null


func _scrolls(root: Node) -> Array:
	var out: Array = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_front()
		if n is ScrollContainer and not n.is_queued_for_deletion():
			out.append(n)
		for ch in n.get_children():
			if not ch.is_queued_for_deletion():
				stack.append(ch)
	return out


## 새로 그린 목록에 예전 스크롤 위치를 넣는다. 크기가 정해질 때(스크롤 막대 changed) 한 번 더 넣어 첫 프레임부터 그 자리다
func _keep_scroll(vals: Array) -> void:
	var cur := _scrolls(overlay)
	for i in mini(vals.size(), cur.size()):
		var sc: ScrollContainer = cur[i]
		var v: int = vals[i][0]
		var h: int = vals[i][1]
		if v == 0 and h == 0:
			continue
		var apply := func():
			if is_instance_valid(sc):
				sc.scroll_vertical = v
				sc.scroll_horizontal = h
		apply.call()
		sc.get_v_scroll_bar().changed.connect(apply, CONNECT_ONE_SHOT)
		sc.get_h_scroll_bar().changed.connect(apply, CONNECT_ONE_SHOT)


## 고른 줄이 보이게 목록을 내린다. 크기가 정해진 뒤(두 프레임 뒤)에야 위치를 알 수 있다
func _show_row(sc: ScrollContainer, row: Control) -> void:
	for i in 2:
		await get_tree().process_frame
	if is_instance_valid(sc) and is_instance_valid(row):
		sc.ensure_control_visible(row)


## 반복 트윈을 지금 시각에 맞춰 시작한다(화면을 다시 그려도 숨쉬기·빛이 처음부터 다시 시작하지 않는다)
static func _sync_loop(tw: Tween, period: float) -> void:
	tw.custom_step(fmod(Time.get_ticks_msec() / 1000.0, period))


## 메인 화면 그림: 파일이 있으면 배경(title_bg)을 깔고 글자 제목을 로고(title_logo)로 바꾼다
const TITLE_BG := "res://assets/title_bg.png"
const TITLE_LOGO := "res://assets/title_logo.png"


func _title_art(box: VBoxContainer) -> void:
	var mb := cur_bg as MenuBg
	if mb and is_instance_valid(mb):
		mb.dim = 0.4
		mb.main = true
	if ResourceLoader.exists(TITLE_LOGO):
		var title := box.get_child(0) as Label
		var logo := TextureRect.new()
		logo.texture = load(TITLE_LOGO)
		logo.custom_minimum_size = Vector2(255, 85)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		box.add_child(logo)
		box.move_child(logo, 0)
		if title:
			title.queue_free()


func hide_overlay() -> void:
	overlay.visible = false
	if hud_hidden:
		hud_hidden = false
		hud.visible = true
	choice_count = 0
	pick_cb = Callable()
	for c in overlay.get_children():
		c.queue_free()


func _cards(box: VBoxContainer, items: Array, h: float = 290.0) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var vw := get_viewport().get_visible_rect().size.x
	var n := maxi(items.size(), 1)
	var w := clampf((vw - 60.0 - 14.0 * (n - 1)) / n, 180.0, 290.0)
	for i in items.size():
		var b := _card(items[i], i)
		b.custom_minimum_size = Vector2(w, h)
		row.add_child(b)
	choice_count = items.size()


func _card(c: Dictionary, idx: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(200, 250)
	b.focus_mode = Control.FOCUS_NONE
	var tag: String = c.get("tag", "")
	var border: Color = Color(0.25, 0.63, 0.94)
	if tag == "new":
		border = Color(1.0, 0.54, 0.16)
	elif tag == "evo":
		border = Color(1.0, 0.86, 0.3)
	# 카드 프레임: 아틀라스 9-slice (ui_card_0 회색, 1 파랑, 2 금색, 3 주황)
	var card := "ui_card_1"
	if tag == "new":
		card = "ui_card_3"
	elif tag == "evo" or tag == "sel":
		card = "ui_card_2"
	elif tag == "" or tag == "locked":
		card = "ui_card_0"
	for st in ["normal", "hover", "pressed"]:
		if atlas.has_frame(card):
			var tb := StyleBoxTexture.new()
			tb.texture = atlas.texture
			tb.region_rect = atlas.region(card)
			tb.set_texture_margin_all(9.0)
			tb.set_content_margin_all(12.0)
			tb.modulate_color = Color(1.25, 1.2, 1.1) if st == "hover" else (Color(0.85, 0.85, 0.9) if st == "pressed" else Color.WHITE)
			b.add_theme_stylebox_override(st, tb)
			continue
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.14, 0.22) if st != "hover" else Color(0.22, 0.19, 0.3)
		sb.set_border_width_all(3)
		sb.border_color = border if st != "hover" else Color(0.97, 0.82, 0.25)
		b.add_theme_stylebox_override(st, sb)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10
	v.offset_right = -10
	v.offset_top = 14
	v.offset_bottom = -10
	v.add_theme_constant_override("separation", 10)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)

	# 기술 카드: 위에 장면 그림, 아이콘은 이름 옆에 작게
	var art_path: String = c.get("art", "")
	var has_art := art_path != "" and ResourceLoader.exists(art_path)
	if has_art:
		v.add_theme_constant_override("separation", 4)
		b.clip_contents = true
		var frame := Panel.new()
		var fs_box := StyleBoxFlat.new()
		fs_box.bg_color = Color(0, 0, 0, 0.6)
		fs_box.set_border_width_all(2)
		fs_box.border_color = Color(1.0, 0.86, 0.3) if tag == "evo" else Color(0.45, 0.4, 0.55)
		frame.add_theme_stylebox_override("panel", fs_box)
		frame.custom_minimum_size = Vector2(0, 100)
		frame.clip_contents = true
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art := TextureRect.new()
		art.texture = load(art_path)
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.offset_left = 2
		art.offset_top = 2
		art.offset_right = -2
		art.offset_bottom = -2
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if tag == "evo":
			art.modulate = Color(1.15, 1.08, 0.9)
		frame.add_child(art)
		v.add_child(frame)
	var icon := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = atlas.texture
	at.region = atlas.region(c["icon"])
	icon.texture = at
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(40, 40) if has_art else Vector2(64, 64)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = c.get("color", Color.WHITE)
	if tag == "locked":
		icon.modulate = Color(0.25, 0.25, 0.3)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm: Label
	if has_art:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(row)
		row.add_child(icon)
		nm = _label(c["title"], 14, row)
		nm.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	else:
		v.add_child(icon)
		nm = _label(c["title"], 14, v)
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	var ds := _label(c["desc"], 10 if has_art else 12, v)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ds.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if c.has("foot"):
		var ft := _label(c["foot"], 10, v)
		ft.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ft.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	if c.has("evo_line"):
		var el := _label("★ " + String(c["evo_line"]), 9, v)
		el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		el.add_theme_color_override("font_color", Color(1.0, 0.8, 0.35))
	b.pressed.connect(func(): pick(idx))
	return b


func pick(idx: int) -> void:
	if idx < 0 or idx >= choice_count or not pick_cb.is_valid():
		return
	var cb := pick_cb
	hide_overlay()
	cb.call(idx)


func _atlas_tex(name: String) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = atlas.texture
	at.region = atlas.region(name)
	return at


## 메뉴 버튼. primary면 크고 강조된 버튼(진홍 판 + 금 테두리)
func _menu_btn(parent: Node, text: String, cb: Callable, primary: bool = false, width: float = 300.0, icon_id: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 58 if primary else 44)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 26 if primary else 20)
	style_btn(b, "primary" if primary else "normal")
	if primary:
		b.set_meta("ui_snd", "ui_confirm")
		b.add_theme_color_override("font_color", Color(1.0, 0.92, 0.6))
		b.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.85))
	if icon_id != "" and atlas.has_frame(icon_id):
		b.icon = _atlas_tex(icon_id)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", 28)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func(): cb.call())
	parent.add_child(b)
	return b


## ---------- 버튼 그림 (tools/make_ui_buttons.py → assets/ui/btn_<종류>_<상태>.png) ----------
const BTN_DIR := "res://assets/ui/"
const BTN_STATES := ["normal", "hover", "pressed", "disabled"]
static var _btn_cache := {}


## kind: normal | primary | tab. 그림이 없으면 null(기본 모양).
static func btn_style(kind: String, state: String) -> StyleBox:
	var key := kind + "_" + state
	if _btn_cache.has(key):
		return _btn_cache[key]
	var path := BTN_DIR + "btn_%s_%s.png" % [kind, state]
	var sb: StyleBox = null
	if ResourceLoader.exists(path):
		var t := StyleBoxTexture.new()
		t.texture = load(path)
		t.set_texture_margin_all(12.0 if kind != "tab" else 8.0)
		t.content_margin_left = 16.0
		t.content_margin_right = 16.0
		t.content_margin_top = 9.0 if state == "pressed" else 7.0
		t.content_margin_bottom = 7.0 if state == "pressed" else 9.0
		sb = t
	_btn_cache[key] = sb
	return sb


## 버튼 하나에 그림 판을 입힌다(테마 기본과 다른 종류일 때).
static func style_btn(b: Button, kind: String) -> void:
	for st in BTN_STATES:
		var sb := btn_style(kind, st)
		if sb:
			b.add_theme_stylebox_override(st, sb)
	var hp := btn_style(kind, "pressed")
	if hp:
		b.add_theme_stylebox_override("hover_pressed", hp)


## 좁은 버튼: 글자 옆 여백을 줄인다
static func _tight(b: Button, pad: float = 7.0) -> void:
	for st in BTN_STATES + ["hover_pressed"]:
		var sb := b.get_theme_stylebox(st)
		if sb:
			var x := sb.duplicate() as StyleBox
			x.content_margin_left = pad
			x.content_margin_right = pad
			b.add_theme_stylebox_override(st, x)


## 창 테마: 따로 꾸미지 않은 모든 버튼이 던전 풍 판을 쓴다(main.apply_lang이 부른다).
static func apply_button_theme(th: Theme) -> void:
	for st in BTN_STATES:
		var sb := btn_style("normal", st)
		if sb:
			th.set_stylebox(st, "Button", sb)
	var hp := btn_style("normal", "pressed")
	if hp:
		th.set_stylebox("hover_pressed", "Button", hp)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", Color(0.95, 0.88, 0.72))
	th.set_color("font_hover_color", "Button", Color(1.0, 0.96, 0.8))
	th.set_color("font_pressed_color", "Button", Color(1.0, 0.84, 0.42))
	th.set_color("font_hover_pressed_color", "Button", Color(1.0, 0.88, 0.5))
	th.set_color("font_disabled_color", "Button", Color(0.55, 0.52, 0.5))
	th.set_color("font_outline_color", "Button", Color(0.06, 0.04, 0.05))
	th.set_constant("outline_size", "Button", 4)


## 안내 문구: 화면 맨 위 가운데에 떠 있는 띠(레이아웃 밖이라 문구가 생기거나 없어져도 화면이 밀리지 않는다). 2.4초 뒤 사라진다
func _msg(_box: Node, msg: String) -> void:
	if msg == "":
		return
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.04, 0.04, 0.92)
	sb.border_color = Color(0.85, 0.45, 0.3, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pc.add_theme_stylebox_override("panel", sb)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.set_anchors_preset(Control.PRESET_CENTER_TOP)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.offset_top = 6
	var m := _label(msg, 15, pc)
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m.add_theme_color_override("font_color", Color(1.0, 0.7, 0.55))
	overlay.add_child.call_deferred(pc)
	# 2.4초 보인 뒤 서서히 사라진다(제목을 계속 가리지 않게)
	pc.tree_entered.connect(func():
		var tw := pc.create_tween()
		tw.tween_interval(2.4)
		tw.tween_property(pc, "modulate:a", 0.0, 0.5), CONNECT_ONE_SHOT)


## 메인 화면. info: {char_name, char_icon, char_color, hero_atlas, hero_frames, hero_ms, spirit_name, spirit_color, gold, ach, n_heroes}
## cb: {start, chars, prev, next, spirits, shop, ach, settings, weapons, gear, daily}
## (2026-12-11 새 디자인) 가운데 받침대 위에 판 중과 같은 주인공 그림(전신, 숨 쉬기 동작)을 크게 세우고,
## 양옆 화살표로 영웅을 바꾸며, 메뉴는 양쪽 세로 타일로 둔다.
## 메인 화면: 이름판 줄(영웅 이름·칭호·정령)이나 출석 문구가 늘어 게임 시작 버튼이 화면 아래로 밀리면
## 넘친 만큼 영웅 무대를 줄인다(2026-12-16 폰에서 버튼 아래가 잘림). 화면 아래 여백 MAIN_BOTTOM.
const MAIN_BOTTOM := 16.0
func _fit_main(sb: Control, st: Control) -> void:
	for _i in 3:
		await get_tree().process_frame
		if not is_instance_valid(sb) or not is_instance_valid(st):
			return
		var over := sb.get_global_rect().end.y - (get_viewport().get_visible_rect().size.y - MAIN_BOTTOM)
		if over <= 0.5:
			return
		st.custom_minimum_size.y = maxf(120.0, st.custom_minimum_size.y - over)


func main_menu(info: Dictionary, cb: Dictionary) -> void:
	var box := _begin("던전 챔피언", 48)
	box.add_theme_constant_override("separation", 2)
	_title_art(box)
	var mb := cur_bg as MenuBg
	if mb and is_instance_valid(mb):
		mb.dim = 0.62
	var notice: String = info.get("notice", "")
	var sub := _label("★ " + notice if notice != "" else "", 14, box)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_color", Color(0.5, 1.0, 0.55))
	sub.visible = notice != ""
	var vp := get_viewport().get_visible_rect().size

	# 가운데 줄: 왼쪽 메뉴 타일 | 영웅 무대 | 오른쪽 메뉴 타일
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(minf(vp.x - 40.0, 1180.0), 0)
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var lcol := VBoxContainer.new()
	lcol.alignment = BoxContainer.ALIGNMENT_CENTER
	lcol.add_theme_constant_override("separation", 8)
	row.add_child(lcol)
	_tile(lcol, "무기고", "icon_slash", cb["weapons"])
	_tile(lcol, "대장간", "icon_hammer", cb["gear"])
	_tile(lcol, TranslationServer.translate("도감  (%s)") % info.get("codex", "0%"), "icon_ult_scroll_0", cb["codex"])
	var spt := _tile(lcol, "???" if info.get("spirit_unknown", false) else "정령", "icon_spirit_wind", cb["spirits"])
	spt.disabled = info.get("spirit_unknown", false)

	# 영웅 무대
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.add_theme_constant_override("separation", 0)
	row.add_child(mid)
	var stage_row := HBoxContainer.new()
	stage_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stage_row.add_theme_constant_override("separation", 0)
	mid.add_child(stage_row)
	var many := int(info.get("n_heroes", 1)) > 1
	var pb := _arrow_btn("◀", cb.get("prev", Callable()))
	pb.visible = many
	stage_row.add_child(pb)
	var st := HeroStage.new()
	st.at = info.get("hero_atlas", atlas)
	st.frames = info.get("hero_frames", [])
	st.ms = info.get("hero_ms", [200.0])
	st.tint = info.get("char_color", Color.WHITE)
	st.art = info.get("hero_art")
	st.custom_minimum_size = Vector2(300, minf(300.0, vp.y - 330.0))
	st.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if st.art != null else CanvasItem.TEXTURE_FILTER_NEAREST
	st.mouse_filter = Control.MOUSE_FILTER_STOP
	st.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			cb["chars"].call())
	stage_row.add_child(st)
	var nb := _arrow_btn("▶", cb.get("next", Callable()))
	nb.visible = many
	stage_row.add_child(nb)
	# 이름판: 직업 이름 + 영웅 이름·칭호 + 숙련도 + 정령
	var plate := PanelContainer.new()
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.09, 0.06, 0.05, 0.88)
	ps.border_color = Color(0.85, 0.66, 0.3)
	ps.set_border_width_all(2)
	ps.border_width_top = 3
	ps.set_corner_radius_all(10)
	ps.content_margin_left = 18
	ps.content_margin_right = 18
	ps.content_margin_top = 2
	ps.content_margin_bottom = 4
	plate.add_theme_stylebox_override("panel", ps)
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mid.add_child(plate)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 0)
	plate.add_child(pv)
	var cn := _label(info["char_name"], 22, pv)
	cn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cn.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	cn.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
	cn.add_theme_constant_override("outline_size", 5)
	var line := TranslationServer.translate("숙련도 Lv%d") % int(info.get("mastery", 1))
	var hero: String = info.get("hero", "")
	if hero != "":
		line = hero + "  ·  " + line
	var ttl: String = info.get("title", "")
	if ttl != "":
		line = "《%s》 " % ttl + line
	var ml := _label(line, 12, pv)
	ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ml.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	if not info.get("spirit_unknown", false):
		var sn := _label(TranslationServer.translate("정령: ") + info["spirit_name"], 12, pv)
		sn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sn.add_theme_color_override("font_color", info["spirit_color"])
	# 영웅 선택 버튼: 금빛 리본 모양
	var hb := Button.new()
	hb.text = "⚔  " + tr("영웅 선택") + "  ⚔"
	hb.focus_mode = Control.FOCUS_NONE
	hb.custom_minimum_size = Vector2(230, 40)
	hb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hb.add_theme_font_size_override("font_size", fs(15))
	for stn in ["normal", "hover", "pressed"]:
		var x := StyleBoxFlat.new()
		x.bg_color = Color(0.32, 0.2, 0.06) if stn == "normal" else (Color(0.45, 0.3, 0.08) if stn == "hover" else Color(0.22, 0.13, 0.04))
		x.border_color = Color(1.0, 0.82, 0.38)
		x.set_border_width_all(2)
		x.corner_radius_top_left = 4
		x.corner_radius_top_right = 4
		x.corner_radius_bottom_left = 18
		x.corner_radius_bottom_right = 18
		x.shadow_color = Color(1.0, 0.7, 0.2, 0.35)
		x.shadow_size = 6
		hb.add_theme_stylebox_override(stn, x)
	hb.add_theme_color_override("font_color", Color(1.0, 0.92, 0.6))
	hb.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.85))
	hb.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
	hb.add_theme_constant_override("outline_size", 4)
	hb.pressed.connect(func(): cb["chars"].call())
	var hbw := CenterContainer.new()
	hbw.add_child(hb)
	mid.add_child(hbw)

	var rcol := VBoxContainer.new()
	rcol.alignment = BoxContainer.ALIGNMENT_CENTER
	rcol.add_theme_constant_override("separation", 8)
	row.add_child(rcol)
	_tile(rcol, "상점", "icon_gold", cb["shop"])
	var dn: int = info.get("daily_ready", 0)
	var db := _tile(rcol, "임무 · 출석", "icon_time", cb["daily"])
	if dn > 0:
		_badge(db)
	_tile(rcol, TranslationServer.translate("업적  (%s)") % info["ach"], "icon_kills", cb["ach"])
	var cht := _tile(rcol, "도전", "icon_might", cb["challenge"])
	if info.get("challenge_ready", false):
		_badge(cht)

	# 아래: 출정 버튼 (빛이 천천히 숨 쉰다)
	var sb := _menu_btn(box, "게임 시작", cb["start"], true, 380)
	sb.custom_minimum_size = Vector2(380, 56)
	sb.add_theme_font_size_override("font_size", 28)
	var pt := sb.create_tween().set_loops()
	pt.tween_property(sb, "modulate", Color(1.18, 1.1, 1.0), 0.9).set_trans(Tween.TRANS_SINE)
	pt.tween_property(sb, "modulate", Color.WHITE, 0.9).set_trans(Tween.TRANS_SINE)
	_sync_loop(pt, 1.8)
	_fit_main(sb, st)

	# 오른쪽 위: 골드 + 설정
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top.position = Vector2(-250, 10)
	top.custom_minimum_size = Vector2(240, 44)
	top.alignment = BoxContainer.ALIGNMENT_END
	top.add_theme_constant_override("separation", 8)
	overlay.add_child(top)
	var gp := PanelContainer.new()
	var gs := _frame_style()
	gs.set_content_margin_all(6)
	gs.content_margin_left = 10
	gs.content_margin_right = 12
	gp.add_theme_stylebox_override("panel", gs)
	top.add_child(gp)
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 6)
	gp.add_child(gh)
	if atlas.has_frame("icon_gold"):
		var gi := TextureRect.new()
		gi.texture = _atlas_tex("icon_gold")
		gi.custom_minimum_size = Vector2(24, 24)
		gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gh.add_child(gi)
	var gl := _label("%dG" % int(info["gold"]), 17, gh)
	gl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
	var setb := Button.new()
	setb.custom_minimum_size = Vector2(44, 44)
	setb.focus_mode = Control.FOCUS_NONE
	setb.tooltip_text = tr("설정")
	if atlas.has_frame("ui_btn_settings_0"):
		setb.icon = _atlas_tex("ui_btn_settings_0")
		setb.expand_icon = true
		for stn in ["normal", "hover", "pressed"]:
			setb.add_theme_stylebox_override(stn, StyleBoxEmpty.new())
	else:
		setb.text = tr("설정")
	setb.pressed.connect(func(): cb["settings"].call())
	top.add_child(setb)


## 메인 메뉴 타일: 큰 아이콘 + 이름 (세로)
func _tile(parent: Node, text: String, icon_id: String, cb: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(178, 74)
	style_btn(b, "normal")
	b.pressed.connect(func(): cb.call())
	parent.add_child(b)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	if atlas.has_frame(icon_id):
		var ic := TextureRect.new()
		ic.texture = _atlas_tex(icon_id)
		ic.custom_minimum_size = Vector2(34, 34)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(ic)
	var l := _label(text, 14, v)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Color(0.95, 0.88, 0.72))
	# 글이 칸보다 길면(다른 언어) 글자를 줄인다. 예전엔 칸 밖, 화면 밖으로 삐져나갔다.
	var fnt := l.get_theme_font("font")
	var sz := fs(14)
	while sz > 9 and fnt != null and fnt.get_string_size(tr(text), HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > b.custom_minimum_size.x - 12.0:
		sz -= 1
	l.add_theme_font_size_override("font_size", sz)
	return b


## 영웅 바꾸기 화살표
func _arrow_btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(52, 72)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 26)
	b.flat = true
	b.add_theme_color_override("font_color", Color(1.0, 0.82, 0.38))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.7))
	b.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
	b.add_theme_constant_override("outline_size", 6)
	b.pressed.connect(func():
		if cb.is_valid():
			cb.call())
	return b


## 메인 화면 영웅 무대: 빛나는 받침대 + 뒤쪽 빛줄기 + 판 중과 같은 주인공 그림(정수 배율, 숨 쉬기 동작)
class HeroStage extends Control:
	var at: AtlasData
	var art: Texture2D  # 메인 화면 전신 그림(있으면 스프라이트 대신)
	var frames: Array = []
	var ms: Array = [200.0]
	var tint := Color.WHITE
	var t := 0.0

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y - 20.0)
		# 뒤쪽 빛줄기(천천히 돈다)
		for k in 10:
			var a := t * 0.15 + TAU * k / 10.0
			var d1 := Vector2.from_angle(a - 0.07)
			var d2 := Vector2.from_angle(a + 0.07)
			var o := c - Vector2(0, size.y * 0.42)
			draw_colored_polygon(PackedVector2Array([o, o + d1 * size.y * 0.55, o + d2 * size.y * 0.55]), Color(1.0, 0.8, 0.4, 0.05))
		# 받침대: 겹친 타원 빛
		var pr := minf(130.0, size.x * 0.43)
		for k in 6:
			draw_set_transform(c, 0.0, Vector2(1.0, 0.26))
			draw_circle(Vector2.ZERO, pr * (1.0 - k * 0.14), Color(1.0, 0.72, 0.3, 0.05 + 0.035 * k + 0.02 * sin(t * 2.0)))
		draw_set_transform(c, 0.0, Vector2(1.0, 0.26))
		draw_arc(Vector2.ZERO, pr, 0.0, TAU, 64, Color(1.0, 0.85, 0.45, 0.7), 3.0 if pr > 80.0 else 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if art != null:
			var asz := art.get_size()
			var k := minf((size.y - 16.0) / asz.y, (size.x - 10.0) / asz.x)
			var ad := asz * k
			draw_set_transform(c, 0.0, Vector2(1.0, 0.3))
			draw_circle(Vector2.ZERO, ad.x * 0.3, Color(0, 0, 0, 0.45))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var bob := roundf(sin(t * 2.2) * 2.0)
			draw_texture_rect(art, Rect2(Vector2(c.x - ad.x * 0.5, c.y - ad.y + 6.0 + bob), ad), false, tint)
			return
		if at == null or frames.is_empty():
			return
		var cyc := 0.0
		for f in frames.size():
			cyc += float(ms[f % ms.size()])
		var tt := fmod(t * 1000.0, maxf(cyc, 1.0))
		var idx := 0
		for f in frames.size():
			tt -= float(ms[f % ms.size()])
			if tt < 0.0:
				idx = f
				break
		var r: Rect2 = at.region(String(frames[idx]))
		if r.size.y <= 0.0:
			return
		var sc := maxf(1.0, floorf(minf((size.y - 24.0) / r.size.y, (size.x - 20.0) / r.size.x)))
		var dst := r.size * sc
		# 그림자
		draw_set_transform(c, 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, dst.x * 0.32, Color(0, 0, 0, 0.45))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_texture_rect_region(at.texture, Rect2(Vector2(roundf(c.x - dst.x * 0.5), roundf(c.y - dst.y + 6.0)), dst), r, tint)


## 왼쪽 위 뒤로 가기 버튼(모든 메뉴 화면). 아래쪽 버튼이 화면 밖으로 잘리지 않게 위로 올렸다.
func _back_btn(cb: Callable) -> Button:
	var b := Button.new()
	b.text = "◀ " + tr("돌아가기")
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(150, 44)
	b.add_theme_font_size_override("font_size", 18)
	b.set_meta("ui_snd", "ui_back")
	b.set_anchors_preset(Control.PRESET_TOP_LEFT)
	b.position = Vector2(10, 8)
	b.pressed.connect(func(): cb.call())
	overlay.add_child(b)
	_tight(b, 10.0)
	return b


## 테두리 판(영웅 카드, 골드 표시): 어두운 판 + 청동 테두리 + 그림자
func _frame_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.075, 0.07, 0.9)
	sb.set_border_width_all(3)
	sb.border_color = Color(0.62, 0.46, 0.24)
	sb.set_corner_radius_all(3)
	sb.set_content_margin_all(12)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	return sb


## 버튼 오른쪽 위에 깜박이는 빨간 점(받을 보상이 있다)
func _badge(b: Control) -> void:
	var dot := ColorRect.new()
	dot.color = Color(1.0, 0.25, 0.2)
	dot.custom_minimum_size = Vector2(10, 10)
	dot.size = Vector2(10, 10)
	dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	dot.position = Vector2(-14, 4)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(dot)
	var t := dot.create_tween().set_loops()
	t.tween_property(dot, "modulate:a", 0.3, 0.5)
	t.tween_property(dot, "modulate:a", 1.0, 0.5)
	_sync_loop(t, 1.0)


## 직업 선택: 왼쪽 목록, 오른쪽 상세(정보 칸 + 기술 칸). rows: [{name, locked, sel, cost, icon, color, sub, detail, skills(BBCode)}]
## 목록을 누르면 on_view(i), 아래 버튼은 on_confirm(view)
## opts(스테이지, 정령 화면이 같은 틀을 쓴다): {title, confirm, lock_text, note, extra:[글자, 콜백, 비활성]}
func char_select(rows: Array, view: int, gold: int, start_mode: bool, msg: String,
		on_view: Callable, on_confirm: Callable, on_back: Callable, opts: Dictionary = {}) -> void:
	var box := _begin(tr(opts.get("title", "출정 - 직업 선택" if start_mode else "직업")), 30)
	var g := _label(tr(opts["note"]) if opts.has("note") else TranslationServer.translate("보유 골드: %dG") % gold, 15, box)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	_msg(box, msg)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	# 목록 (많으면 스크롤)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	var lscroll: ScrollContainer = null
	if rows.size() > 6:
		lscroll = ScrollContainer.new()
		lscroll.custom_minimum_size = Vector2(262, 350)
		lscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		row.add_child(lscroll)
		lscroll.add_child(list)
	else:
		row.add_child(list)
	for k in rows.size():
		var r: Dictionary = rows[k]
		var b := Button.new()
		b.text = ("★ " if r["sel"] else "") + TranslationServer.translate(r["name"]) + (("   %dG" % r["cost"] if not opts.has("lock_text") else "") if r["locked"] else "")
		b.custom_minimum_size = Vector2(230, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", fs(17))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if r["locked"]:
			b.icon = _atlas_tex("ui_lock") if atlas.has_frame("ui_lock") else null
			b.modulate = Color(0.75, 0.75, 0.8)
		# 긴 이름(스테이지, 다른 언어)이 목록을 넓혀 화면 밖으로 밀던 문제: 글자를 줄여 칸에 맞추고, 그래도 길면 …
		var bfont := b.get_theme_font("font")
		var bsz := fs(17)
		var broom := 230.0 - 24.0 - (30.0 if b.icon != null else 0.0)
		while bsz > fs(12) and bfont != null and bfont.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, bsz).x > broom:
			bsz -= 1
		b.add_theme_font_size_override("font_size", bsz)
		if bfont != null and bfont.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, bsz).x > broom:
			b.clip_text = true
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			b.tooltip_text = b.text
		var sb: StyleBox = _tex_style("ui_row_1" if k == view else "ui_row_0", 9.0, 10.0)
		if sb == null:
			var fb := StyleBoxFlat.new()
			fb.bg_color = Color(0.22, 0.18, 0.3, 0.95) if k == view else Color(0.1, 0.08, 0.16, 0.85)
			fb.set_border_width_all(3 if k == view else 1)
			fb.border_color = Color(0.97, 0.82, 0.25) if k == view else Color(0.35, 0.32, 0.45)
			fb.set_content_margin_all(10)
			sb = fb
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, sb)
		var idx := k
		b.pressed.connect(func(): on_view.call(idx))
		list.add_child(b)
		if lscroll != null and k == view:
			var lb := b
			_show_row.call_deferred(lscroll, lb)
	# 상세
	var r: Dictionary = rows[view]
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(630, 300)
	var ps: StyleBox = _tex_style("ui_panel", 14.0, 16.0)
	if ps != null:
		# 돌 무늬가 글자를 가리지 않게 테두리만 쓰고 안쪽은 어두운 단색
		(ps as StyleBoxTexture).draw_center = false
		var inner := ColorRect.new()
		inner.color = Color(0.1, 0.08, 0.16, 0.94)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.show_behind_parent = true
		panel.add_child(inner)
	if ps == null:
		var fp := StyleBoxFlat.new()
		fp.bg_color = Color(0.1, 0.08, 0.16, 0.9)
		fp.set_border_width_all(2)
		fp.border_color = Color(0.45, 0.38, 0.25)
		fp.set_content_margin_all(14)
		ps = fp
	panel.add_theme_stylebox_override("panel", ps)
	row.add_child(panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	panel.add_child(pv)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	pv.add_child(head)
	if r.has("hero_frames") and not (r["hero_frames"] as Array).is_empty():
		# 판 중과 같은 주인공 그림 (메인 화면과 같은 무대)
		var hs := HeroStage.new()
		hs.at = r["hero_atlas"]
		hs.frames = r["hero_frames"]
		hs.ms = r.get("hero_ms", [200.0])
		hs.tint = Color.WHITE if not r["locked"] else Color(0.15, 0.15, 0.2)
		hs.art = r.get("hero_art")
		hs.custom_minimum_size = Vector2(110, 104)
		hs.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if hs.art != null else CanvasItem.TEXTURE_FILTER_NEAREST
		hs.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(hs)
	else:
		var ic := TextureRect.new()
		ic.texture = _atlas_tex(r["icon"])
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.custom_minimum_size = Vector2(72, 72)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.modulate = r["color"] if not r["locked"] else Color(0.3, 0.3, 0.35)
		head.add_child(ic)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hv)
	var nm := _label(r["name"], 26, hv)
	nm.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	var sub := _label(r["sub"], 15, hv)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size = Vector2(500, 0)
	# 언어에 따라 글이 길어질 수 있어 상세 칸은 스크롤된다
	var csc := ScrollContainer.new()
	csc.custom_minimum_size = Vector2(600, 220)
	csc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pv.add_child(csc)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	csc.add_child(cols)
	var det := _label(r["detail"], 11, cols)
	det.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det.custom_minimum_size = Vector2(270, 0)
	det.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var skl := RichTextLabel.new()
	skl.bbcode_enabled = true
	skl.fit_content = true
	skl.scroll_active = false
	skl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skl.custom_minimum_size = Vector2(300, 0)
	skl.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	skl.add_theme_font_size_override("normal_font_size", fs(11))
	skl.add_theme_color_override("default_color", Color(0.91, 0.88, 0.78))
	skl.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.11))
	skl.add_theme_constant_override("outline_size", 4)
	skl.text = r.get("skills", "")
	cols.add_child(skl)
	choice_count = rows.size()
	pick_cb = func(i: int): on_view.call(i)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	box.add_child(btns)
	_back_btn(on_back)
	if opts.has("extra"):  # [글자, 콜백, 비활성]
		var ex: Array = opts["extra"]
		var eb := _menu_btn(btns, tr(ex[0]), ex[1], false, 220)
		eb.disabled = ex[2]
	var ctext := ""
	if r["locked"]:
		ctext = tr(opts["lock_text"]) if opts.has("lock_text") else TranslationServer.translate("해금  %dG") % r["cost"]
	elif opts.has("confirm"):
		ctext = tr(opts["confirm"])
	elif start_mode:
		ctext = "이 직업으로 출정 →"
	else:
		ctext = "선택됨" if r["sel"] else "이 직업 선택"
	var cb := _menu_btn(btns, ctext, func(): on_confirm.call(view), true, 300)
	cb.disabled = (r["locked"] and (opts.has("lock_text") or gold < int(r["cost"]))) or (not start_mode and r["sel"])


## rows: [{title, desc, icon, color, tag}]. sel: {name, level, cost(-1이면 MAX)}
## 정령 메뉴. sel: {count(계약 수), none(데려가지 않음)}. on_none: 정령 없이 출정
func spirit_select(rows: Array, gold: int, start_mode: bool, msg: String, sel: Dictionary,
		on_pick: Callable, on_none: Callable, on_back: Callable, _on_go: Callable) -> void:
	var box := _begin(tr("정령"), 30)
	var g := _label(tr("정령은 던전에서 아주 드물게 만난다. 대화하고 계약하면 영원히 함께하고, 다시 만나면 레벨이 오른다."), 14, box)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g.custom_minimum_size = Vector2(820, 0)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.modulate = Color(1, 1, 1, 0.75)
	_msg(box, msg)
	_cards(box, rows)
	pick_cb = func(i: int): on_pick.call(i)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	box.add_child(btns)
	var nb := _menu_btn(btns, tr("데려가지 않기") + (" ★" if sel["none"] else ""), on_none, false, 260)
	nb.disabled = sel["none"]
	_back_btn(on_back)


## values: {sfx, bgm, vibrate, shake, numbers}. 값이 바뀌면 on_change(key, value)
func settings(values: Dictionary, on_change: Callable, on_back: Callable) -> void:
	var box := _begin("설정", 30)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(grid)
	for item in [["sfx", "효과음"], ["bgm", "배경음"]]:
		var key: String = item[0]
		_label(item[1], 16, grid)
		var sl := HSlider.new()
		sl.min_value = 0.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(values[key])
		sl.custom_minimum_size = Vector2(320, 36)
		sl.focus_mode = Control.FOCUS_NONE
		sl.value_changed.connect(func(v: float): on_change.call(key, v))
		grid.add_child(sl)
	for item in [["vibrate", "진동"], ["shake", "화면 흔들림"], ["numbers", "데미지 숫자"], ["ult_auto", "궁극기 자동 발동"], ["skill_auto", "기술 자동 사용"]]:
		var key: String = item[0]
		_label(item[1], 16, grid)
		var cb := CheckButton.new()
		cb.button_pressed = bool(values[key])
		cb.focus_mode = Control.FOCUS_NONE
		cb.text = "켜짐" if cb.button_pressed else "꺼짐"
		cb.toggled.connect(func(on: bool):
			cb.text = "켜짐" if on else "꺼짐"
			on_change.call(key, on))
		grid.add_child(cb)
	_label("언어 / Language", 16, grid)
	var ob := OptionButton.new()
	ob.focus_mode = Control.FOCUS_NONE
	ob.add_theme_font_size_override("font_size", fs(14))
	var cur := Main.LANGS.find(str(values.get("lang", "auto")))
	for k in Main.LANGS.size():
		var nm: String = Main.LANG_NAMES[k]
		if k == 0:
			nm = tr("자동") + " (" + Main.LANG_NAMES[Main.LANGS.find(Main.lang_code("auto"))] + ")"
		ob.add_item(nm, k)
	ob.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	ob.selected = maxi(cur, 0)
	ob.item_selected.connect(func(i: int): on_change.call("lang", Main.LANGS[i]))
	grid.add_child(ob)
	if values.has("rename"):
		_menu_btn(box, tr("이름 바꾸기 (%s)") % str(values.get("hero", "")), values["rename"], false, 320)
	if values.has("privacy"):
		_menu_btn(box, tr("광고 개인정보 옵션"), values["privacy"], false, 320)
	var note := _label("모든 기록과 설정은 이 기기에만 저장됩니다 (인터넷 불필요)", 12, box)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.modulate = Color(1, 1, 1, 0.5)
	_back_btn(on_back)


## 캐릭터 만들기: 이름 짓기 + 시작 직업 고르기. d: {name, sel, rename, msg, classes[{id, name, desc, sys, icon, color}]}
## cb: name(텍스트), pick(id), done, back(이름만 바꿀 때)
func create_hero(d: Dictionary, cb: Dictionary) -> void:
	var box := _begin(tr("이름 바꾸기") if d["rename"] else tr("나의 챔피언 만들기"), 28)
	box.add_theme_constant_override("separation", 10)
	var sub := _label(tr("이름을 짓고 함께 시작할 직업을 고르세요. 고른 직업은 바로 열립니다.") if not d["rename"] else tr("새 이름을 입력하세요."), 14, box)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.modulate = Color(1, 1, 1, 0.75)
	var nrow := HBoxContainer.new()
	nrow.alignment = BoxContainer.ALIGNMENT_CENTER
	nrow.add_theme_constant_override("separation", 10)
	box.add_child(nrow)
	_label(tr("이름"), 18, nrow)
	var le := LineEdit.new()
	le.text = d["name"]
	le.max_length = Save.NAME_MAX
	le.placeholder_text = tr("최대 %d글자") % Save.NAME_MAX
	le.custom_minimum_size = Vector2(320, 46)
	le.add_theme_font_size_override("font_size", fs(20))
	le.alignment = HORIZONTAL_ALIGNMENT_CENTER
	le.text_changed.connect(func(t: String): cb["name"].call(t))
	nrow.add_child(le)
	_msg(box, d.get("msg", ""))
	if not d["rename"]:
		var grid := HBoxContainer.new()
		grid.alignment = BoxContainer.ALIGNMENT_CENTER
		grid.add_theme_constant_override("separation", 8)
		box.add_child(grid)
		for c in d["classes"]:
			var on: bool = c["id"] == d["sel"]
			var panel := Button.new()
			panel.custom_minimum_size = Vector2(170, 230)
			panel.focus_mode = Control.FOCUS_NONE
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.22, 0.16, 0.1, 0.97) if on else Color(0.1, 0.08, 0.14, 0.92)
			sb.border_color = Color(0.97, 0.82, 0.25) if on else Color(0.4, 0.35, 0.3)
			sb.set_border_width_all(3 if on else 2)
			sb.set_corner_radius_all(8)
			for stn in ["normal", "hover", "pressed"]:
				panel.add_theme_stylebox_override(stn, sb)
			var cid: String = c["id"]
			panel.pressed.connect(func(): cb["pick"].call(cid))
			grid.add_child(panel)
			var v := VBoxContainer.new()
			v.set_anchors_preset(Control.PRESET_FULL_RECT)
			v.offset_left = 6
			v.offset_right = -6
			v.offset_top = 6
			v.alignment = BoxContainer.ALIGNMENT_BEGIN
			v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			panel.add_child(v)
			if c["icon"] != "" and atlas.has_frame(c["icon"]):
				var ic := TextureRect.new()
				ic.texture = _atlas_tex(c["icon"])
				ic.custom_minimum_size = Vector2(0, 80)
				ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ic.modulate = c.get("color", Color.WHITE)
				ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
				v.add_child(ic)
			var nm := _label(c["name"], 18, v)
			nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nm.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25) if on else Color(0.9, 0.88, 0.8))
			var sy := _label(c["sys"], 12, v)
			sy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sy.add_theme_color_override("font_color", c.get("color", Color.WHITE))
			var ds := _label(c["desc"], 10, v)
			ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ds.custom_minimum_size = Vector2(156, 0)
			ds.max_lines_visible = 5
			ds.modulate = Color(1, 1, 1, 0.8)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	box.add_child(btns)
	if d["rename"]:
		_back_btn(cb["back"])
	_menu_btn(btns, "확인" if d["rename"] else "모험 시작", cb["done"], true, 260)


## 판 중 장비·아이템 보기 (일시정지 상태). 롤플레잉 게임처럼 내 모습 그림자 위에 장비를 부위별로 놓는다.
## d: {body, cls_name, level, weapon{name,icon,icon_color,color,stats}, slots[{slot,label,name,desc,icon,icon_color,color}], items[{name,n,icon,icon_color}], stats}
## 그림자 위 칸 위치(0~1)와 크기: 투구=머리, 목걸이=목, 갑옷=가슴, 장갑=손, 반지=손가락, 장화=발, 무기=오른손, 보조=왼손
const DOLL_POS := {"helm": [0.5, 0.1, 58], "neck": [0.5, 0.27, 38], "armor": [0.5, 0.45, 62],
	"offhand": [0.13, 0.42, 54], "gloves": [0.25, 0.64, 50], "ring1": [0.11, 0.8, 38],
	"weapon": [0.87, 0.42, 58], "ring2": [0.89, 0.8, 38], "boots": [0.5, 0.9, 54]}
## 칸에서 몸의 어느 점으로 선을 잇는지
const DOLL_ANCHOR := {"offhand": [0.36, 0.55], "ring1": [0.34, 0.6], "weapon": [0.66, 0.55], "ring2": [0.66, 0.6]}


class PaperDoll extends Control:
	var links: Array = []   # [[from, to, color]]
	func _draw() -> void:
		# 바닥 빛과 받침
		var c := Vector2(size.x * 0.5, size.y * 0.97)
		draw_set_transform(c, 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, size.x * 0.32, Color(0.55, 0.42, 0.95, 0.18))
		draw_circle(Vector2.ZERO, size.x * 0.22, Color(0.75, 0.6, 1.0, 0.18))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for l in links:
			draw_line(l[0], l[1], l[2], 2.0, true)
			draw_circle(l[1], 3.0, l[2])


func loadout_view(d: Dictionary, on_resume: Callable) -> void:
	var box := _begin("장비 · 아이템", 26, false)
	if hud.visible:
		hud.visible = false
		hud_hidden = true
	box.add_theme_constant_override("separation", 6)
	var cols := HBoxContainer.new()
	cols.alignment = BoxContainer.ALIGNMENT_CENTER
	cols.add_theme_constant_override("separation", 14)
	box.add_child(cols)
	# 왼쪽: 그림자 인형
	var lp := PanelContainer.new()
	var lsb := _frame_style()
	lsb.bg_color = Color(0.06, 0.045, 0.07, 0.95)
	lp.add_theme_stylebox_override("panel", lsb)
	cols.add_child(lp)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 2)
	lp.add_child(lv)
	var hdr := _label("%s  Lv%d" % [d.get("cls_name", ""), int(d.get("level", 1))], 12, lv)
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	const DW := 380.0
	const DH := 330.0
	var doll := PaperDoll.new()
	doll.custom_minimum_size = Vector2(DW, DH)
	doll.mouse_filter = Control.MOUSE_FILTER_PASS
	lv.add_child(doll)
	# 내 모습: 그림자(어두운 실루엣) + 희미한 테두리 빛
	var btex := _atlas_tex(d.get("body", "hero_idle_0"))
	# 그림의 투명한 여백을 잘라 키가 인형 칸을 꽉 채우게 하고(머리 = 위, 발 = 아래),
	# 불투명한 점들의 가로 무게 중심(= 몸 중심, 칼 같은 가는 것은 영향이 작다)을 가운데에 둔다
	var cx_frac := 0.5
	var img := atlas.texture.get_image()
	if img != null:
		if img.is_compressed():
			img.decompress()
		var sub := img.get_region(Rect2i(btex.region))
		var used := sub.get_used_rect()
		if used.size.x > 2 and used.size.y > 2:
			btex.region = Rect2(btex.region.position + Vector2(used.position), Vector2(used.size))
			var sx := 0.0
			var n := 0.0
			for yy in range(used.position.y, used.end.y, 2):
				for xx in range(used.position.x, used.end.x):
					if sub.get_pixel(xx, yy).a > 0.5:
						sx += float(xx - used.position.x) + 0.5
						n += 1.0
			if n > 0.0:
				cx_frac = sx / n / float(used.size.x)
	var tsz := btex.region.size
	var sc := DH * 0.94 / maxf(1.0, tsz.y)
	var fsz := tsz * sc
	var fpos := Vector2(DW * 0.5 - cx_frac * fsz.x, DH * 0.02)
	doll.clip_contents = true
	for k in 2:
		var sh := TextureRect.new()
		sh.texture = btex
		sh.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sh.stretch_mode = TextureRect.STRETCH_SCALE
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var grow := 5.0 if k == 0 else 0.0
		sh.position = fpos - Vector2(grow, grow)
		sh.size = fsz + Vector2(grow, grow) * 2.0
		sh.modulate = Color(0.62, 0.5, 1.0, 0.55) if k == 0 else Color(0.17, 0.14, 0.25, 0.98)
		doll.add_child(sh)
	var info := _label("칸을 누르면 자세히 보인다", 10, lv)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(DW, 44)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.modulate = Color(1, 1, 1, 0.75)
	var w: Dictionary = d["weapon"]
	var all: Array = d["slots"].duplicate()
	all.append({"slot": "weapon", "label": TranslationServer.translate("무기"), "name": w["name"], "desc": w["stats"],
		"icon": w["icon"], "icon_color": w["icon_color"], "color": w["color"]})
	for sl in all:
		var key: String = sl.get("slot", "")
		if not DOLL_POS.has(key):
			continue
		var p: Array = DOLL_POS[key]
		var sz := float(p[2])
		var center := Vector2(DW * float(p[0]), DH * float(p[1]))
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.position = center - Vector2(sz, sz) * 0.5
		b.size = Vector2(sz, sz)
		b.custom_minimum_size = Vector2(sz, sz)
		var empty: bool = sl["name"] == ""
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(0.12, 0.09, 0.14, 0.55) if empty else Color(0.16, 0.11, 0.08, 0.92)
		bs.set_border_width_all(2)
		bs.border_color = Color(0.4, 0.34, 0.3, 0.7) if empty else sl["color"]
		bs.set_corner_radius_all(6)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, bs)
		doll.add_child(b)
		if empty:
			var el := _label(sl["label"], 7, b)
			el.position = Vector2.ZERO
			el.size = Vector2(sz, sz)
			el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			el.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			el.modulate = Color(1, 1, 1, 0.45)
		else:
			var ic := TextureRect.new()
			if sl["icon"] != "" and atlas.has_frame(sl["icon"]):
				ic.texture = _atlas_tex(sl["icon"])
			ic.modulate = sl["icon_color"]
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.set_anchors_preset(Control.PRESET_FULL_RECT)
			ic.offset_left = 5
			ic.offset_top = 5
			ic.offset_right = -5
			ic.offset_bottom = -5
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(ic)
		if DOLL_ANCHOR.has(key):
			var an: Array = DOLL_ANCHOR[key]
			var col: Color = Color(0.5, 0.45, 0.4, 0.5) if empty else Color(sl["color"].r, sl["color"].g, sl["color"].b, 0.7)
			var to := Vector2(DW * float(an[0]), DH * float(an[1]))
			var from := center + (to - center).normalized() * sz * 0.5
			doll.links.append([from, to, col])
		var txt: String = ("%s: %s" % [sl["label"], TranslationServer.translate("비어 있음")]) if empty else ("%s\n%s" % [sl["name"], sl.get("desc", "")]).strip_edges()
		var tcol: Color = Color(0.8, 0.8, 0.8) if empty else sl["color"].lerp(Color.WHITE, 0.25)
		b.pressed.connect(func():
			info.text = txt
			info.modulate = Color.WHITE
			info.add_theme_color_override("font_color", tcol))
	doll.queue_redraw()
	# 오른쪽: 무기 + 아이템
	var rp := PanelContainer.new()
	rp.add_theme_stylebox_override("panel", _frame_style())
	rp.custom_minimum_size = Vector2(380, 0)
	cols.add_child(rp)
	var rv0 := VBoxContainer.new()
	rv0.add_theme_constant_override("separation", 6)
	rp.add_child(rv0)
	# 2026-12-14: 판 후반에 유물·시너지·아이템이 많아지면 계속하기 버튼이 화면 밖으로 밀려났다 → 내용만 스크롤, 버튼은 늘 아래
	var rsc := ScrollContainer.new()
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rsc.custom_minimum_size = Vector2(370, minf(DH + 10.0, get_viewport().get_visible_rect().size.y - 200.0))
	rv0.add_child(rsc)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 3)
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rsc.add_child(rv)
	_icon_line(rv, w["icon"], w["icon_color"], w["name"], w["color"], 12, 34)
	var ws := _label(w["stats"], 8, rv)
	ws.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ws.custom_minimum_size = Vector2(360, 0)
	ws.modulate = Color(1, 1, 1, 0.75)
	if loadout != null and loadout.text != "":
		var lt := RichTextLabel.new()
		lt.bbcode_enabled = true
		lt.fit_content = true
		lt.scroll_active = false
		lt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lt.custom_minimum_size = Vector2(360, 0)
		lt.add_theme_font_size_override("normal_font_size", 13)
		lt.add_theme_font_size_override("bold_font_size", 13)
		lt.text = loadout.text
		rv.add_child(lt)
	var ih := _label("아이템", 12, rv)
	ih.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	var items: Array = d["items"]
	if items.is_empty():
		var nl := _label("없음", 10, rv)
		nl.modulate = Color(1, 1, 1, 0.5)
	for it in items:
		_icon_line(rv, it["icon"], it["icon_color"], "%s ×%d" % [it["name"], int(it["n"])], Color(0.91, 0.88, 0.78), 9, 26)
	var st := _label(d.get("stats", ""), 8, rv)
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.custom_minimum_size = Vector2(360, 0)
	st.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	var rb := _menu_btn(rv0, "계속하기", on_resume, true, 300)
	rb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


## 아이콘 + 글자 한 줄
func _icon_line(parent: Node, icon: String, icol: Color, text: String, col: Color, size: int, px: float) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	parent.add_child(h)
	var ic := TextureRect.new()
	if icon != "" and atlas.has_frame(icon):
		ic.texture = _atlas_tex(icon)
	ic.modulate = icol
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.custom_minimum_size = Vector2(px, px)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(ic)
	var l := _label(text, size, h)
	l.add_theme_color_override("font_color", col)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h


func pause_menu(on_resume: Callable, on_settings: Callable, on_quit: Callable, stats: String = "") -> void:
	var box := _begin("일시정지", 36, false)
	if stats != "":
		var sl := _label(stats, 16, box)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	_menu_btn(box, "계속하기", on_resume, true)
	_menu_btn(box, "설정", on_settings)
	_menu_btn(box, "포기하고 메인으로", on_quit)
	var note := _label("포기해도 이번 판에서 얻은 골드와 기록은 저장됩니다", 12, box)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.modulate = Color(1, 1, 1, 0.5)


## 강화 창: 남은 점수(pts)로 기본 공격·기술·궁극기를 올린다. rows: main.sp_rows(). on_up(key), on_close()
func stat_panel(pts: int, level: int, next_lv: int, rows: Array, on_up: Callable, on_close: Callable) -> void:
	menu_key = "stat_panel"
	var box := _begin(TranslationServer.translate("강화  (남은 점수 %d)") % pts, 26, false)
	if hud.visible:
		hud.visible = false
		hud_hidden = true
	box.add_theme_constant_override("separation", 6)
	var sub := _label(TranslationServer.translate("다음 강화 점수: Lv %d (직업마다 받는 레벨이 다릅니다). 지금 레벨(%d)까지 올릴 수 있는 만큼만 올라갑니다") % [next_lv, level], 11, box)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.modulate = Color(1, 1, 1, 0.65)
	var vp := get_viewport().get_visible_rect().size
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(minf(vp.x - 40.0, 1000.0), minf(vp.y - 190.0, 520.0))
	sc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(sc)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 12)
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(cols)
	var colw := (sc.custom_minimum_size.x - 24.0) / 2.0
	var left := VBoxContainer.new()
	var right := VBoxContainer.new()
	for c in [left, right]:
		c.add_theme_constant_override("separation", 6)
		c.custom_minimum_size.x = colw
		cols.add_child(c)
	var last_group := {}
	for r in rows:
		var grp := String(r["group"])
		var col: VBoxContainer = left if grp == TranslationServer.translate("기본 공격") else right
		if not last_group.has(grp):
			last_group[grp] = true
			var gl := _label(grp, 14, col)
			gl.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
		var pan := PanelContainer.new()
		var sb := _frame_style()
		sb.bg_color = Color(0.08, 0.06, 0.1, 0.92)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 5
		sb.content_margin_bottom = 5
		pan.add_theme_stylebox_override("panel", sb)
		col.add_child(pan)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		pan.add_child(h)
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(46, 46)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if atlas.has_frame(String(r["icon"])):
			ic.texture = _atlas_tex(String(r["icon"]))
		ic.modulate = r.get("icon_color", Color.WHITE)
		h.add_child(ic)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 0)
		h.add_child(v)
		var lv := int(r["lv"])
		var mx := int(r["max"])
		var nm := _label("%s  Lv%d/%d" % [r["name"], lv, mx], 13, v)
		nm.add_theme_color_override("font_color", Color.WHITE if lv > 0 else Color(0.8, 0.78, 0.7))
		var ok := bool(r["ok"])
		var dtxt := String(r.get("desc", ""))
		if not ok and String(r.get("why", "")) != "" and lv < mx:
			dtxt = (dtxt + "\n" if dtxt != "" else "") + String(r["why"])
		var dl := _label(dtxt, 10, v)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size.x = colw - 150.0
		dl.modulate = Color(1, 1, 1, 0.8)
		var b := Button.new()
		b.text = "+"
		b.custom_minimum_size = Vector2(62, 52)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 30)
		b.disabled = not ok or pts <= 0
		style_btn(b, "primary" if not b.disabled else "normal")
		if b.disabled:
			b.modulate = Color(1, 1, 1, 0.35)
		var key := String(r["key"])
		b.pressed.connect(func(): on_up.call(key))
		h.add_child(b)
	_menu_btn(box, TranslationServer.translate("닫기"), on_close, true, 240.0)


func level_up(choices: Array, on_pick: Callable, title: String = "레벨 업!") -> void:
	var box := _begin(title, 30, false)
	var tall := not choices.is_empty() and (choices[0] as Dictionary).has("art")
	_cards(box, choices, 400.0 if tall else 290.0)
	pick_cb = func(i: int): on_pick.call(choices[i])


## 상점: tab 0 = 영구 강화(rows: {id, name, desc, lvl, max, cost}), tab 1 = 소모품(items: {id, name, desc, cost, have})
## 소모품을 사면 on_buy("item:" + id)
## 상점. d: {gold, tab, tabs: [이름], greet: 상인 한마디, rows: [{key, icon, icon_color, name, color, desc, btn, disabled, hot}],
##   foot: [{key, text, disabled}], msg}. 진열 칸을 누르면 cb.row(key), 아래 단추는 cb.foot(key), 탭은 cb.tab(i), 뒤로 cb.back
func store(d: Dictionary, cb: Dictionary) -> void:
	menu_key = "store:%d:%s" % [int(d["tab"]), d.get("head", "").get_slice(" ", 0)]
	var box := _begin(tr("상점"), 24)
	box.add_theme_constant_override("separation", 5)
	# 위: 상인 말풍선 + 골드
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 14)
	box.add_child(top)
	var bubble := PanelContainer.new()
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.2, 0.15, 0.09, 0.95)
	bs.border_color = Color(0.75, 0.58, 0.3)
	bs.set_border_width_all(2)
	bs.set_corner_radius_all(10)
	bs.set_content_margin_all(6)
	bubble.add_theme_stylebox_override("panel", bs)
	bubble.custom_minimum_size = Vector2(640, 0)
	top.add_child(bubble)
	var gl := _label(d.get("greet", ""), 12, bubble)
	gl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gl.max_lines_visible = 2
	gl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.75))
	top.add_child(_gold_chip(int(d["gold"])))
	_msg(box, d.get("msg", ""))
	var main := HBoxContainer.new()
	main.alignment = BoxContainer.ALIGNMENT_CENTER
	main.add_theme_constant_override("separation", 8)
	box.add_child(main)
	# 왼쪽: 세로 탭 (아이콘 + 글자, 크게)
	var tabs := VBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	main.add_child(tabs)
	var names: Array = d["tabs"]
	var icons: Array = d.get("tab_icons", [])
	for ti in names.size():
		var tb := Button.new()
		tb.text = names[ti]
		tb.custom_minimum_size = Vector2(150, 50)
		tb.focus_mode = Control.FOCUS_NONE
		tb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tb.add_theme_font_size_override("font_size", fs(14))
		tb.toggle_mode = true
		tb.button_pressed = ti == int(d["tab"])
		style_btn(tb, "tab")
		if ti < icons.size() and atlas.has_frame(icons[ti]):
			tb.icon = _atlas_tex(icons[ti])
			tb.expand_icon = false
			tb.add_theme_constant_override("icon_max_width", 30)
		var tix := ti
		tb.pressed.connect(func(): cb["tab"].call(tix))
		tabs.add_child(tb)
		_fit_btn_font(tb, 150.0, fs(14), 10)
	# 오른쪽: 진열대 (카드 3열)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 4)
	main.add_child(right)
	var head: String = d.get("head", "")
	var heads: Array = d.get("head_btns", [])
	if head != "" or not heads.is_empty():
		var hr := HBoxContainer.new()
		hr.add_theme_constant_override("separation", 8)
		right.add_child(hr)
		for hbd in heads:
			if hbd.get("left", false):
				var hk: String = hbd["key"]
				var hb_ := _menu_btn(hr, hbd["text"], func(): cb["foot"].call(hk), false, 48)
				hb_.custom_minimum_size.y = 34
		var hl := _label(head, 14, hr)
		hl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
		hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for hbd in heads:
			if not hbd.get("left", false):
				var hk: String = hbd["key"]
				var hb_ := _menu_btn(hr, hbd["text"], func(): cb["foot"].call(hk), false, 48)
				hb_.custom_minimum_size.y = 34
	var shelf := PanelContainer.new()
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(0.12, 0.08, 0.06, 0.94)
	ss.border_color = Color(0.5, 0.36, 0.2)
	ss.set_border_width_all(3)
	ss.set_corner_radius_all(6)
	ss.set_content_margin_all(6)
	shelf.add_theme_stylebox_override("panel", ss)
	right.add_child(shelf)
	var foot: Array = d.get("foot", [])
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(762, 312 - (38 if head != "" or not heads.is_empty() else 0) - (46 if not foot.is_empty() else 0))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shelf.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	var rows: Array = d["rows"]
	if rows.is_empty():
		_label(d.get("empty", tr("진열된 물건이 없다")), 15, grid).modulate = Color(1, 1, 1, 0.5)
	for r in rows:
		grid.add_child(_store_row(r, cb["row"]))
	# 아래 단추
	if not foot.is_empty():
		var brow := HBoxContainer.new()
		brow.alignment = BoxContainer.ALIGNMENT_CENTER
		brow.add_theme_constant_override("separation", 12)
		right.add_child(brow)
		for f in foot:
			var key: String = f["key"]
			var fb := _menu_btn(brow, f["text"], func(): cb["foot"].call(key), false, 220)
			fb.custom_minimum_size.y = 40
			fb.disabled = f.get("disabled", false)
	_back_btn(cb["back"])


## 골드 표시 (아이콘 + 숫자)
func _gold_chip(gold: int) -> Control:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	if atlas.has_frame("icon_gold"):
		var gi := TextureRect.new()
		gi.texture = _atlas_tex("icon_gold")
		gi.custom_minimum_size = Vector2(30, 30)
		gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(gi)
	var gt := _label("%dG" % gold, 20, hb)
	gt.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	return hb


## 진열 카드 하나: 위에 아이콘 + 이름(색) + 꼬리표, 가운데 설명 3줄, 아래 넓은 가격 단추
func _store_row(r: Dictionary, on_row: Callable) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(246, 150)
	var sb := StyleBoxFlat.new()
	var col: Color = r.get("color", Color.WHITE)
	sb.bg_color = Color(0.2, 0.14, 0.1, 0.95) if not r.get("hot", false) else Color(0.38, 0.12, 0.1, 0.98)
	sb.border_color = col * Color(1, 1, 1, 0.7)
	sb.set_border_width_all(2)
	sb.border_width_top = 4
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(5)
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	v.add_child(hb)
	var icon: String = r.get("icon", "")
	var ic := TextureRect.new()
	ic.custom_minimum_size = Vector2(46, 46)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if icon != "" and atlas.has_frame(icon):
		ic.texture = _atlas_tex(icon)
		ic.modulate = r.get("icon_color", Color.WHITE)
	hb.add_child(ic)
	var nv := VBoxContainer.new()
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nv.add_theme_constant_override("separation", 0)
	nv.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(nv)
	var nm := _label(r.get("name", ""), 13, nv)
	nm.add_theme_color_override("font_color", col)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.max_lines_visible = 2
	nm.custom_minimum_size = Vector2(180, 0)
	var tag: String = r.get("tag", "")
	if tag != "":
		var tl := _label(tag, 10, nv)
		tl.add_theme_color_override("font_color", r.get("tag_color", Color(1.0, 0.85, 0.45)))
		# 다른 언어에서 등급·종류·칸 줄이 길어 카드(와 진열대)가 넓어지던 문제: 이름 칸 폭에 맞춰 줄바꿈
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.custom_minimum_size = Vector2(180, 0)
	var ds := _label(r.get("desc", ""), 10, v)
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ds.custom_minimum_size = Vector2(234, 0)
	ds.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ds.max_lines_visible = 3
	ds.modulate = Color(1, 1, 1, 0.82)
	var key: String = r.get("key", "")
	var b := Button.new()
	b.text = r.get("btn", "")
	b.custom_minimum_size = Vector2(234, 36)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs(14))
	b.disabled = r.get("disabled", false) or key == ""
	style_btn(b, "primary" if r.get("hot", false) else "normal")
	if r.get("hot", false):
		b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	b.pressed.connect(func(): on_row.call(key))
	v.add_child(b)
	_tight(b)
	return panel


## 임무 · 출석 화면. missions: [{text, prog, n, done, got, reward}], bonus: {ready, got, reward},
## attend: {day(1~7, 오늘 받은 칸), days: [보상 글자 7개]}, mastery: 글자, bag: 소모품 글자
## on_claim(i): 임무 보상 받기 (i = -1: 모두 완료 보너스)
func daily_screen(missions: Array, bonus: Dictionary, att: Dictionary, mastery: String, bag: String, on_claim: Callable, on_back: Callable) -> void:
	var box := _begin("임무 · 출석", 28)
	box.add_theme_constant_override("separation", 6)
	var cols := HBoxContainer.new()
	cols.alignment = BoxContainer.ALIGNMENT_CENTER
	cols.add_theme_constant_override("separation", 14)
	box.add_child(cols)
	# 왼쪽: 오늘의 임무
	var lp := PanelContainer.new()
	lp.add_theme_stylebox_override("panel", _frame_style())
	lp.custom_minimum_size = Vector2(400, 0)
	cols.add_child(lp)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 5)
	lp.add_child(lv)
	var mh := _label("오늘의 임무 (매일 바뀐다)", 13, lv)
	mh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mh.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	for i in missions.size():
		var m: Dictionary = missions[i]
		var l := _label("%s   %d/%d" % [m["text"], int(m["prog"]), int(m["n"])], 12, lv)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(380, 0)
		if m["got"]:
			l.modulate = Color(1, 1, 1, 0.45)
		elif m["done"]:
			l.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
		var b := Button.new()
		b.text = TranslationServer.translate("받음") if m["got"] else (TranslationServer.translate("받기  %s") % m["reward"])
		b.custom_minimum_size = Vector2(170, 32)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 15)
		b.disabled = m["got"] or not m["done"]
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		var ix := i
		b.pressed.connect(func(): on_claim.call(ix))
		lv.add_child(b)
		_tight(b, 4)
	var bb := Button.new()
	bb.text = TranslationServer.translate("받음") if bonus["got"] else (TranslationServer.translate("모두 완료 보너스: %s") % bonus["reward"])
	bb.custom_minimum_size = Vector2(380, 34)
	bb.focus_mode = Control.FOCUS_NONE
	bb.add_theme_font_size_override("font_size", 15)
	bb.disabled = bonus["got"] or not bonus["ready"]
	bb.pressed.connect(func(): on_claim.call(-1))
	lv.add_child(bb)
	_tight(bb, 4)
	var ml := _label(mastery, 10, lv)
	ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml.custom_minimum_size = Vector2(380, 0)
	ml.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	# 오른쪽: 출석 창 (이번 주 + 다음 목표만 보여서 1000일이 넘어도 그대로)
	var rp := PanelContainer.new()
	rp.add_theme_stylebox_override("panel", _frame_style())
	rp.custom_minimum_size = Vector2(470, 0)
	cols.add_child(rp)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 4)
	rp.add_child(rv)
	var hd := _label(TranslationServer.translate("연속 출석 %d일") % int(att["streak"]), 16, rv)
	hd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hd.add_theme_color_override("font_color", Color(1.0, 0.62, 0.25))
	var sub := TranslationServer.translate("최고 %d일 · 누적 %d일") % [int(att["best"]), int(att["total"])]
	if att["title"] != "":
		sub += "  《%s》" % att["title"]
	var sl := _label(sub, 10, rv)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.custom_minimum_size = Vector2(450, 0)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.modulate = Color(1, 1, 1, 0.8)
	# 보호권
	var gl := _label(TranslationServer.translate("보호권") + "  " + "◆".repeat(int(att["guard"])) + "◇".repeat(maxi(0, Rewards.GUARD_MAX - int(att["guard"]))), 10, rv)
	gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gl.add_theme_color_override("font_color", Color(0.6, 0.85, 1.0))
	gl.tooltip_text = TranslationServer.translate("연속 7일마다 1장(최대 3장). 하루 빠지면 1장을 써서 연속 기록을 지킨다")
	gl.mouse_filter = Control.MOUSE_FILTER_PASS
	# 이번 주 7칸
	var wl := _label(TranslationServer.translate("%d주차 출석 보상") % int(att["week"]), 10, rv)
	wl.modulate = Color(1, 1, 1, 0.7)
	var arow := HBoxContainer.new()
	arow.alignment = BoxContainer.ALIGNMENT_CENTER
	arow.add_theme_constant_override("separation", 4)
	rv.add_child(arow)
	var cells: Array = att["cells"]
	for d in cells.size():
		var c: Dictionary = cells[d]
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.35, 0.25, 0.08, 0.95) if c["today"] else (Color(0.12, 0.1, 0.12, 0.6) if c["done"] else Color(0.1, 0.08, 0.12, 0.9))
		sb.set_border_width_all(2)
		sb.border_color = Color(1.0, 0.86, 0.3) if c["today"] else Color(0.4, 0.32, 0.22)
		sb.set_corner_radius_all(3)
		sb.set_content_margin_all(2)
		pc.add_theme_stylebox_override("panel", sb)
		pc.custom_minimum_size = Vector2(62, 0)
		pc.tooltip_text = c["text"]
		arow.add_child(pc)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.add_child(cv)
		var dl := _label((TranslationServer.translate("%d일") % (d + 1)) + (" ✔" if c["done"] else ""), 8, cv)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var ic := TextureRect.new()
		ic.texture = _atlas_tex(c["icon"][0])
		ic.modulate = c["icon"][1]
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.custom_minimum_size = Vector2(26, 26)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(ic)
		var al := _label(c["short"], 7, cv)
		al.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if c["done"] and not c["today"]:
			cv.modulate = Color(1, 1, 1, 0.45)
	# 다음 연속 보상까지 막대
	var nx := int(att["next"])
	var pv := int(att["prev"])
	_progress(rv, float(int(att["streak"]) - pv) / maxf(1.0, float(nx - pv)), 450,
		TranslationServer.translate("다음 연속 보상 %d일 (%d일 남음)") % [nx, nx - int(att["streak"])], Color(1.0, 0.62, 0.25))
	var nl := _label(att["next_text"], 10, rv)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nl.custom_minimum_size = Vector2(450, 0)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	var after: Array = att["after"]
	var aft: Array[String] = []
	for x in after:
		aft.append(TranslationServer.translate("%d일") % int(x))
	var big := int(att["big"])
	var btxt := TranslationServer.translate("그 다음: %s   큰 목표: %d일") % [" · ".join(aft), big]
	if att["big_title"] != "":
		btxt += " 《%s》" % att["big_title"]
	var bl2 := _label(btxt, 9, rv)
	bl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl2.custom_minimum_size = Vector2(450, 0)
	bl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl2.modulate = Color(1, 1, 1, 0.75)
	bl2.tooltip_text = att["big_text"]
	bl2.mouse_filter = Control.MOUSE_FILTER_PASS
	# 연속 플레이
	var pl := _label(TranslationServer.translate("연속 플레이 %d일 (최고 %d일) · 다음 %d일: %s") % [int(att["play"]), int(att["play_best"]), int(att["play_next"]), att["play_text"]], 9, rv)
	pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pl.custom_minimum_size = Vector2(450, 0)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.65))
	var bgl := _label(bag, 9, box)
	bgl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bgl.custom_minimum_size = Vector2(880, 0)
	bgl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bgl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bgl.modulate = Color(1, 1, 1, 0.7)
	_back_btn(on_back)


## 진행 막대(글자는 막대 위 가운데)
func _progress(parent: Control, r: float, w: float, text: String, col: Color) -> void:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(w, 22)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(holder)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.06, 0.06, 0.9)
	bg.size = Vector2(w, 22)
	holder.add_child(bg)
	var fg := ColorRect.new()
	fg.color = col.darkened(0.35)
	fg.size = Vector2(w * clampf(r, 0.0, 1.0), 22)
	holder.add_child(fg)
	var lb := Label.new()
	lb.text = text
	lb.add_theme_font_size_override("font_size", fs(9))
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 4)
	lb.size = Vector2(w, 22)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	holder.add_child(lb)


## 죽음 연출: a = 0~1 어두움 (검붉은색)
func set_fade(a: float) -> void:
	fade_rect.color = Color(0.06, 0.0, 0.02, clampf(a, 0.0, 1.0))
	fade_rect.visible = a > 0.0


## 피격 붉은 가장자리 세기 0~1
func set_hurt(a: float) -> void:
	var v := clampf(a, 0.0, 1.0)
	hurt_rect.visible = v > 0.01
	if hurt_rect.visible:
		(hurt_rect.material as ShaderMaterial).set_shader_parameter("amt", v)


## 저체력 화면 전체 효과. lv: 0(체력 35%)~1(0%), 0 미만이면 끔. beat: 심장 박동 0~1
func set_low(lv: float, beat: float) -> void:
	low_rect.visible = lv >= 0.0
	if low_rect.visible:
		var mat := low_rect.material as ShaderMaterial
		mat.set_shader_parameter("low", clampf(lv, 0.0, 1.0))
		mat.set_shader_parameter("beat", clampf(beat, 0.0, 1.0))


## 화면 가운데 큰 글자 (스테이지 클리어). 튀어나오며 커진다
func show_banner(text: String, sub: String, col: Color) -> void:
	banner.text = text
	banner.add_theme_color_override("font_color", col)
	banner.visible = true
	banner.scale = Vector2(2.2, 2.2)
	banner.modulate = Color(1, 1, 1, 0)
	var tw := banner.create_tween().set_parallel(true)
	tw.tween_property(banner, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(banner, "modulate:a", 1.0, 0.25)
	banner_sub.text = sub
	banner_sub.visible = sub != ""
	banner_sub.modulate = Color(1, 1, 1, 0)
	banner_sub.create_tween().tween_property(banner_sub, "modulate:a", 1.0, 0.4).set_delay(0.4)


func hide_banner() -> void:
	banner.visible = false
	banner_sub.visible = false


## 메뉴가 서서히 나타난다 (게임 오버, 클리어)
func _fade_in_overlay(sec: float) -> void:
	overlay.modulate = Color(1, 1, 1, 0)
	var tw := overlay.create_tween()
	tw.tween_property(overlay, "modulate:a", 1.0, sec).set_ease(Tween.EASE_OUT)


## 스테이지 클리어 화면. d: {stage, name, boss, stars(0~3), star_notes[3], time, kills, level, gold, extra, has_next}
func stage_clear(d: Dictionary, on_next: Callable, on_main: Callable) -> void:
	hide_banner()
	set_fade(0.0)
	var box := _begin("STAGE CLEAR", 46)
	box.add_theme_constant_override("separation", 10)
	var title: Label = box.get_child(0)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	title.add_theme_constant_override("outline_size", 10)
	var head: String = d.get("head", "")
	var sub := _label("%s  %s" % [head if head != "" else "STAGE %d" % int(d["stage"]), tr(d["name"])], 18, box)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var mask: int = d.get("mask", -1)
	# 별 3개: 하나씩 튀어나온다
	var stars := HBoxContainer.new()
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	stars.add_theme_constant_override("separation", 18)
	box.add_child(stars)
	var notes: Array = d.get("star_notes", [])
	for k in (3 if mask >= 0 else 0):
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		stars.add_child(col)
		var on: bool = (mask >> k) & 1 == 1
		var st := _label("★" if on else "☆", 40, col)
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st.add_theme_color_override("font_color", Color(1.0, 0.84, 0.25) if on else Color(0.45, 0.42, 0.4))
		st.pivot_offset = Vector2(24, 24)
		st.scale = Vector2(0.01, 0.01)
		st.create_tween().tween_property(st, "scale", Vector2.ONE, 0.35).set_delay(0.5 + 0.25 * k).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var nt := _label(String(notes[k]) if k < notes.size() else "", 11, col)
		nt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nt.modulate = Color(1, 1, 1, 0.85 if on else 0.45)
	# 기록 판
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _frame_style())
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(pc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 36)
	pc.add_child(row)
	var t := float(d["time"])
	for it in [[tr("시간"), "%d:%02d" % [int(t) / 60, int(t) % 60]], [tr("처치"), str(int(d["kills"]))], [tr("레벨"), str(int(d["level"]))], [tr("골드"), "%dG" % int(d["gold"])]]:
		var c := VBoxContainer.new()
		row.add_child(c)
		var v := _label(it[1], 24, c)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
		var cap := _label(it[0], 12, c)
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.modulate = Color(1, 1, 1, 0.7)
	if String(d.get("extra", "")) != "":
		var bgp := PanelContainer.new()
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.03, 0.02, 0.05, 0.72)
		bsb.set_corner_radius_all(6)
		bsb.set_content_margin_all(6)
		bgp.add_theme_stylebox_override("panel", bsb)
		bgp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(bgp)
		var sc := ScrollContainer.new()
		sc.custom_minimum_size = Vector2(780, 96)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		bgp.add_child(sc)
		var ex := _label(d["extra"], 13, sc)
		ex.custom_minimum_size = Vector2(760, 0)
		ex.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ex.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ex.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 24)
	box.add_child(btns)
	var acts: Array[Callable] = []
	if d.get("has_next", false):
		var bn := Button.new()
		bn.text = d["next_text"] if String(d.get("next_text", "")) != "" else tr("다음 스테이지 ▶")
		bn.custom_minimum_size = Vector2(280, 58)
		bn.focus_mode = Control.FOCUS_NONE
		btns.add_child(bn)
		style_btn(bn, "primary")
		acts.append(on_next)
	var bm := Button.new()
	bm.text = tr("메인으로")
	bm.custom_minimum_size = Vector2(220, 58)
	bm.focus_mode = Control.FOCUS_NONE
	btns.add_child(bm)
	acts.append(on_main)
	choice_count = acts.size()
	pick_cb = func(i: int): acts[clampi(i, 0, acts.size() - 1)].call()
	for i in btns.get_child_count():
		var ix := i
		(btns.get_child(i) as Button).pressed.connect(func(): pick(ix))
	_fade_in_overlay(0.6)


func game_over(victory: bool, time: float, kills: int, level: int, gold: int, on_restart: Callable, extra: String = "", summary: String = "") -> void:
	hide_banner()
	var box := _begin("★ 클리어! ★" if victory else "GAME OVER", 40)
	if not victory:
		(box.get_child(0) as Label).add_theme_color_override("font_color", Color(0.9, 0.25, 0.2))
	_fade_in_overlay(1.0)
	var s := _label(summary if summary != "" else TranslationServer.translate("생존 %d분 %d초\n처치 %d마리\n레벨 %d\n획득 골드 %dG") % [int(time) / 60, int(time) % 60, kills, level, gold], 16, box)
	if extra != "":
		var ex := _label(extra, 14, box)
		ex.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ex.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := Button.new()
	b.text = "계속 [Enter]"
	b.custom_minimum_size = Vector2(240, 54)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(b)
	choice_count = 1
	pick_cb = func(_i: int): on_restart.call()
	b.pressed.connect(func(): pick(0))


## 판 끝 보상 카드. cards: [{grade(이름), color, text, icon}], picks장을 고르면 나머지도 뒤집어 보여 준다.
## on_pick(i)는 보상을 주고, 다 고른 뒤 "계속"이 on_done.
func reward_cards(cards: Array, picks: int, on_pick: Callable, on_done: Callable, auto: bool = false) -> void:
	hide_banner()
	set_fade(0.0)
	var box := _begin("보상 카드", 34, false)
	box.add_theme_constant_override("separation", 16)
	var hint := _label(tr("카드를 %d장 고르세요") % picks, 17, box)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	box.add_child(row)
	var cont := Button.new()
	cont.text = tr("계속")
	cont.add_theme_font_size_override("font_size", fs(18))
	cont.custom_minimum_size = Vector2(240, 54)
	cont.focus_mode = Control.FOCUS_NONE
	cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cont.modulate.a = 0.0
	cont.disabled = true
	box.add_child(cont)
	style_btn(cont, "primary")
	choice_count = 0
	pick_cb = func(_i: int): on_done.call()
	cont.pressed.connect(func(): pick(0))
	var size := Vector2(200, 250)
	var btns: Array[Button] = []
	var left := [picks]
	var opened: Array[bool] = []
	# 카드 한 장을 뒤집는다: 가로로 접혔다가 내용이 보이며 펴진다
	var reveal := func(i: int, mine: bool):
		var b := btns[i]
		var c: Dictionary = cards[i]
		var tw := b.create_tween()
		tw.tween_property(b, "scale:x", 0.0, 0.12)
		tw.tween_callback(func():
			var col: Color = c["color"]
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.1, 0.08, 0.1, 0.97).lerp(col, 0.14)
			sb.border_color = col
			sb.set_border_width_all(4 if mine else 2)
			sb.set_corner_radius_all(10)
			for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
				b.add_theme_stylebox_override(st, sb)
			b.text = ""
			var v := VBoxContainer.new()
			v.set_anchors_preset(Control.PRESET_FULL_RECT)
			v.offset_left = 10
			v.offset_right = -10
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			v.add_theme_constant_override("separation", 10)
			v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(v)
			var gl := _label(c["grade"], 16, v)
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			gl.add_theme_color_override("font_color", col)
			if atlas.has_frame(c.get("icon", "")):
				var ic := TextureRect.new()
				ic.texture = _atlas_tex(c["icon"])
				ic.custom_minimum_size = Vector2(72, 72)
				ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
				v.add_child(ic)
			var tl := _label(c["text"], 15, v)
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tl.custom_minimum_size = Vector2(size.x - 20.0, 0)
			if mine:
				var ml := _label(tr("획득!"), 13, v)
				ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				ml.add_theme_color_override("font_color", Color(0.55, 1.0, 0.6))
			else:
				b.modulate = Color(1, 1, 1, 0.5))
		tw.tween_property(b, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in cards.size():
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = size
		b.pivot_offset = size / 2.0
		b.text = "?"
		b.add_theme_font_size_override("font_size", fs(54))
		b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.2, 0.13, 0.08, 0.97)
		sb.border_color = Color(0.85, 0.65, 0.3)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(10)
		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			b.add_theme_stylebox_override(st, sb)
		row.add_child(b)
		btns.append(b)
		opened.append(false)
		# 들어올 때 하나씩 튀어나오고, 고르기 전에는 살짝 숨 쉰다
		b.scale = Vector2(0.01, 0.01)
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.3).set_delay(0.15 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var ix := i
		b.pressed.connect(func():
			if opened[ix] or left[0] <= 0:
				return
			opened[ix] = true
			left[0] -= 1
			on_pick.call(ix)
			reveal.call(ix, true)
			if left[0] > 0:
				hint.text = tr("카드를 %d장 고르세요") % left[0]
				return
			hint.text = tr("고르지 않은 카드")
			var tw := cont.create_tween()
			tw.tween_interval(0.55)
			tw.tween_callback(func():
				for k in btns.size():
					if not opened[k]:
						reveal.call(k, false)
				cont.disabled = false
				choice_count = 1)
			tw.tween_property(cont, "modulate:a", 1.0, 0.3)
			if auto:
				tw.tween_interval(1.5)
				tw.tween_callback(func(): pick(0)))
	if auto:  # 자동 진행(--autopick): 앞에서부터 고른다
		for i in mini(picks, btns.size()):
			var ab := btns[i]
			ab.create_tween().tween_callback(func(): ab.pressed.emit()).set_delay(1.0 + 0.5 * i)
	_fade_in_overlay(0.4)


## 도전 화면. d: {dd{open, lock, stage, rules[{name, desc}], reward, done}, tower{open, lock, floor, best, stage, info, reward}}
func challenge_screen(d: Dictionary, cb: Dictionary) -> void:
	var box := _begin("도전", 30)
	box.add_theme_constant_override("separation", 10)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	var dd: Dictionary = d["dd"]
	var tw: Dictionary = d["tower"]
	for side in 2:
		var x: Dictionary = dd if side == 0 else tw
		var col := Color(1.0, 0.8, 0.35) if side == 0 else Color(0.65, 0.8, 1.0)
		var pc := PanelContainer.new()
		var sb := _frame_style()
		sb.set_content_margin_all(14)
		pc.add_theme_stylebox_override("panel", sb)
		pc.custom_minimum_size = Vector2(430, 330)
		row.add_child(pc)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 8)
		pc.add_child(v)
		var t := _label(tr("오늘의 던전") if side == 0 else tr("끝없는 탑"), 22, v)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.add_theme_color_override("font_color", col)
		var lines: Array = []
		if not x["open"]:
			lines.append([x["lock"], Color(0.7, 0.68, 0.65)])
		elif side == 0:
			lines.append([tr("매일 규칙이 바뀌는 특별한 판"), Color(0.8, 0.78, 0.72)])
			lines.append([x["stage"], Color.WHITE])
			for r in x["rules"]:
				lines.append(["◆ %s: %s" % [r["name"], r["desc"]], Color(1.0, 0.9, 0.6)])
			lines.append([tr("오늘 첫 클리어 보상: %s") % x["reward"] if not x["done"] else tr("오늘 보상을 받았다 (연습은 계속할 수 있다)"), Color(0.6, 1.0, 0.65)])
		else:
			lines.append([tr("층마다 더 강해진다. 어디까지 오를 수 있을까"), Color(0.8, 0.78, 0.72)])
			lines.append([tr("도전: %d층   최고 기록: %d층") % [int(x["floor"]), int(x["best"])], Color.WHITE])
			lines.append([x["stage"], Color(0.85, 0.9, 1.0)])
			lines.append([x["info"], Color(1.0, 0.9, 0.6)])
			lines.append([tr("돌파 보상: %s") % x["reward"], Color(0.6, 1.0, 0.65)])
		for ln in lines:
			var l := _label(ln[0], 14, v)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(400, 0)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.add_theme_color_override("font_color", ln[1])
		var sp := Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(sp)
		var b := Button.new()
		b.text = tr("도전 →")
		b.add_theme_font_size_override("font_size", fs(18))
		b.custom_minimum_size = Vector2(240, 52)
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.disabled = not x["open"]
		b.set_meta("ui_snd", "ui_start")
		var key := "dd" if side == 0 else "tower"
		b.pressed.connect(func(): cb[key].call())
		v.add_child(b)
		style_btn(b, "primary")
	_back_btn(cb["back"])


## 도감. d: {tabs[글], tab, cells[{key, icon, icon_color, bcol}], sel, sel_text, count, total, bonus, msg, class_only}
func codex_screen(d: Dictionary, cb: Dictionary) -> void:
	menu_key = "codex%d" % int(d["tab"])
	var box := _begin("도감", 28)
	box.add_theme_constant_override("separation", 6)
	_progress(box, float(d["count"]) / maxf(1.0, float(d["total"])), 520, "%d / %d  (%d%%)" % [int(d["count"]), int(d["total"]), int(d["count"]) * 100 / maxi(1, int(d["total"]))], Color(0.95, 0.75, 0.3))
	var bl := _label(d["bonus"], 11, box)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.65))
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 4)
	box.add_child(tabs)
	for i in d["tabs"].size():
		var tb := Button.new()
		tb.text = d["tabs"][i]
		tb.toggle_mode = true
		tb.button_pressed = i == int(d["tab"])
		tb.focus_mode = Control.FOCUS_NONE
		tb.custom_minimum_size = Vector2(170, 36)
		tb.add_theme_font_size_override("font_size", 15)
		var ix: int = i
		tb.pressed.connect(func(): cb["tab"].call(ix))
		tabs.add_child(tb)
		style_btn(tb, "tab")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(840, 262)
	scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 11
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	for c in d["cells"]:
		grid.add_child(_wtile(c, c["key"] == d["sel"], cb["pick"], 68.0))
	var txt: String = d["sel_text"]
	if txt == "":
		txt = tr("칸을 누르면 이름이 보인다") + ("  " + tr("(무기·유물은 지금 직업 것만 보인다)") if d.get("class_only", false) else "")
	var sl := _label(txt, 14, box)
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.custom_minimum_size = Vector2(820, 44)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	if String(d.get("msg", "")) != "":
		_msg(box, d["msg"])
	_back_btn(cb["back"])


## rows: [{name, desc, done, prog}]
func achievements(tabs: Array, cur: int, rows: Array, summary: String, on_tab: Callable, on_back: Callable) -> void:
	var box := _begin("업적", 28)
	box.add_theme_constant_override("separation", 6)
	var sm := _label(summary, 10, box)
	sm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sm.modulate = Color(1, 1, 1, 0.8)
	var tr_ := HBoxContainer.new()
	tr_.alignment = BoxContainer.ALIGNMENT_CENTER
	tr_.add_theme_constant_override("separation", 4)
	box.add_child(tr_)
	for i in tabs.size():
		var tb := Button.new()
		tb.text = tabs[i]
		tb.toggle_mode = true
		tb.button_pressed = i == cur
		tb.focus_mode = Control.FOCUS_NONE
		tb.custom_minimum_size = Vector2(120, 36)
		tb.add_theme_font_size_override("font_size", 16)
		var ix := i
		tb.pressed.connect(func(): on_tab.call(ix))
		tr_.add_child(tb)
		style_btn(tb, "tab")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 330)
	scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.custom_minimum_size = Vector2(800, 0)
	list.add_theme_constant_override("separation", 5)
	scroll.add_child(list)
	for r in rows:
		var pc := PanelContainer.new()
		var sb := _frame_style()
		sb.set_content_margin_all(6)
		if r.get("special", false) and not r["done"]:
			sb.bg_color = Color(0.08, 0.07, 0.08, 0.8)
			sb.border_color = Color(0.35, 0.3, 0.25)
		pc.add_theme_stylebox_override("panel", sb)
		list.add_child(pc)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		pc.add_child(h)
		var left := VBoxContainer.new()
		left.add_theme_constant_override("separation", 0)
		left.custom_minimum_size = Vector2(430, 0)
		h.add_child(left)
		var star := ""
		if r.get("special", false):
			star = "★ " if r["done"] else "☆ "
		else:
			star = "★%d  " % int(r["tiers"]) if int(r["tiers"]) > 0 else "☆  "
		var nl := _label(star + String(r["name"]), 13, left)
		nl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3) if (r.get("done", false) or int(r.get("tiers", 0)) > 0) else Color(0.85, 0.82, 0.75))
		var dl := _label(r["desc"], 10, left)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.custom_minimum_size = Vector2(430, 0)
		dl.modulate = Color(1, 1, 1, 0.75)
		var right := VBoxContainer.new()
		right.alignment = BoxContainer.ALIGNMENT_CENTER
		right.add_theme_constant_override("separation", 2)
		h.add_child(right)
		if r.get("special", false):
			var txt := String(r.get("date", "")) if r["done"] else ("%d/%d" % [int(r["v"]), int(r["goal"])] if int(r["goal"]) > 0 else "")
			if txt != "":
				var pl := _label(txt, 10, right)
				pl.modulate = Color(1, 1, 1, 0.6)
		elif r.get("max", false):
			_label(TranslationServer.translate("완료"), 11, right)
		else:
			var g := int(r["goal"])
			var pv := int(r["prev"])
			var v := int(r["v"])
			_progress(right, float(v - pv) / maxf(1.0, float(g - pv)), 320, "%s / %s" % [Rewards._num(mini(v, g)), Rewards._num(g)], Color(0.95, 0.75, 0.3))
			var rl := _label(TranslationServer.translate("보상: %s") % r["reward"], 9, right)
			rl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.65))
			rl.custom_minimum_size = Vector2(320, 0)
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_back_btn(on_back)


# ---------- 장비, 대장간 ----------
## 등급별 아이콘. 신화(5) 전용 그림이 없으면 전설 빛나는 판(_4_glow) → 전설 그림 순으로 대체한다.
## 장비 id의 아이콘: 보조 칸은 직업 아이콘, 목걸이는 반지 그림, 나머지는 칸·등급 그림
func gicon(id: String) -> String:
	var u := Data.unique(id)
	if u.is_empty():
		return "icon_chest"
	# 정식 장비 그림(docs/atlas/48, 49): gear_<직업|any>_<부위>_<종>. 세트 장비는 그 직업 0번 기본형
	var own := "gear_%s_%s_%d" % [str(u.get("cls", "any")), str(u["kind"]), int(u.get("ti", 0))]
	if atlas.has_frame(own):
		return own
	var ic := str(u.get("icon", ""))
	if ic != "" and atlas.has_frame(ic):
		return ic
	var k: String = u["kind"]
	if k == "neck":
		k = "ring"
	elif k == "offhand":
		k = "armor"
	return item_icon(k, Data.utier(id))


## 장비 아이콘 색: 접두어·기본형·세트 색을 흰색과 섞는다
func gicon_color(id: String) -> Color:
	var u := Data.unique(id)
	if u.is_empty():
		return Color.WHITE
	var c := Color.WHITE.lerp(Data.ucolor(id), 0.6)
	if u["kind"] == "neck":
		c = c * Color(1.0, 0.85, 0.6)
	return c


func item_icon(kind: String, tier: int) -> String:
	if kind == "offhand":
		return "icon_shield" if atlas.has_frame("icon_shield") else item_icon("armor", tier)
	if kind == "neck":
		kind = "ring"
	var n := "item_%s_%d" % [kind, tier]
	if atlas.has_frame(n):
		return n
	if atlas.has_frame("item_%s_4_glow" % kind):
		return "item_%s_4_glow" % kind
	return "item_%s_4" % kind


## 아틀라스 그림으로 9-slice 스타일을 만든다. 그림이 없으면 null
func _tex_style(name: String, margin: float, content: float) -> StyleBoxTexture:
	if not atlas.has_frame(name):
		return null
	var tb := StyleBoxTexture.new()
	tb.texture = atlas.texture
	tb.region_rect = atlas.region(name)
	tb.set_texture_margin_all(margin)
	tb.set_content_margin_all(content)
	return tb


## 희귀 장비 버튼: 분홍 테두리. 전용 아이콘(uitem_<id>, docs/atlas/47)이 있으면 바꿔 낀다
func _mark_unique(b: Button, uid: String = "", set_item: bool = true) -> void:
	if uid != "" and atlas.has_frame("uitem_" + uid):
		for c in b.get_children():
			if c is TextureRect:
				(c as TextureRect).texture = _atlas_tex("uitem_" + uid)
				break
	if not set_item:
		return
	for st in ["normal", "hover", "pressed"]:
		var sb := b.get_theme_stylebox(st) as StyleBoxFlat
		if sb:
			var x := sb.duplicate() as StyleBoxFlat
			x.border_color = Data.UNIQUE_COLOR
			x.set_border_width_all(4)
			b.add_theme_stylebox_override(st, x)


## _item_btn의 그림을 장비 id 그림·색으로 바꾼다 (등급 tier 그림)
func _retex(b: Button, id: String, tier: int) -> void:
	var u := Data.unique(id)
	var ic := gicon(id)
	if not u.is_empty() and str(u.get("icon", "")) == "" and u["kind"] != "neck":
		ic = item_icon(u["kind"], tier)
	for ch in b.get_children():
		if ch is TextureRect:
			ch.texture = _atlas_tex(ic)
			ch.modulate = gicon_color(id)
			break


func _item_btn(parent: Node, kind: String, tier: int, corner: String, cb: Callable, size: float = 76.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.08, 0.16, 0.9)
	sb.set_border_width_all(3)
	sb.border_color = Data.TIER_COLORS[tier - 1] if tier > 0 else Color(0.3, 0.28, 0.38)
	for st in ["normal", "hover", "pressed"]:
		var x := sb.duplicate() as StyleBoxFlat
		if st == "hover":
			x.bg_color = Color(0.18, 0.15, 0.26, 0.95)
		b.add_theme_stylebox_override(st, x)
	if tier > 0:
		var ic := TextureRect.new()
		ic.texture = _atlas_tex(item_icon(kind, tier))
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.set_anchors_preset(Control.PRESET_FULL_RECT)
		ic.offset_left = 6.0
		ic.offset_top = 6.0
		ic.offset_right = -6.0
		ic.offset_bottom = -6.0
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
		# 신화: 빛나는 판을 겹쳐 천천히 깜빡인다
		var glow := "item_%s_5_glow" % kind
		if tier == 5 and atlas.has_frame(glow):
			var gl := ic.duplicate() as TextureRect
			gl.texture = _atlas_tex(glow)
			gl.modulate.a = 0.0
			b.add_child(gl)
			gl.tree_entered.connect(func():
				var tw := gl.create_tween().set_loops()
				tw.tween_property(gl, "modulate:a", 1.0, 0.9)
				tw.tween_property(gl, "modulate:a", 0.0, 0.9)
				Ui._sync_loop(tw, 1.8), CONNECT_ONE_SHOT)
	if corner != "":
		var l := _label(corner, 15, b)
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.offset_right = -4.0
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if tier > 0 else HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM if tier > 0 else VERTICAL_ALIGNMENT_CENTER
		if tier == 0:
			l.modulate = Color(1, 1, 1, 0.4)
	b.pressed.connect(func(): cb.call())
	parent.add_child(b)
	return b


## slots: [{slot, kind, tier, uid}], items: [{kind, tier, count, uid}]. 장착칸을 누르면 해제, 가방 장비를 누르면 장착
## uid가 있으면 희귀 장비(분홍 테두리, ★). 희귀 장비를 누르면 on_unique(uid)
func gear_screen(slots: Array, items: Array, msg: String, stat_text: String,
		on_slot: Callable, on_item: Callable, on_forge: Callable, on_back: Callable, on_unique: Callable = Callable()) -> void:
	var box := _begin("장비", 30)
	_msg(box, msg)
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 8)
	box.add_child(srow)
	var short := {"helm": "투구", "armor": "갑옷", "gloves": "장갑", "boots": "장화", "ring": "반지"}
	for e in slots:
		var sl: String = e["slot"]
		var sb_ := _item_btn(srow, e["kind"], e["tier"], ("★" if e.get("uid", "") != "" else "") if e["tier"] > 0 else short[e["kind"]], func(): on_slot.call(sl), 84.0)
		if e.get("uid", "") != "":
			_mark_unique(sb_, e["uid"], e.get("set", true))
	var st := _label(stat_text, 14, box)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	var bl := _label("가방 (눌러서 장착, 장착칸을 누르면 해제)" if not items.is_empty() else "가방이 비어 있습니다. 엘리트와 보스가 떨어뜨리는 상자에서 장비를 얻습니다.", 14, box)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.modulate = Color(1, 1, 1, 0.7)
	if not items.is_empty():
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(760, 176)
		scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		box.add_child(scroll)
		var grid := GridContainer.new()
		grid.columns = 9
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		scroll.add_child(grid)
		for it in items:
			var k: String = it["kind"]
			var t: int = it["tier"]
			var uid: String = it.get("uid", "")
			if uid != "":
				_mark_unique(_item_btn(grid, k, t, "★x%d" % it["count"], func(): on_unique.call(uid)), uid, it.get("set", true))
			else:
				_item_btn(grid, k, t, "x%d" % it["count"], func(): on_item.call(k, t))
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	box.add_child(btns)
	_menu_btn(btns, "대장간 (합성)", on_forge, true, 260)
	_back_btn(on_back)


## rows: [{kind, tier, count}] (신화 제외). 같은 장비 FORGE_N개 → 한 등급 위 1개
func forge_screen(rows: Array, msg: String, on_combine: Callable, on_all: Callable, on_back: Callable, on_fuse: Callable = Callable()) -> void:
	var box := _begin("대장간", 30)
	var d := _label(TranslationServer.translate("같은 장비 %d개를 합쳐 한 등급 위 장비 1개를 만듭니다. 신화 등급은 여기서만 만들 수 있습니다.\n장착 중인 장비는 합성에 쓰이지 않습니다.") % Data.FORGE_N, 14, box)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.modulate = Color(1, 1, 1, 0.75)
	_msg(box, msg)
	var ready := 0
	if rows.is_empty():
		var e := _label("합성할 장비가 없습니다", 16, box)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(800, 250)
		scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		box.add_child(scroll)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 16)
		grid.add_theme_constant_override("v_separation", 8)
		scroll.add_child(grid)
		for r in rows:
			var k: String = r["kind"]
			var t: int = r["tier"]
			var c: int = r["count"]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			row.custom_minimum_size = Vector2(390, 0)
			grid.add_child(row)
			var rid: String = r.get("id", "")
			var b0 := _item_btn(row, k, t, "x%d" % c, func(): pass, 60.0)
			if rid != "":
				_retex(b0, rid, int(r["tier"]))
				b0.tooltip_text = Data.uname(rid)
			var arrow := _label("→", 18, row)
			arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var b1 := _item_btn(row, k, t + 1, "", func(): pass, 60.0)
			if rid != "":
				_retex(b1, rid, t + 1)
				var nl := _label(r.get("name", ""), 11, row)
				nl.custom_minimum_size = Vector2(110, 0)
				nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				nl.add_theme_color_override("font_color", r.get("color", Color.WHITE))
			var ok := c >= Data.FORGE_N
			if ok:
				ready += 1
			var b := _menu_btn(row, "합성" if ok else "%d/%d" % [c, Data.FORGE_N], func(): on_combine.call(rid if rid != "" else k, t), ok, 110)
			b.disabled = not ok
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	box.add_child(btns)
	var ab := _menu_btn(btns, "모두 합성", on_all, false, 220)
	ab.disabled = ready == 0
	if on_fuse.is_valid():
		_menu_btn(btns, "융합", on_fuse, true, 200)
	_back_btn(on_back)


## 창고 칸 띠: 가방 크기만큼 칸을 그리고, 무기가 차지한 칸은 그 무기 색으로 칠한다(무기마다 틈을 둔다)
## 무기고 장착 인형(디아블로식): 칸 위치(0~1)와 크기. 투구=머리, 목걸이=목 옆, 갑옷=가슴, 무기=오른손(화면 왼쪽),
## 보조=왼손(화면 오른쪽), 장갑=아래 왼쪽, 반지=허리 양옆, 장화=발
const ARMORY_DW := 250.0
const ARMORY_DH := 290.0
const ARMORY_POS := {"helm": [0.5, 0.1, 54], "neck": [0.8, 0.13, 40], "armor": [0.5, 0.42, 62],
	"weapon": [0.13, 0.38, 58], "offhand": [0.87, 0.38, 58], "gloves": [0.12, 0.68, 48],
	"ring1": [0.34, 0.72, 38], "ring2": [0.66, 0.72, 38], "boots": [0.5, 0.9, 52]}


class CapStrip:
	extends Control
	var cells: Array = []  # 차지한 칸 색 (무기마다 [색, 칸 수])
	var cap := 1
	const PER_ROW := 30

	func _draw() -> void:
		var rows := maxi(1, ceili(float(cap) / PER_ROW))
		var cw := size.x / PER_ROW
		var ch := minf(14.0, size.y / rows)
		var k := 0
		var flat: Array = []
		for c in cells:
			for j in int(c[1]):
				flat.append([c[0], j == 0])
		for i in cap:
			var x := (i % PER_ROW) * cw
			var y := (i / PER_ROW) * ch
			var r := Rect2(x + 1, y + 1, cw - 2, ch - 2)
			if i < flat.size():
				var col: Color = flat[i][0]
				draw_rect(r, col.darkened(0.15))
				draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), col.lightened(0.35))
				if flat[i][1] and i % PER_ROW != 0:
					draw_rect(Rect2(x - 1, y + 1, 2, ch - 2), Color(0.05, 0.03, 0.04))
			else:
				draw_rect(r, Color(0.2, 0.17, 0.15, 0.9))
				draw_rect(r, Color(0.4, 0.33, 0.25, 0.6), false, 1.0)
			k += 1


## 무기고(무기 + 장비). d: {cls_name, gold, msg, bag_load, bag_cap, cells[[색, 칸]], sel(키),
##   slots[칸 정보: 무기 1 + 장비 8, 빈 칸은 {key, slot, empty, label}], stats[{name,total,gear,color}], summary,
##   items[{key, id, kind(w|u), name, g, n, stats, size, icon, icon_color, color, bcol, equipped, sub, sell}], forge[{g, n}], sell_hot(키)}
## cb: prev_cls, next_cls, select(키), equip(키), unequip(키), sell(키), combine(g), forge, fuse, shop, back
func weapon_screen(d: Dictionary, cb: Dictionary) -> void:
	menu_key = "weapons:" + String(d["cls_name"])
	var box := _begin(tr("무기고"), 24)
	box.add_theme_constant_override("separation", 4)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 12)
	box.add_child(top)
	_menu_btn(top, "◀", cb["prev_cls"], false, 56).custom_minimum_size.y = 36
	var cl := _label(d["cls_name"], 18, top)
	cl.custom_minimum_size = Vector2(170, 0)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cl.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	_menu_btn(top, "▶", cb["next_cls"], false, 56).custom_minimum_size.y = 36
	top.add_child(_gold_chip(int(d["gold"])))
	_msg(box, d.get("msg", ""))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var sel: String = d.get("sel", "")
	var slots: Array = d.get("slots", [])
	var items: Array = d["items"]
	var cur: Dictionary = {}
	for it in slots + items:
		if it["key"] == sel:
			cur = it
	if cur.is_empty() and not slots.is_empty():
		cur = slots[0]

	# 왼쪽: 장착 칸(무기 + 장비 8) + 능력치 + 창고
	# 왼쪽: 장착 인형(디아블로처럼 내 모습 둘레에 부위별 칸) + 능력치
	var dollp := _wpanel(row, Vector2(272, 384))
	var eh := _label(tr("장착 (무기 · 장비)"), 13, dollp)
	eh.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	eh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var doll := PaperDoll.new()
	doll.custom_minimum_size = Vector2(ARMORY_DW, ARMORY_DH)
	doll.mouse_filter = Control.MOUSE_FILTER_PASS
	dollp.add_child(doll)
	var dtex: Texture2D = d.get("doll_tex")
	if dtex != null:
		# 내 모습: 어둡게 가라앉힌 전신 그림 + 희미한 테두리 빛(장비 칸이 돋보이게)
		var tsz := dtex.get_size()
		var sc := ARMORY_DH * 0.9 / maxf(1.0, tsz.y)
		var fsz := tsz * sc
		var fpos := Vector2((ARMORY_DW - fsz.x) * 0.5, ARMORY_DH * 0.05)
		for k in 2:
			var sh := TextureRect.new()
			sh.texture = dtex
			sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if fsz.y > tsz.y * 1.5 and tsz.y > 200.0 else CanvasItem.TEXTURE_FILTER_NEAREST
			sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var grow := 4.0 if k == 0 else 0.0
			sh.position = fpos - Vector2(grow, grow)
			sh.size = fsz + Vector2(grow, grow) * 2.0
			sh.modulate = Color(0.85, 0.62, 0.3, 0.28) if k == 0 else Color(0.3, 0.27, 0.34, 0.92)
			doll.add_child(sh)
	for it in slots:
		var key: String = String(it.get("slot", "weapon"))
		if not ARMORY_POS.has(key):
			continue
		var p: Array = ARMORY_POS[key]
		var side := float(p[2])
		# 칸 뒤 받침: 불투명한 어두운 판 + 금빛 테두리(내 모습 위에서도 칸이 또렷하게)
		var back := Panel.new()
		var bsb := StyleBoxFlat.new()
		bsb.bg_color = Color(0.05, 0.035, 0.05, 0.96)
		bsb.set_border_width_all(2)
		bsb.border_color = Color(0.55, 0.42, 0.22, 0.9)
		bsb.set_corner_radius_all(5)
		bsb.shadow_color = Color(0, 0, 0, 0.6)
		bsb.shadow_size = 4
		back.add_theme_stylebox_override("panel", bsb)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.position = Vector2(ARMORY_DW * float(p[0]), ARMORY_DH * float(p[1])) - Vector2(side, side) * 0.5 - Vector2(3, 3)
		back.size = Vector2(side + 6.0, side + 6.0)
		doll.add_child(back)
		var tile := _wtile(it, it["key"] == cur.get("key", ""), cb["select"], side)
		tile.position = Vector2(ARMORY_DW * float(p[0]), ARMORY_DH * float(p[1])) - Vector2(side, side) * 0.5
		tile.size = Vector2(side, side)
		doll.add_child(tile)
	doll.queue_redraw()
	var sg := HFlowContainer.new()
	sg.add_theme_constant_override("h_separation", 10)
	sg.add_theme_constant_override("v_separation", 0)
	sg.alignment = FlowContainer.ALIGNMENT_CENTER
	dollp.add_child(sg)
	for e in d.get("stats", []):
		var t := "%s %d" % [tr(e["name"]), int(e["total"])]
		if float(e["gear"]) > 0.0:
			t += "(+%d)" % int(e["gear"])
		_label(t, 11, sg).add_theme_color_override("font_color", e["color"])
	# 가운데: 창고
	var left := _wpanel(row, Vector2(286, 384))
	var load_ := int(d["bag_load"])
	var cap := int(d["bag_cap"])
	var hr := HBoxContainer.new()
	hr.add_theme_constant_override("separation", 10)
	left.add_child(hr)
	var ht := _label(tr("창고"), 14, hr)
	ht.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	var r := float(load_) / maxf(1.0, float(cap))
	var lt := _label(tr("%d / %d칸") % [load_, cap], 14, hr)
	lt.add_theme_color_override("font_color", Color(0.5, 0.95, 0.5) if r < 0.8 else (Color(1.0, 0.8, 0.3) if r < 1.0 else Color(1.0, 0.4, 0.35)))
	var strip := CapStrip.new()
	strip.cap = cap
	strip.cells = d.get("cells", [])
	strip.custom_minimum_size = Vector2(264, 9.0 * maxi(1, ceili(float(cap) / CapStrip.PER_ROW)))
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(strip)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(266, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid)
	for it in items:
		grid.add_child(_wtile(it, it["key"] == cur.get("key", ""), cb["select"], 62.0))
	if items.is_empty():
		var el := _label(tr("가방이 비었다. 던전에서 무기와 장비를 찾자"), 12, left)
		el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		el.custom_minimum_size = Vector2(260, 0)
		el.modulate = Color(1, 1, 1, 0.5)

	# 오른쪽: 고른 칸 자세히 + 장착/해제/판매 (+ 무기 합성)
	var right := _wpanel(row, Vector2(340, 384))
	if cur.get("empty", false):
		var nl := _label(tr("빈 칸: %s") % cur.get("label", ""), 15, right)
		nl.add_theme_color_override("font_color", Color(0.85, 0.8, 0.7))
		var hl := _label(tr("창고에서 장비를 눌러 고른 뒤 장착하세요"), 12, right)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.custom_minimum_size = Vector2(320, 0)
		hl.modulate = Color(1, 1, 1, 0.65)
	elif not cur.is_empty():
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		right.add_child(hb)
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(60, 60)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if cur.get("icon", "") != "" and atlas.has_frame(cur["icon"]):
			ic.texture = _atlas_tex(cur["icon"])
			ic.modulate = cur.get("icon_color", Color.WHITE)
		hb.add_child(ic)
		var nv := VBoxContainer.new()
		nv.add_theme_constant_override("separation", 0)
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(nv)
		var bcol: Color = cur.get("bcol", Color.WHITE)
		var nm := _label(cur["name"], 15, nv)
		nm.add_theme_color_override("font_color", cur.get("color", bcol))
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.custom_minimum_size = Vector2(240, 0)
		var sub := "%s · %s" % [cur.get("sub", ""), tr("%d칸") % int(cur.get("size", 1))]
		if int(cur.get("n", 1)) > 1:
			sub += "  x%d" % int(cur["n"])
		_label(sub, 11, nv).add_theme_color_override("font_color", bcol)
		var sscroll := ScrollContainer.new()
		sscroll.custom_minimum_size = Vector2(320, 112 if cur.get("kind", "w") == "w" else 200)
		sscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		right.add_child(sscroll)
		# 능력치와 장비 특성 설명을 한 스크롤에 넣는다. 예전엔 특성 설명이 패널 아래에 붙어 패널이 길어지고
		# 아래 버튼(오늘의 무기 상점, 대장간)이 화면 밖으로 밀렸다.
		var sv := VBoxContainer.new()
		sv.add_theme_constant_override("separation", 6)
		sscroll.add_child(sv)
		var stt := _label(cur.get("stats", ""), 11, sv)
		stt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stt.custom_minimum_size = Vector2(308, 0)
		if cur.get("kind", "w") != "w" and d.get("summary", "") != "":
			var sm0 := _label(d["summary"], 11, sv)
			sm0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sm0.custom_minimum_size = Vector2(308, 0)
			sm0.modulate = Color(1, 1, 1, 0.7)
		var br := HBoxContainer.new()
		br.alignment = BoxContainer.ALIGNMENT_CENTER
		br.add_theme_constant_override("separation", 8)
		right.add_child(br)
		var key: String = cur["key"]
		if key.begins_with("we:"):
			_menu_btn(br, tr("장착 중"), func(): pass, false, 150).disabled = true
		elif key.begins_with("e:"):
			_menu_btn(br, tr("해제"), func(): cb["unequip"].call(key), false, 150).custom_minimum_size.y = 44
		else:
			_menu_btn(br, tr("장착"), func(): cb["equip"].call(key), true, 140).custom_minimum_size.y = 44
			var hot: bool = d.get("sell_hot", "") == key
			var sb_ := _menu_btn(br, (tr("확인 %dG") if hot else tr("판매 %dG")) % int(cur.get("sell", 0)), func(): cb["sell"].call(key), false, 140)
			sb_.custom_minimum_size.y = 44
			if hot:
				sb_.add_theme_color_override("font_color", Color(1.0, 0.55, 0.4))
	if cur.get("kind", "w") == "w" and not cur.get("empty", false):
		var fh := _label(tr("합성: 같은 등급 %d개 → 한 등급 위 무작위 1개") % Data.FORGE_N, 11, right)
		fh.modulate = Color(1, 1, 1, 0.65)
		var fg := GridContainer.new()
		fg.columns = 3
		fg.add_theme_constant_override("h_separation", 4)
		fg.add_theme_constant_override("v_separation", 4)
		right.add_child(fg)
		for f in d["forge"]:
			var fgr: int = f["g"]
			var n: int = f["n"]
			var t := "%s %d/%d" % [tr(Data.WGRADE_NAMES[fgr - 1]), n, Data.FORGE_N]
			var fbtn := _menu_btn(fg, t, func(): cb["combine"].call(fgr), n >= Data.FORGE_N, 104)
			fbtn.custom_minimum_size.y = 32
			_tight(fbtn)
			fbtn.add_theme_font_size_override("font_size", fs(11))
			fbtn.add_theme_color_override("font_color", Data.WGRADE_COLORS[fgr - 1])
			fbtn.disabled = n < Data.FORGE_N
	elif d.get("summary", "") != "" and (cur.is_empty() or cur.get("empty", false)):
		var sm := _label(d["summary"], 11, right)
		sm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sm.custom_minimum_size = Vector2(320, 0)
		sm.modulate = Color(1, 1, 1, 0.7)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	box.add_child(btns)
	if cb.has("shop"):
		_menu_btn(btns, tr("오늘의 무기 상점"), cb["shop"], false, 210, "icon_gold").custom_minimum_size.y = 40
	if cb.has("forge"):
		_menu_btn(btns, tr("대장간"), cb["forge"], false, 150, "icon_hammer").custom_minimum_size.y = 40
	if cb.has("fuse"):
		_menu_btn(btns, "융합", cb["fuse"], false, 140).custom_minimum_size.y = 40
	_back_btn(cb["back"])


## 무기·장비 칸 하나: 등급 색 테두리, 아이콘, 개수, 장착 표시. 빈 장비 칸은 부위 이름. 누르면 고른다(키)
func _wtile(it: Dictionary, picked: bool, on_pick: Callable, side: float = 70.0) -> Control:
	var bcol: Color = it.get("bcol", Data.WGRADE_COLORS[clampi(int(it.get("g", 1)), 1, Data.WGRADE_COLORS.size()) - 1])
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(side, side)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.16, 0.12, 0.1, 0.95) if not it.get("equipped", false) else Color(0.25, 0.2, 0.08, 0.98)
	if it.get("empty", false):
		sb.bg_color = Color(0.1, 0.08, 0.07, 0.9)
	sb.border_color = Color(1.0, 0.9, 0.4) if picked else bcol * Color(1, 1, 1, 0.8)
	sb.set_border_width_all(4 if picked else 2)
	sb.set_corner_radius_all(6)
	for s in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(s, sb)
	var key: String = it["key"]
	b.pressed.connect(func(): on_pick.call(key))
	if it.get("empty", false):
		var el := _label(it.get("label", ""), 10, b)
		el.set_anchors_preset(Control.PRESET_FULL_RECT)
		el.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		el.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		el.modulate = Color(1, 1, 1, 0.45)
		_fit_label_font(el, side - 6.0, 7)
		return b
	var ic := TextureRect.new()
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	ic.offset_left = 6
	ic.offset_top = 5
	ic.offset_right = -6
	ic.offset_bottom = -8
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if it.get("icon", "") != "" and atlas.has_frame(it["icon"]):
		ic.texture = _atlas_tex(it["icon"])
		ic.modulate = it.get("icon_color", Color.WHITE)
	b.add_child(ic)
	# 아래 띠: 등급 색
	var band := ColorRect.new()
	band.color = it.get("color", bcol)
	band.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	band.offset_top = -6
	band.offset_left = 4
	band.offset_right = -4
	band.offset_bottom = -3
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(band)
	if int(it.get("n", 1)) > 1:
		var nl := _label("x%d" % int(it["n"]), 10, b)
		nl.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		nl.offset_left = -30
		nl.offset_right = -4
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if it.get("kind", "w") == "w" and it.get("equipped", false):
		var el := _label(tr("무기"), 10, b)
		el.position = Vector2(4, 0)
		_fit_label_font(el, side - 8.0, 7)
		el.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	return b


## 대장간 융합. d: {mode("w"|"g"), title, msg, stones, items[{key, icon, icon_color, name, color, desc, btn, disabled}],
##   picked[{key, icon, icon_color, name, color}], mats[{id, name, have, on, icon, icon_color}], odds(문장), can_fuse}
## cb: mode(m), prev/next(무기 직업 바꾸기), add(key), remove(i), mat(id), fuse, back
func fuse_screen(d: Dictionary, cb: Dictionary) -> void:
	var box := _begin(tr("대장간 · 융합"), 26)
	box.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 10)
	box.add_child(top)
	for m in [["w", "무기 융합"], ["g", "장비 융합"]]:
		var tb := Button.new()
		tb.text = tr(m[1])
		tb.toggle_mode = true
		tb.button_pressed = d["mode"] == m[0]
		tb.focus_mode = Control.FOCUS_NONE
		tb.custom_minimum_size = Vector2(150, 38)
		tb.add_theme_font_size_override("font_size", fs(15))
		style_btn(tb, "tab")
		var mk: String = m[0]
		tb.pressed.connect(func(): cb["mode"].call(mk))
		top.add_child(tb)
	if d["mode"] == "w":
		_menu_btn(top, "◀", cb["prev"], false, 50)
		var cl := _label(d["title"], 17, top)
		cl.custom_minimum_size = Vector2(120, 0)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
		_menu_btn(top, "▶", cb["next"], false, 50)
	var st := _label(tr("융합석 %d개") % int(d["stones"]), 15, top)
	st.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0))
	_msg(box, d.get("msg", ""))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	# 왼쪽: 가방 (누르면 넣기)
	var left := _wpanel(row, Vector2(460, 318))
	_label(tr("가방 (누르면 융합 칸에 넣는다)"), 12, left).modulate = Color(1, 1, 1, 0.6)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(450, 288)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	if (d["items"] as Array).is_empty():
		_label(tr("융합할 아이템이 없다"), 14, list).modulate = Color(1, 1, 1, 0.5)
	for it in d["items"]:
		list.add_child(_store_row(it, cb["add"]))
	# 오른쪽: 융합 칸, 재료, 확률
	var right := _wpanel(row, Vector2(400, 318))
	right.add_theme_constant_override("separation", 5)
	_label(tr("융합 칸 (%d~%d개, 누르면 빼기)") % [Data.FUSE_MIN, Data.FUSE_MAX], 12, right).modulate = Color(1, 1, 1, 0.6)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 6)
	right.add_child(slots)
	var picked: Array = d["picked"]
	for i in Data.FUSE_MAX:
		var b := Button.new()
		b.custom_minimum_size = Vector2(56, 56)
		b.focus_mode = Control.FOCUS_NONE
		b.expand_icon = true
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.06, 0.12)
		sb.set_border_width_all(2)
		sb.border_color = Color(0.4, 0.35, 0.25)
		sb.set_content_margin_all(6)
		if i < picked.size():
			var pk: Dictionary = picked[i]
			sb.border_color = pk.get("color", Color.WHITE)
			if atlas.has_frame(pk["icon"]):
				b.icon = _atlas_tex(pk["icon"])
				b.add_theme_color_override("icon_normal_color", pk.get("icon_color", Color.WHITE))
				b.add_theme_color_override("icon_hover_color", pk.get("icon_color", Color.WHITE))
				b.add_theme_color_override("icon_pressed_color", pk.get("icon_color", Color.WHITE))
			b.tooltip_text = pk.get("name", "")
			var ix := i
			b.pressed.connect(func(): cb["remove"].call(ix))
		else:
			b.disabled = true
		for stn in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(stn, sb)
		slots.add_child(b)
	var names := _label(", ".join(picked.map(func(x): return x["name"])) if not picked.is_empty() else tr("비어 있음"), 11, right)
	names.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	names.custom_minimum_size = Vector2(380, 0)
	names.max_lines_visible = 2
	names.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 6)
	right.add_child(mrow)
	for m in d["mats"]:
		var mb := Button.new()
		mb.toggle_mode = true
		mb.button_pressed = m["on"]
		mb.text = "%d · %s" % [int(m["have"]), m["name"]]
		mb.custom_minimum_size = Vector2(122, 38)
		mb.clip_text = true
		mb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		mb.tooltip_text = mb.text
		mb.focus_mode = Control.FOCUS_NONE
		mb.add_theme_font_size_override("font_size", fs(11))
		mb.disabled = int(m["have"]) <= 0 and not m["on"]
		var mid: String = m["id"]
		mb.pressed.connect(func(): cb["mat"].call(mid))
		mrow.add_child(mb)
	var od := _label(d["odds"], 12, right)
	od.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	od.custom_minimum_size = Vector2(380, 0)
	var fb := _menu_btn(right, "융합하기", cb["fuse"], true, 380)
	fb.disabled = not d["can_fuse"]
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(btns)
	_back_btn(cb["back"])


func _wpanel(parent: Node, size: Vector2) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.075, 0.07, 0.92)
	sb.set_border_width_all(2)
	sb.border_color = Color(0.62, 0.46, 0.24)
	sb.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	panel.add_child(v)
	return v


## 무기 한 줄: 아이콘 + 이름(등급 색) + 능력치
func _wline(parent: Node, it: Dictionary, size: int) -> void:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	parent.add_child(hb)
	var g := int(it.get("g", 1))
	if it.get("icon", "") != "" and atlas.has_frame(it["icon"]):
		var ic := TextureRect.new()
		ic.texture = _atlas_tex(it["icon"])
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.custom_minimum_size = Vector2(56, 56)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.modulate = it.get("icon_color", Color.WHITE)
		hb.add_child(ic)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	hb.add_child(v)
	var nm := _label("[%s] %s" % [tr(Data.WGRADE_NAMES[g - 1]), it.get("name", "")], size, v)
	nm.add_theme_color_override("font_color", Data.WGRADE_COLORS[g - 1])
	var st := _label(it.get("stats", ""), 11, v)
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.custom_minimum_size = Vector2(330, 0)


## 정령과의 대화. lines: [{name, text, icon, color, name_color, left}]. 한 줄씩 넘기고, 마지막 줄에서 계약/거절을 고른다.
func spirit_talk(lines: Array, info: String, accept: String, refuse: String, on_accept: Callable, on_refuse: Callable, idx: int = 0) -> void:
	var box := _begin("", 10, false)
	box.alignment = BoxContainer.ALIGNMENT_END
	var l: Dictionary = lines[idx]
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(880, 220)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.05, 0.12, 0.96)
	sb.set_border_width_all(3)
	sb.border_color = l["name_color"]
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", sb)
	box.add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	panel.add_child(hb)
	var ic := TextureRect.new()
	ic.texture = _atlas_tex(l["icon"])
	ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ic.custom_minimum_size = Vector2(150, 150)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.modulate = l["color"]
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	if l["left"]:
		hb.add_child(ic)
		hb.add_child(v)
	else:
		hb.add_child(v)
		hb.add_child(ic)
	var nm := _label(l["name"], 20, v)
	nm.add_theme_color_override("font_color", l["name_color"])
	var tx := _label(l["text"], 18, v)
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tx.custom_minimum_size = Vector2(640, 0)
	tx.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tx.visible_ratio = 0.0
	var tw := tx.create_tween()
	tw.tween_property(tx, "visible_ratio", 1.0, clampf(l["text"].length() * 0.03, 0.3, 1.5))
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_END
	btns.add_theme_constant_override("separation", 12)
	v.add_child(btns)
	if idx < lines.size() - 1:
		_menu_btn(btns, tr("다음 ▶"), func(): spirit_talk(lines, info, accept, refuse, on_accept, on_refuse, idx + 1), true, 200)
		pick_cb = func(_i: int): spirit_talk(lines, info, accept, refuse, on_accept, on_refuse, idx + 1)
	else:
		var inf := _label(info, 13, v)
		inf.modulate = Color(1, 1, 1, 0.7)
		v.move_child(inf, v.get_child_count() - 2)
		_menu_btn(btns, refuse, on_refuse, false, 180)
		_menu_btn(btns, accept, on_accept, true, 340)
		pick_cb = func(i: int): (on_accept if i == 0 else on_refuse).call()
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 20)
	box.add_child(sp)


# ---------- 유니크 획득 연출 ----------
## 판 중 유니크(세트 장비, 유니크·전설 무기)를 얻으면 화면이 어두워지고 빛줄기 + 큰 그림 + 이름이 2.6초 동안 뜬다.
## 입력은 막지 않는다(mouse_filter IGNORE). 게임은 main이 잠시 느리게 돌린다.
## 메뉴 배경: 던전 그림이 천천히 밀리고 확대되며, 횃불 빛이 깜박이고 불씨와 먼지가 떠오른다.
class MenuBg extends Control:
	var tex: Texture2D
	var dim := 0.6
	var main := false
	var t := 0.0
	var parts: Array = []   # [x, y, vx, vy, 수명, 크기, 종류(0 불씨, 1 먼지)]
	## 메뉴를 다시 그려도(무기 칸 누르기 등) 배경 움직임과 불씨가 처음부터 다시 시작하지 않게 이어 쓴다
	static var clock := -1.0
	static var shared_parts: Array = []
	func _ready() -> void:
		if clock < 0.0:
			clock = randf() * 30.0
		t = clock
		if shared_parts.is_empty():
			for i in 46:
				shared_parts.append(_spawn(true))
		parts = shared_parts
	func _spawn(any_y: bool) -> Array:
		var ember := randf() < 0.6
		var sz := get_viewport_rect().size
		var x := randf() * sz.x
		var y := randf() * sz.y if any_y else sz.y + 8.0
		if ember:
			return [x, y, randf_range(-8, 8), -randf_range(18, 46), randf_range(4, 9), randf_range(1.2, 2.6), 0]
		return [x, y, randf_range(4, 12), -randf_range(2, 7), randf_range(8, 16), randf_range(0.8, 1.6), 1]
	func _process(dt: float) -> void:
		t += dt
		clock = t
		var sz := size
		for p in parts:
			p[0] += (p[2] + sin(t * 1.3 + p[1] * 0.02) * 6.0) * dt
			p[1] += p[3] * dt
			p[4] -= dt
			if p[4] <= 0.0 or p[1] < -10.0 or p[0] < -10.0 or p[0] > sz.x + 10.0:
				var q := _spawn(false)
				for k in q.size():
					p[k] = q[k]
		queue_redraw()
	func _draw() -> void:
		var sz := size
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.05, 0.03, 0.07))
		if tex:
			# 천천히 확대·이동(켄 번스)
			var ts := tex.get_size()
			var cover := maxf(sz.x / ts.x, sz.y / ts.y)
			var zoom := cover * (1.06 + 0.04 * sin(t * 0.09))
			var ds := ts * zoom
			var free := ds - sz
			var off := Vector2(-free.x * (0.5 + 0.45 * sin(t * 0.05)), -free.y * (0.5 + 0.45 * cos(t * 0.037)))
			draw_texture_rect(tex, Rect2(off, ds), false)
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.04, 0.02, 0.06, dim))
		# 메인 화면: 배경 그림 아래쪽의 영웅 그림(판 중 모습과 다르다)을 어둠으로 덮는다. 가운데 무대의 주인공만 보이게
		if main:
			var y0 := sz.y * 0.56
			var y1 := sz.y * 0.74
			for k in 16:
				var a := (k + 1) / 16.0
				draw_rect(Rect2(0.0, y0 + (y1 - y0) * k / 16.0, sz.x, (y1 - y0) / 16.0 + 1.0), Color(0.03, 0.015, 0.04, 0.96 * a))
			draw_rect(Rect2(0.0, y1, sz.x, sz.y - y1), Color(0.03, 0.015, 0.04, 0.96))
		# 횃불 빛: 양옆 아래에서 깜박이는 주황 빛
		var fl1 := 0.75 + 0.15 * sin(t * 7.3) + 0.1 * sin(t * 13.1 + 1.0)
		var fl2 := 0.75 + 0.15 * sin(t * 6.1 + 2.0) + 0.1 * sin(t * 11.7)
		for side in 2:
			var fl := fl1 if side == 0 else fl2
			var c := Vector2(sz.x * (0.06 if side == 0 else 0.94), sz.y * 0.62)
			for k in 5:
				var r := (60.0 + k * 42.0) * (0.92 + 0.08 * fl)
				draw_circle(c, r, Color(1.0, 0.55, 0.18, 0.035 * fl * (1.0 if main else 0.7)))
		# 아래쪽 안개
		var fog := 0.05 + 0.02 * sin(t * 0.4)
		for k in 4:
			var y := sz.y - 30.0 - k * 26.0
			var x0 := fmod(t * (8.0 + k * 3.0), sz.x)
			draw_rect(Rect2(x0 - sz.x, y, sz.x * 2.0, 30.0), Color(0.6, 0.55, 0.7, fog * (1.0 - k * 0.2)))
		# 불씨와 먼지
		for p in parts:
			var life: float = p[4]
			var a := clampf(life / 2.0, 0.0, 1.0)
			if p[6] == 0:
				var tw := 0.6 + 0.4 * sin(t * 9.0 + p[0])
				draw_circle(Vector2(p[0], p[1]), p[5] * 2.4, Color(1.0, 0.45, 0.1, 0.12 * a * tw))
				draw_circle(Vector2(p[0], p[1]), p[5], Color(1.0, 0.8, 0.35, 0.85 * a * tw))
			else:
				draw_circle(Vector2(p[0], p[1]), p[5], Color(0.85, 0.8, 0.95, 0.22 * a))
		# 가장자리 어둡게(비네트)
		var vg := 70.0
		draw_rect(Rect2(0, 0, sz.x, vg), Color(0, 0, 0, 0.25))
		draw_rect(Rect2(0, sz.y - vg * 0.6, sz.x, vg * 0.6), Color(0, 0, 0, 0.2))


## 융합 연출: 재료가 원을 그리며 빨려 들어가고(점점 빨라지는 틱 소리 + 차오르는 소리), 번쩍인 뒤 결과가 나온다.
## 결과 색: 너프 빨강, 비슷 흰색, 상승 초록, 유니크 분홍(빛줄기). 결과가 나온 뒤 누르면 닫힌다.
class FuseAnim extends Control:
	## 융합 연출 (2026-12-09 화려하게): 차오르기(마법진 3겹 + 룬, 재료가 꼬리를 끌며 빨려 들고 빛줄기·번개, 마지막에 안으로 응축)
	## → 공개(섬광, 충격파 3겹, 등급별: 상승 빛기둥과 별, 유니크 무지개 빛살·연속 폭죽·두 번째 섬광, 너프 금 간 결과와 회색 연기)
	## → 결과 카드(색 테두리, 이름, 효과)
	const CHARGE := 2.3
	const IMPLODE := 0.22
	var ui_ref
	var picks: Array = []        # [{icon, icon_color, color, name}]
	var res: Dictionary = {}     # {icon, icon_color, color, name, desc}
	var kind := "similar"
	var msg := ""
	var snd: Callable            # snd(key, alt, vol_db, pitch)
	var on_done: Callable
	var t := 0.0
	var next_tick := 0.0
	var ticks := 0
	var revealed := false
	var sparks: Array = []       # [pos, vel, life, col, 크기, 모양(0 점, 1 별, 2 연기), 중력]
	var bolts: Array = []        # 번개 선 [PackedVector2Array, life, col]
	var bursts_left: Array = []  # 유니크 연속 폭죽 시각
	var cracks: Array = []       # 너프 금 [PackedVector2Array]
	var shake := 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		process_mode = Node.PROCESS_MODE_ALWAYS
		snd.call("fuse_charge", "evolve", -4.0, 1.0)
	func _kcol() -> Color:
		match kind:
			"unique": return Color(1.0, 0.45, 0.85)
			"up": return Color(0.45, 1.0, 0.5)
			"nerf": return Color(1.0, 0.35, 0.3)
		return Color(0.85, 0.9, 1.0)
	func _center() -> Vector2:
		return size * 0.5 + Vector2(0, -40)
	func _spark(p: Vector2, v: Vector2, life: float, col: Color, sz: float = 2.5, shape: int = 0, grav: float = 0.0) -> void:
		if sparks.size() < 420:
			sparks.append([p, v, life, col, sz, shape, grav])
	func _burst(c: Vector2, n: int, col: Color, spd: float, star: bool) -> void:
		for i in n:
			var a := randf() * TAU
			var cc := col.lerp(Color.WHITE, randf() * 0.5)
			if kind == "unique":
				cc = Color.from_hsv(randf(), 0.55, 1.0)
			_spark(c, Vector2.from_angle(a) * randf_range(spd * 0.3, spd), randf_range(0.7, 1.6), cc,
				randf_range(2.0, 4.5), 1 if star and randf() < 0.5 else 0, 260.0 if star else 0.0)
	func _bolt(a: Vector2, b: Vector2, col: Color) -> void:
		var pts := PackedVector2Array([a])
		var n := 7
		for i in range(1, n):
			var q := a.lerp(b, float(i) / n)
			pts.append(q + (b - a).orthogonal().normalized() * randf_range(-14.0, 14.0))
		pts.append(b)
		bolts.append([pts, 0.12, col])
	func _process(dt: float) -> void:
		t += dt
		var c := _center()
		var k := clampf(t / CHARGE, 0.0, 1.0)
		if not revealed:
			# 틱 간격이 점점 짧아지고 음이 올라간다
			if t >= next_tick and t < CHARGE - 0.1:
				snd.call("fuse_tick", "xp", -8.0, 0.8 + k * 1.1)
				ticks += 1
				next_tick = t + lerpf(0.32, 0.05, k)
			# 가운데로 모이는 불티 (점점 많이)
			for j in (1 if k < 0.5 else 2):
				var a := randf() * TAU
				var r := randf_range(170.0, 300.0)
				_spark(c + Vector2.from_angle(a) * r, -Vector2.from_angle(a) * randf_range(160.0, 300.0) * (1.0 + k), 0.85,
					Color(1.0, 0.85, 0.5).lerp(Color(0.75, 0.6, 1.0), randf()), randf_range(1.5, 3.0))
			# 번개: 재료 → 가운데, 가운데 둘레
			if k > 0.35 and randf() < 0.25 + 0.5 * k:
				var a2 := randf() * TAU
				_bolt(c + Vector2.from_angle(a2) * randf_range(30.0, 90.0) * (1.2 - k), c + Vector2.from_angle(a2 + randf_range(-1.0, 1.0)) * randf_range(60.0, 140.0) * (1.2 - k), Color(0.85, 0.8, 1.0))
			shake = 7.0 * k * k
			if t >= CHARGE:
				_reveal(c)
		else:
			var rt := t - CHARGE
			# 유니크: 연속 폭죽 + 두 번째 섬광
			while not bursts_left.is_empty() and rt >= float(bursts_left[0]):
				bursts_left.pop_front()
				var p := c + Vector2(randf_range(-220.0, 220.0), randf_range(-150.0, 40.0))
				_burst(p, 40, _kcol(), 320.0, true)
				snd.call("fuse_tick", "xp", -6.0, 1.6 + randf() * 0.4)
			# 상승·유니크: 위에서 별가루가 내린다
			if (kind == "up" or kind == "unique") and rt < 3.0 and randf() < (0.6 if kind == "unique" else 0.35):
				var col := _kcol() if kind == "up" else Color.from_hsv(randf(), 0.5, 1.0)
				_spark(Vector2(randf() * size.x, -10.0), Vector2(randf_range(-20.0, 20.0), randf_range(60.0, 140.0)), 4.0, col, randf_range(2.0, 3.5), 1, 30.0)
			# 너프: 회색 연기가 피어오른다
			if kind == "nerf" and rt < 1.6 and randf() < 0.6:
				_spark(c + Vector2(randf_range(-50.0, 50.0), randf_range(-10.0, 40.0)), Vector2(randf_range(-15.0, 15.0), randf_range(-60.0, -30.0)),
					randf_range(1.0, 1.8), Color(0.5, 0.48, 0.5), randf_range(10.0, 18.0), 2, 0.0)
			shake = maxf(0.0, shake - dt * (18.0 if kind == "unique" else 30.0))
		for sp in sparks:
			sp[1].y += float(sp[6]) * dt
			sp[0] += sp[1] * dt
			sp[2] -= dt
			if revealed and int(sp[5]) != 2:
				sp[1] *= 0.975
		sparks = sparks.filter(func(sp): return sp[2] > 0.0)
		for b in bolts:
			b[1] -= dt
		bolts = bolts.filter(func(b): return b[1] > 0.0)
		position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
		queue_redraw()
	func _reveal(c: Vector2) -> void:
		revealed = true
		var key: String = {"nerf": "fuse_reveal_bad", "similar": "fuse_reveal_ok", "up": "fuse_reveal_good", "unique": "fuse_reveal_great"}.get(kind, "fuse_reveal_ok")
		var alt: String = {"nerf": "dark", "similar": "chest", "up": "evolve", "unique": "evolve"}.get(kind, "chest")
		snd.call(key, alt, -2.0, 1.0)
		var col := _kcol()
		match kind:
			"unique":
				_burst(c, 110, col, 520.0, true)
				bursts_left = [0.45, 0.75, 1.05, 1.4, 1.8]
				shake = 16.0
			"up":
				_burst(c, 70, col, 440.0, true)
				shake = 11.0
			"nerf":
				_burst(c, 18, Color(0.6, 0.55, 0.55), 220.0, false)
				shake = 9.0
				for i in 5:
					var a := randf() * TAU
					var pts := PackedVector2Array([c])
					var p := c
					for j in 4:
						p += Vector2.from_angle(a + randf_range(-0.5, 0.5)) * randf_range(12.0, 22.0)
						pts.append(p)
					cracks.append(pts)
			_:
				_burst(c, 36, col, 340.0, false)
				shake = 8.0
		# 결과 카드 글자
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_END
		v.add_theme_constant_override("separation", 4)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(v)
		var nl: Label = ui_ref._label(msg, 24, v)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.add_theme_color_override("font_color", col.lightened(0.2))
		nl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		nl.add_theme_constant_override("outline_size", 8)
		var ds: String = res.get("desc", "")
		if ds != "":
			var dl: Label = ui_ref._label(ds, 12, v)
			dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.custom_minimum_size = Vector2(620, 0)
			dl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			dl.max_lines_visible = 3
			dl.modulate = Color(1, 1, 1, 0.85)
		var tl: Label = ui_ref._label(tr("누르면 계속"), 14, v)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.modulate = Color(1, 1, 1, 0.6)
		var pad := Control.new()
		pad.custom_minimum_size = Vector2(0, 26)
		v.add_child(pad)
		v.modulate.a = 0.0
		v.scale = Vector2(1, 1)
		create_tween().tween_property(v, "modulate:a", 1.0, 0.3).set_delay(0.3)
	func _gui_input(ev: InputEvent) -> void:
		var press: bool = (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed)
		if press and revealed and t > CHARGE + 0.5:
			accept_event()
			_finish()
		elif press and not revealed and t > 0.4:
			# 기다리기 싫으면 누르면 바로 결과
			accept_event()
			t = CHARGE
	func _unhandled_input(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_accept") and revealed and t > CHARGE + 0.5:
			_finish()
	func _finish() -> void:
		if is_queued_for_deletion():
			return
		queue_free()
		if on_done.is_valid():
			on_done.call()
	func _icon(id: String, pos: Vector2, sz: float, col: Color) -> void:
		if id == "" or not ui_ref.atlas.has_frame(id):
			draw_circle(pos, sz * 0.3, col)
			return
		var reg: Rect2 = ui_ref.atlas.region(id)
		var sc := sz / maxf(reg.size.x, reg.size.y)
		var ds := reg.size * sc
		draw_texture_rect_region(ui_ref.atlas.texture, Rect2(pos - ds * 0.5, ds), reg, col)
	func _star(p: Vector2, r: float, col: Color, rot: float) -> void:
		var pts := PackedVector2Array()
		for i in 8:
			var a := rot + TAU * i / 8.0
			pts.append(p + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.35))
		draw_colored_polygon(pts, col)
	func _ring_marks(c: Vector2, r: float, n: int, rot: float, col: Color, s: float) -> void:
		for q in n:
			var a := rot + TAU * q / n
			var p := c + Vector2.from_angle(a) * r
			var d := Vector2.from_angle(a)
			var o := d.orthogonal()
			draw_colored_polygon(PackedVector2Array([p + d * s, p + o * s * 0.6, p - d * s, p - o * s * 0.6]), col)
	func _draw() -> void:
		var sz := size
		var c := _center()
		var k := clampf(t / CHARGE, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.02, 0.01, 0.04, 0.6 + 0.3 * minf(t * 3.0, 1.0)))
		var rc := Color(0.7, 0.55, 1.0) if not revealed else _kcol()
		var rt := t - CHARGE
		# 가장자리 어둠이 숨 쉰다
		var vig := 0.25 + 0.25 * k + 0.08 * sin(t * 8.0) * k
		for e in 6:
			var w := 30.0 + e * 22.0
			draw_rect(Rect2(Vector2.ZERO, sz), Color(0, 0, 0, vig * 0.18), false, w)
		# 마법진: 세 겹 고리 + 룬 + 안쪽 육망성 (공개 뒤에는 결과 색으로 천천히 퍼진다)
		var grow := 1.0 if not revealed else 1.0 + minf(rt, 1.5) * 0.25
		var fade := 1.0 if not revealed else maxf(0.25, 1.0 - rt * 0.5)
		for ring in 3:
			var rr := (190.0 - ring * 45.0) * grow
			var dir := 1.0 if ring % 2 == 0 else -1.0
			var rot := t * (1.2 + k * 6.0) * dir
			var a0 := (0.3 + 0.35 * k) * fade
			draw_arc(c, rr, 0.0, TAU, 72, Color(rc.r, rc.g, rc.b, a0), 2.0 + k)
			draw_arc(c, rr - 7.0, 0.0, TAU, 72, Color(rc.r, rc.g, rc.b, a0 * 0.5), 1.0)
			_ring_marks(c, rr - 3.5, 8 + ring * 4, rot, Color(rc.r, rc.g, rc.b, 0.75 * fade), 4.0 + 2.0 * k)
		var hr := 95.0 * grow
		var hrot := -t * (0.8 + k * 3.0)
		for tri in 2:
			var pts := PackedVector2Array()
			for i in 4:
				pts.append(c + Vector2.from_angle(hrot + tri * PI / 3.0 + TAU * i / 3.0) * hr)
			draw_polyline(pts, Color(rc.r, rc.g, rc.b, (0.25 + 0.4 * k) * fade), 2.0)
		# 가운데 빛
		var glow := 20.0 + 70.0 * k * k
		if revealed:
			glow = 95.0 + 12.0 * sin(t * 6.0)
		elif t > CHARGE - IMPLODE:
			glow *= (CHARGE - t) / IMPLODE  # 마지막에 안으로 응축
		for g in 5:
			draw_circle(c, glow * (1.0 - g * 0.17), Color(rc.r, rc.g, rc.b, 0.06 + 0.05 * g))
		if not revealed:
			# 재료: 원을 돌며 빨라지고 꼬리를 끌며 가운데로 빨려 든다. 재료에서 가운데로 빛줄기
			var n := picks.size()
			var appear := clampf(t / 0.35, 0.0, 1.0)
			for i in n:
				var pk: Dictionary = picks[i]
				var bc: Color = pk.get("color", Color.WHITE)
				for tr_ in range(5, -1, -1):
					var tt := maxf(0.0, t - tr_ * 0.03)
					var kk := clampf(tt / CHARGE, 0.0, 1.0)
					var a := tt * 2.0 + kk * kk * 14.0 + TAU * i / maxf(n, 1)
					var p := c + Vector2.from_angle(a) * lerpf(180.0, 0.0, kk * kk) * appear
					if tr_ > 0:
						draw_circle(p, (lerpf(26.0, 10.0, kk)) * (1.0 - tr_ * 0.15), Color(bc.r, bc.g, bc.b, 0.12 * (1.0 - tr_ * 0.15) * (0.4 + k)))
					else:
						var isz := lerpf(64.0, 22.0, kk) * appear
						if k > 0.2:
							draw_line(p, c, Color(bc.r, bc.g, bc.b, 0.35 * k), 2.0 + 4.0 * k)
						draw_circle(p, isz * 0.66, Color(bc.r, bc.g, bc.b, 0.28))
						draw_arc(p, isz * 0.66, 0.0, TAU, 24, Color(bc.r, bc.g, bc.b, 0.7), 2.0)
						_icon(pk.get("icon", ""), p, isz, pk.get("icon_color", Color.WHITE))
			if k > 0.3 and t < CHARGE - IMPLODE:
				var qa := 0.4 + 0.4 * sin(t * 18.0)
				draw_string(ThemeDB.fallback_font, c + Vector2(-12, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, -1, 40, Color(1, 1, 1, qa * k))
		else:
			# 섬광 (유니크는 0.5초에 한 번 더)
			if rt < 0.35:
				draw_rect(Rect2(Vector2.ZERO, sz), Color(1, 1, 1, 0.9 * (1.0 - rt / 0.35)))
			if kind == "unique" and rt > 0.5 and rt < 0.75:
				var fc := Color.from_hsv(fmod(t, 1.0), 0.4, 1.0)
				draw_rect(Rect2(Vector2.ZERO, sz), Color(fc.r, fc.g, fc.b, 0.45 * (1.0 - (rt - 0.5) / 0.25)))
			if kind == "nerf" and rt < 0.6:
				draw_rect(Rect2(Vector2.ZERO, sz), Color(0.6, 0.0, 0.0, 0.35 * (1.0 - rt / 0.6)))
			# 충격파 세 겹
			for w in 3:
				var wt := rt - w * 0.12
				if wt > 0.0 and wt < 0.7:
					var wr := 40.0 + wt * 900.0
					draw_arc(c, wr, 0.0, TAU, 96, Color(rc.r, rc.g, rc.b, 0.7 * (1.0 - wt / 0.7)), 10.0 * (1.0 - wt / 0.7) + 1.0)
			var pop := minf(rt / 0.25, 1.0)
			var s := (1.0 - pow(1.0 - pop, 3.0)) * (1.0 + 0.25 * maxf(0.0, 1.0 - rt * 3.0))
			var bob := sin(t * 2.5) * 4.0
			var ic := c + Vector2(0, bob)
			if kind == "unique" or kind == "up":
				var kc := _kcol()
				# 빛기둥
				var pw := (90.0 if kind == "unique" else 60.0) * pop * (1.0 + 0.08 * sin(t * 9.0))
				for q in 4:
					var ww := pw * (1.0 - q * 0.22)
					draw_rect(Rect2(c.x - ww * 0.5, 0.0, ww, c.y + 40.0), Color(kc.r, kc.g, kc.b, 0.07 + 0.03 * q))
				# 빛살
				var rr := maxf(sz.x, sz.y)
				var nr := 18 if kind == "unique" else 10
				for q in nr:
					var a := t * 0.6 + TAU * q / nr
					var w2 := 0.07
					var rcol := Color.from_hsv(fmod(float(q) / nr + t * 0.2, 1.0), 0.55, 1.0) if kind == "unique" else kc
					draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a - w2) * rr, c + Vector2.from_angle(a + w2) * rr]),
						Color(rcol.r, rcol.g, rcol.b, (0.18 if q % 2 == 0 else 0.09) * pop))
			# 결과 카드: 색 테두리 판
			var bc2: Color = res.get("color", Color.WHITE)
			var cs := 150.0 * s
			var card := Rect2(ic - Vector2(cs, cs) * 0.5, Vector2(cs, cs))
			if cs > 4.0:
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color(0.08, 0.05, 0.1, 0.9)
				sb.border_color = bc2
				sb.set_border_width_all(4)
				sb.set_corner_radius_all(14)
				sb.shadow_color = Color(bc2.r, bc2.g, bc2.b, 0.6)
				sb.shadow_size = int(14.0 + 6.0 * sin(t * 4.0))
				draw_style_box(sb, card)
			_icon(res.get("icon", ""), ic, 120.0 * s, res.get("icon_color", Color.WHITE) * (Color(0.75, 0.72, 0.75) if kind == "nerf" else Color.WHITE))
			# 반짝이는 빛 줄이 카드 위를 지나간다
			if kind != "nerf" and cs > 20.0:
				var sx := fmod(rt * 0.8, 1.6) - 0.3
				if sx > 0.0 and sx < 1.0:
					var x := card.position.x + card.size.x * sx
					draw_line(Vector2(x - 18.0, card.position.y + 6.0), Vector2(x + 18.0, card.end.y - 6.0), Color(1, 1, 1, 0.35), 8.0)
			# 너프: 금
			for cr in cracks:
				draw_polyline(cr, Color(0.1, 0.05, 0.05, 0.9 * pop), 3.0)
				draw_polyline(cr, Color(1.0, 0.5, 0.4, 0.5 * pop), 1.0)
		for b in bolts:
			var bcol: Color = b[2]
			draw_polyline(b[0], Color(bcol.r, bcol.g, bcol.b, 0.4), 5.0)
			draw_polyline(b[0], Color(1, 1, 1, 0.9), 1.5)
		for sp in sparks:
			var col: Color = sp[3]
			var al := clampf(sp[2], 0.0, 1.0)
			match int(sp[5]):
				1:
					_star(sp[0], float(sp[4]) * 1.6, Color(col.r, col.g, col.b, al), t * 3.0 + float(sp[4]))
				2:
					draw_circle(sp[0], float(sp[4]) * (1.6 - al * 0.6), Color(col.r, col.g, col.b, al * 0.25))
				_:
					draw_circle(sp[0], float(sp[4]), Color(col.r, col.g, col.b, al))


class EpicRays extends Control:
	var col := Color.WHITE
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, -20)
		var r := maxf(size.x, size.y)
		for k in 16:
			var a := t * 0.6 + TAU * k / 16.0
			var w := 0.07
			var pts := PackedVector2Array([c, c + Vector2.from_angle(a - w) * r, c + Vector2.from_angle(a + w) * r])
			draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.16 if k % 2 == 0 else 0.08))
		var pulse := 0.5 + 0.5 * sin(t * 6.0)
		draw_circle(c, 90.0 + 12.0 * pulse, Color(col.r, col.g, col.b, 0.25))
		draw_circle(c, 60.0, Color(1, 1, 1, 0.12 + 0.1 * pulse))


func epic_loot(title: String, name: String, sub: String, icon_id: String, col: Color, icon_col: Color = Color.WHITE) -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	var rays := EpicRays.new()
	rays.col = col
	rays.set_anchors_preset(Control.PRESET_FULL_RECT)
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(rays)
	# 번쩍이는 흰 섬광
	var flash := ColorRect.new()
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(1, 1, 1, 0.85)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(flash)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(v)
	var tl := _label(title, 30, v)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.3))
	tl.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.0))
	tl.add_theme_constant_override("outline_size", 8)
	var icon := TextureRect.new()
	if icon_id != "" and atlas.has_frame(icon_id):
		var at := AtlasTexture.new()
		at.atlas = atlas.texture
		at.region = atlas.region(icon_id)
		icon.texture = at
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2(150, 150)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = icon_col
	icon.pivot_offset = Vector2(75, 75)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(icon)
	var nl := _label(name, 26, v)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.add_theme_color_override("font_color", col.lightened(0.25))
	nl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	nl.add_theme_constant_override("outline_size", 8)
	if sub != "":
		var sl := _label(sub, 16, v)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		sl.add_theme_constant_override("outline_size", 6)
	root.modulate.a = 0.0
	icon.scale = Vector2(0.2, 0.2)
	var tw := root.create_tween()
	tw.tween_property(root, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(flash, "color:a", 0.0, 0.5)
	tw.parallel().tween_property(icon, "scale", Vector2(1.35, 1.35), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(icon, "scale", Vector2.ONE, 0.2)
	tw.tween_interval(2.0)
	tw.tween_property(root, "modulate:a", 0.0, 0.45)
	tw.tween_callback(root.queue_free)


## 장비 화면(직업별). d: {cls_name, msg, slots[{slot,label,uid,icon,icon_color,name,color}], stats[{name,total,gear,color}], summary,
##   bag[{id,name,n,stats,icon,icon_color,color,wear}]}
## cb: {prev_cls, next_cls, slot(sl), equip(id), forge, back}
func gear_screen2(d: Dictionary, cb: Dictionary) -> void:
	var box := _begin(tr("장비"), 26)
	box.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 12)
	box.add_child(top)
	_menu_btn(top, "◀", cb["prev_cls"], false, 60)
	var cl := _label(d["cls_name"], 20, top)
	cl.custom_minimum_size = Vector2(220, 0)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cl.add_theme_color_override("font_color", Color(0.97, 0.82, 0.25))
	_menu_btn(top, "▶", cb["next_cls"], false, 60)
	_msg(box, d.get("msg", ""))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	# 왼쪽: 칸 8개 + 능력치
	var left := _wpanel(row, Vector2(440, 340))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	left.add_child(grid)
	for e in d["slots"]:
		var sl: String = e["slot"]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(102, 74)
		b.text = e["label"]
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_size_override("font_size", fs(11))
		b.tooltip_text = e.get("name", "")
		if e.get("icon", "") != "" and atlas.has_frame(e["icon"]):
			b.icon = _atlas_tex(e["icon"])
			b.expand_icon = false
			b.add_theme_constant_override("icon_max_width", 40)
			for icn in ["icon_normal_color", "icon_hover_color", "icon_pressed_color"]:
				b.add_theme_color_override(icn, e.get("icon_color", Color.WHITE))
		var fb := StyleBoxFlat.new()
		fb.bg_color = Color(0.12, 0.1, 0.18, 0.95)
		fb.set_border_width_all(2)
		fb.border_color = e.get("color", Color(0.3, 0.28, 0.38))
		fb.set_content_margin_all(4)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, fb)
		b.add_theme_color_override("font_color", e.get("color", Color(0.7, 0.7, 0.75)).lightened(0.2))
		b.pressed.connect(func(): cb["slot"].call(sl))
		grid.add_child(b)
	var sg := GridContainer.new()
	sg.columns = 3
	sg.add_theme_constant_override("h_separation", 18)
	left.add_child(sg)
	for e in d["stats"]:
		var t := "%s %d" % [tr(e["name"]), int(e["total"])]
		if float(e["gear"]) > 0.0:
			t += " (+%d)" % int(e["gear"])
		var lb := _label(t, 14, sg)
		lb.add_theme_color_override("font_color", e["color"])
	var sm := _label(d.get("summary", ""), 11, left)
	sm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sm.custom_minimum_size = Vector2(420, 0)
	sm.modulate = Color(1, 1, 1, 0.75)
	# 오른쪽: 가방 (이 직업 + 공용)
	var right := _wpanel(row, Vector2(440, 340))
	_label(tr("가방 (누르면 장착, 장착 칸을 누르면 해제)"), 13, right).modulate = Color(1, 1, 1, 0.6)
	if d.has("bag_cap"):
		bag_bar(right, int(d["bag_load"]), int(d["bag_cap"]), 420.0)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(420, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	if (d["bag"] as Array).is_empty():
		_label(tr("가방이 비었다. 상자와 상점에서 장비를 얻자"), 13, list).modulate = Color(1, 1, 1, 0.5)
	for it in d["bag"]:
		var id: String = it["id"]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%s  x%d%s\n%s" % [it["name"], int(it["n"]), ("  " + tr("%d칸") % int(it["size"])) if it.has("size") else "", it["stats"]]
		b.add_theme_font_size_override("font_size", fs(12))
		b.add_theme_color_override("font_color", it.get("color", Color.WHITE))
		b.custom_minimum_size = Vector2(410, 52)
		b.clip_text = true
		if it.get("icon", "") != "" and atlas.has_frame(it["icon"]):
			b.icon = _atlas_tex(it["icon"])
			b.expand_icon = false
			b.add_theme_constant_override("icon_max_width", 36)
			for icn in ["icon_normal_color", "icon_hover_color", "icon_pressed_color"]:
				b.add_theme_color_override(icn, it.get("icon_color", Color.WHITE))
		var fb := StyleBoxFlat.new()
		fb.bg_color = Color(0.14, 0.11, 0.2, 0.95)
		fb.set_border_width_all(1)
		fb.border_color = it.get("color", Color.WHITE) * Color(1, 1, 1, 0.5)
		fb.set_content_margin_all(5)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, fb)
		b.pressed.connect(func(): cb["equip"].call(id))
		list.add_child(b)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	box.add_child(btns)
	_menu_btn(btns, "대장간 (합성)", cb["forge"], true, 260)
	_back_btn(cb["back"])


## 가방 용량 막대: "가방 37/60칸". 80% 넘으면 노랑, 가득이면 빨강
func bag_bar(parent: Control, load: int, cap: int, w: float) -> void:
	var box := Control.new()
	box.custom_minimum_size = Vector2(w, 22)
	parent.add_child(box)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.1, 0.9)
	bg.size = Vector2(w, 20)
	box.add_child(bg)
	var r := clampf(float(load) / maxf(1.0, float(cap)), 0.0, 1.0)
	var fg := ColorRect.new()
	fg.color = Color(0.35, 0.8, 0.4) if r < 0.8 else (Color(0.95, 0.75, 0.25) if r < 1.0 else Color(0.95, 0.3, 0.3))
	fg.size = Vector2(w * r, 20)
	box.add_child(fg)
	var lb := Label.new()
	lb.text = tr("가방 %d/%d칸") % [load, cap]
	lb.add_theme_font_size_override("font_size", fs(12))
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 4)
	lb.size = Vector2(w, 20)
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(lb)


## 융합 연출을 띄운다(overlay 위). 끝나면 on_done.
func fuse_anim(picks: Array, res: Dictionary, kind: String, msg: String, snd: Callable, on_done: Callable) -> void:
	var fa := FuseAnim.new()
	fa.ui_ref = self
	fa.picks = picks
	fa.res = res
	fa.kind = kind
	fa.msg = msg
	fa.snd = snd
	fa.on_done = on_done
	fa.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fa)


# ---------- 끌어서 스크롤 (모든 메뉴의 ScrollContainer) ----------
## 단추 위에서 눌러도 끌면 목록이 움직이고, 끈 뒤에는 그 단추가 눌리지 않는다. 손을 떼면 조금 더 미끄러진다.
## 터치는 마우스 흉내(emulate_mouse_from_touch)로 들어온다.
const DRAG_DEAD := 10.0
const DRAG_FRICTION := 5.0
var _ds: ScrollContainer = null
var _ds_start := Vector2.ZERO
var _ds_last := Vector2.ZERO
var _ds_acc := Vector2.ZERO
var _ds_drag := false
var _ds_vel := Vector2.ZERO
var _ds_ms := 0
var _fling: ScrollContainer = null
var _fling_v := Vector2.ZERO


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_fling = null
			_ds = _scroll_at(event.position) if overlay.visible else null
			_ds_start = event.position
			_ds_last = event.position
			_ds_acc = Vector2.ZERO
			_ds_drag = false
			_ds_vel = Vector2.ZERO
			_ds_ms = Time.get_ticks_msec()
		else:
			if _ds_drag and is_instance_valid(_ds) and _ds_vel.length() > 60.0:
				_fling = _ds
				_fling_v = _ds_vel
			_ds = null
			_ds_drag = false
	elif event is InputEventMouseMotion and _ds != null:
		if not is_instance_valid(_ds) or not _ds.is_visible_in_tree():
			_ds = null
			return
		var p: Vector2 = event.position
		if not _ds_drag and p.distance_to(_ds_start) > DRAG_DEAD:
			_ds_drag = true
			_ds_last = p
			_cancel_press(_ds)
		if _ds_drag:
			var dlt := p - _ds_last
			_scroll_by(_ds, -dlt)
			var now := Time.get_ticks_msec()
			var dt := maxf(0.001, (now - _ds_ms) / 1000.0)
			_ds_vel = _ds_vel.lerp(-dlt / dt, 0.5)
			_ds_ms = now
			get_viewport().set_input_as_handled()
		_ds_last = p


func _process(delta: float) -> void:
	if _fling == null:
		return
	if not is_instance_valid(_fling) or not _fling.is_visible_in_tree() or _fling_v.length() < 20.0:
		_fling = null
		return
	_scroll_by(_fling, _fling_v * delta)
	_fling_v *= exp(-DRAG_FRICTION * delta)


func _scroll_by(sc: ScrollContainer, d: Vector2) -> void:
	_ds_acc += d
	var ix := int(_ds_acc.x)
	var iy := int(_ds_acc.y)
	_ds_acc -= Vector2(ix, iy)
	if sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		sc.scroll_vertical += iy
	if sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		sc.scroll_horizontal += ix


## pos 아래에 있는 가장 안쪽의 스크롤할 거리가 있는 ScrollContainer
func _scroll_at(pos: Vector2) -> ScrollContainer:
	var best: ScrollContainer = null
	var stack: Array[Node] = [overlay]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Control:
			var c := n as Control
			if not c.visible:
				continue
			if c is ScrollContainer and c.get_global_rect().has_point(pos):
				var sc := c as ScrollContainer
				if sc.get_child_count() > 0 and sc.get_child(0) is Control:
					var inner := sc.get_child(0) as Control
					if inner.size.y > sc.size.y + 2.0 or inner.size.x > sc.size.x + 2.0:
						best = sc
		for ch in n.get_children():
			stack.append(ch)
	return best


## 끌기를 시작하면 누르던 단추를 잠깐 꺼서 손을 뗄 때 눌리지 않게 한다
func _cancel_press(sc: ScrollContainer) -> void:
	var stack: Array[Node] = [sc]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is BaseButton:
			var b := n as BaseButton
			if not b.disabled and not b.toggle_mode and b.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED]:
				b.disabled = true
				b.set_deferred("disabled", false)
		for ch in n.get_children():
			stack.append(ch)
