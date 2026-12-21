class_name Ads
extends Node
## 광고 보고 골드 받기 (보상형 광고, addons/admob = Poing Studios Godot AdMob 5.1).
## 결제(iap.gd)와 함께 이 게임이 네트워크를 쓰는 곳이다. 오프라인이면 광고만 안 되고 게임은 그대로.
##
## 규칙(2026-12-18 사용자 결정): 하루 1번(Save.ad_ready/credit_ad). 묶음마다 이어 보는 광고 개수가 다르다
## (광고 길이는 광고 회사가 정하므로 개수로 나눈다). 고른 개수를 끝까지 다 봐야 받는다.
## 중간에 닫거나 불러오기에 실패해도 본 개수는 앱을 끄기 전까지 기억해서, 다시 누르면 이어 본다.
##
## 순서(안드로이드): 동의 정보 갱신(UMP) → 필요하면 동의 창 → SDK 초기화 → 광고 하나 미리 불러 두기.
## 개발 빌드는 항상 구글 테스트 광고만 쓴다(자기 광고를 누르면 계정이 정지된다).
## 가짜 광고(--ads-mock, 개발 빌드 전용): 몇 초짜리 가짜 화면으로 흐름을 시험한다.

signal changed(msg: String)

## 묶음: 이어 보는 광고 수 n, 받는 골드
const TIERS := [{"n": 1, "gold": 100}, {"n": 2, "gold": 250}, {"n": 3, "gold": 450}]

## AdMob 보상형 광고 단위 ID. AdMob에서 만든 진짜 ID로 바꾼다(앱 ID는 project.godot admob/general/android/app_id)
const UNIT_ANDROID := "ca-app-pub-5361961734830037/9712252641"
## 구글이 공개한 테스트 보상형 광고 단위
const UNIT_TEST := "ca-app-pub-3940256099942544/5224354917"
## 가짜 광고 길이(초)
const MOCK_SEC := 3.0

var mock := false
## SDK 초기화가 끝났다(가짜면 바로 true)
var ready_ok := false
## 동의 창에서 "개인정보 옵션"을 다시 열 수 있어야 하는 지역(유럽 등)
var privacy_needed := false

var _ad: Object = null  # RewardedAd
var _loader: Object = null  # RewardedAdLoader
var _loading := false
## 보고 있는 묶음(-1 = 없음)과 그 묶음에서 끝까지 본 광고 수
var tier := -1
var seen := 0
var _showing := false
var _earned := false
var _want_show := false
var _mock_t := 0.0
var _mock_layer: CanvasLayer = null
var _mock_lbl: Label = null


func start(use_mock: bool) -> void:
	mock = use_mock and OS.is_debug_build()
	if mock:
		ready_ok = true
		return
	if OS.get_name() != "Android" or not Engine.has_singleton("PoingGodotAdMob"):
		return  # PC, 광고 없는 빌드
	var params := ConsentRequestParameters.new()
	params.tag_for_under_age_of_consent = false
	UserMessagingPlatform.consent_information.update(params, _on_consent_info, func(_e: FormError): _init_sdk())


func _on_consent_info() -> void:
	var ci := UserMessagingPlatform.consent_information
	privacy_needed = ci.get_privacy_options_requirement_status() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED
	if ci.get_is_consent_form_available() and ci.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED:
		UserMessagingPlatform.load_consent_form(
			func(form: ConsentForm): form.show(func(_e: FormError): _init_sdk()),
			func(_e: FormError): _init_sdk())
	else:
		_init_sdk()


func _init_sdk() -> void:
	var ci := UserMessagingPlatform.consent_information
	# 동의가 필요한데 받지 못했으면 광고를 부르지 않는다
	if ci.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED:
		changed.emit("")
		return
	var lis := OnInitializationCompleteListener.new()
	lis.on_initialization_complete = func(_s: InitializationStatus):
		ready_ok = true
		_load()
		changed.emit("")
	MobileAds.set_request_configuration(RequestConfiguration.new())
	MobileAds.initialize(lis)


## 설정 화면의 "개인정보 옵션"(유럽 등에서만 보인다)
func show_privacy() -> void:
	if not mock and ready_ok:
		UserMessagingPlatform.show_privacy_options_form(func(_e: FormError): pass)


func available() -> bool:
	return ready_ok


func busy() -> bool:
	return _showing or _want_show


## 상점 줄에 쓰는 글: 이어 보던 묶음이면 "1/3편 봄"
func progress_text(i: int) -> String:
	if i == tier and seen > 0:
		return tr("%d/%d편 봄") % [seen, int(TIERS[i]["n"])]
	return ""


## 묶음 i를 보기 시작한다(이어 보던 묶음이면 이어서). 결과는 changed 신호로 온다
func watch(i: int) -> void:
	if i < 0 or i >= TIERS.size() or busy():
		return
	if not Save.ad_ready():
		changed.emit(tr("오늘은 광고 골드를 이미 받았습니다"))
		return
	if not ready_ok:
		changed.emit(tr("인터넷 연결이 필요합니다"))
		return
	if i != tier:
		tier = i
		seen = 0
	_next()


func _next() -> void:
	_earned = false
	if mock:
		_mock_show()
		return
	if _ad != null:
		_show()
	else:
		_want_show = true
		changed.emit(tr("광고를 불러오는 중..."))
		_load()


func _unit() -> String:
	return UNIT_TEST if OS.is_debug_build() or UNIT_ANDROID == "" else UNIT_ANDROID


func _load() -> void:
	if mock or _loading or _ad != null or not ready_ok:
		return
	_loading = true
	if _loader == null:
		_loader = RewardedAdLoader.new()
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd):
		_loading = false
		_ad = ad
		var fs := FullScreenContentCallback.new()
		fs.on_ad_dismissed_full_screen_content = func(): _on_closed()
		fs.on_ad_failed_to_show_full_screen_content = func(_e: AdError):
			_drop_ad()
			_showing = false
			changed.emit(tr("광고를 보여 줄 수 없습니다. 잠시 뒤 다시 눌러 주세요"))
		ad.full_screen_content_callback = fs
		if _want_show:
			_show()
	cb.on_ad_failed_to_load = func(_e: LoadAdError):
		_loading = false
		if _want_show:
			_want_show = false
			changed.emit(tr("광고를 불러오지 못했습니다. 잠시 뒤 다시 눌러 주세요"))
	_loader.load(_unit(), AdRequest.new(), cb)


func _show() -> void:
	_want_show = false
	_showing = true
	var rl := OnUserEarnedRewardListener.new()
	rl.on_user_earned_reward = func(_item: RewardedItem): _earned = true
	_ad.show(rl)


func _drop_ad() -> void:
	if _ad != null:
		_ad.destroy()
		_ad = null


## 광고 하나가 닫혔다. 끝까지 봤으면 한 편 세고, 다 봤으면 골드를 준다
func _on_closed() -> void:
	_drop_ad()
	_showing = false
	if tier < 0:
		return
	var n := int(TIERS[tier]["n"])
	if not _earned:
		changed.emit(tr("광고를 끝까지 봐야 합니다 (%d/%d편)") % [seen, n])
		_load()
		return
	seen += 1
	if seen < n:
		changed.emit(tr("다음 광고 (%d/%d편)") % [seen + 1, n])
		_next()
		return
	var g := int(TIERS[tier]["gold"])
	tier = -1
	seen = 0
	if Save.credit_ad(g):
		Save.save_data()
		changed.emit(tr("광고 보상: 골드 +%d") % g)
	else:
		changed.emit(tr("오늘은 광고 골드를 이미 받았습니다"))
	_load()


# ---------- 가짜 광고 ----------
func _mock_show() -> void:
	_showing = true
	_mock_t = MOCK_SEC
	_mock_layer = CanvasLayer.new()
	_mock_layer.layer = 100
	add_child(_mock_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.08, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_mock_layer.add_child(bg)
	_mock_lbl = Label.new()
	_mock_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mock_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mock_lbl.add_theme_font_size_override("font_size", 40)
	_mock_layer.add_child(_mock_lbl)
	_mock_tick()


func _mock_tick() -> void:
	if _mock_lbl != null:
		_mock_lbl.text = "TEST AD  %d/%d\n%d" % [seen + 1, int(TIERS[tier]["n"]), ceili(_mock_t)]


func _process(dt: float) -> void:
	if _mock_layer == null:
		return
	_mock_t -= dt
	_mock_tick()
	if _mock_t <= 0.0:
		_mock_layer.queue_free()
		_mock_layer = null
		_mock_lbl = null
		_earned = true
		_on_closed()
