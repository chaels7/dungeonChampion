class_name Iap
extends Node
## 골드 인앱 결제 (구글 플레이 결제, addons/GodotGooglePlayBilling).
## 게임에서 네트워크를 쓰는 곳은 여기뿐이다. 통신은 플레이 스토어 앱이 하고, 오프라인이면 결제만 안 된다.
##
## 순서: 연결 → 가격 조회 + 남은 구매 조회 → 결제 → 영수증 서명 확인 → 골드 지급 + 저장 → 소모(consume).
## 저장한 뒤에 소모하므로 중간에 앱이 꺼져도, 다음 실행의 "남은 구매 조회"에서 다시 처리된다.
## 같은 영수증(purchase_token)은 Save.credit_purchase가 한 번만 지급한다.
##
## 가짜 결제(--iap-mock, 개발 빌드 전용): 스토어 없이 성공/보류/취소 흐름을 시험한다.

signal changed(msg: String)

## 상품 ID -> 골드. 가격은 플레이 콘솔에서 정한다 (1,200 / 5,900 / 12,000 / 33,000원)
const PRODUCTS := {"gold_3000": 3000, "gold_16000": 16000, "gold_35000": 35000, "gold_100000": 100000}
const PRODUCT_IDS := ["gold_3000", "gold_16000", "gold_35000", "gold_100000"]

## 플레이 콘솔 > 수익 창출 설정 > 라이선스의 공개키(base64). 비어 있으면 출시 빌드는 결제를 지급하지 않는다.
const LICENSE_KEY := ""

var bc: Object = null
var ready_ok := false
## 상품 ID -> 현지 통화 가격 문자열
var prices := {}
var mock := false
## 가짜 결제에서 다음 결과 ("ok", "pending", "cancel")
var mock_next := "ok"
var _retry := 0.0


func start(use_mock: bool) -> void:
	mock = use_mock and OS.is_debug_build()
	if mock:
		ready_ok = true
		prices = {"gold_3000": "₩1,200", "gold_16000": "₩5,900", "gold_35000": "₩12,000", "gold_100000": "₩33,000"}
		return
	if not Engine.has_singleton("GodotGooglePlayBilling"):
		return  # PC, 사이드로드 빌드: 결제 없음
	bc = BillingClient.new()
	add_child(bc)
	bc.connected.connect(_on_connected)
	bc.disconnected.connect(_on_lost)
	bc.connect_error.connect(func(_c: int, _m: String): _on_lost())
	bc.query_product_details_response.connect(_on_details)
	bc.query_purchases_response.connect(_on_purchases)
	bc.on_purchase_updated.connect(_on_purchases)
	bc.consume_purchase_response.connect(func(_r: Dictionary): pass)
	bc.start_connection()


func available() -> bool:
	return ready_ok


func price(id: String) -> String:
	return str(prices.get(id, ""))


## 결제 창을 띄운다. 결과는 changed 신호로 온다
func buy(id: String) -> void:
	if not PRODUCTS.has(id):
		return
	if mock:
		_mock_buy(id)
		return
	if bc == null or not ready_ok:
		changed.emit(tr("인터넷 연결이 필요합니다"))
		return
	var r: Dictionary = bc.purchase(id)
	if int(r.get("response_code", -1)) != BillingClient.BillingResponseCode.OK:
		changed.emit(tr("결제를 시작할 수 없습니다"))


func _process(dt: float) -> void:
	if bc == null or ready_ok:
		return
	_retry -= dt
	if _retry <= 0.0:
		_retry = 30.0
		bc.start_connection()


func _notification(what: int) -> void:
	# 다른 앱에서 돌아오면(보류 결제가 끝났을 수 있다) 남은 구매를 다시 본다
	if what == NOTIFICATION_APPLICATION_RESUMED and bc != null and ready_ok:
		bc.query_purchases(BillingClient.ProductType.INAPP)


func _on_connected() -> void:
	ready_ok = true
	bc.query_product_details(PackedStringArray(PRODUCT_IDS), BillingClient.ProductType.INAPP)
	bc.query_purchases(BillingClient.ProductType.INAPP)
	changed.emit("")


func _on_lost() -> void:
	ready_ok = false
	_retry = 30.0
	changed.emit("")


func _on_details(r: Dictionary) -> void:
	if int(r.get("response_code", -1)) != BillingClient.BillingResponseCode.OK:
		return
	for d in r.get("product_details", []):
		var offers: Array = d.get("one_time_purchase_offer_details_list", [])
		if not offers.is_empty():
			prices[str(d.get("product_id", ""))] = str(offers[0].get("formatted_price", ""))
	changed.emit("")


func _on_purchases(r: Dictionary) -> void:
	var code := int(r.get("response_code", -1))
	if code == BillingClient.BillingResponseCode.USER_CANCELED:
		changed.emit(tr("결제를 취소했습니다"))
		return
	if code != BillingClient.BillingResponseCode.OK:
		changed.emit(tr("결제에 실패했습니다"))
		return
	for p in r.get("purchases", []):
		handle_purchase(p)


## 구매 하나 처리. 지급(또는 이미 지급됨)이면 소모까지 한다. 반환: 넣은 골드
func handle_purchase(p: Dictionary) -> int:
	var token := str(p.get("purchase_token", ""))
	var state := int(p.get("purchase_state", 0))
	if state == BillingClient.PurchaseState.PENDING:
		changed.emit(tr("결제 대기 중입니다. 결제가 끝나면 골드가 들어옵니다"))
		return 0
	if state != BillingClient.PurchaseState.PURCHASED:
		return 0
	if not mock and not verify(str(p.get("original_json", "")), str(p.get("signature", "")), token, LICENSE_KEY):
		changed.emit(tr("영수증을 확인할 수 없습니다"))
		return 0  # 소모하지 않는다. 진짜 결제를 지급하지 못했다면 구글이 3일 뒤 환불한다
	var amount := 0
	var qty := maxi(1, int(p.get("quantity", 1)))
	for id in p.get("product_ids", []):
		amount += int(PRODUCTS.get(str(id), 0)) * qty
	if amount <= 0:
		return 0
	var credited := Save.credit_purchase(token, amount)
	# 저장이 끝나야 소모한다. 실패하면 소모하지 않고 다음 조회에서 다시 저장을 시도한다(토큰이 있어 중복 지급 없음)
	if not Save.save_data():
		return amount if credited else 0
	if bc != null:
		bc.consume_purchase(token)
	if credited:
		changed.emit(tr("골드 +%d") % amount)
		return amount
	return 0


## 영수증 확인: 구글이 개인키로 서명한 original_json을 공개키로 확인하고, 안의 토큰이 같은지 본다.
## key_b64가 비어 있으면 개발 빌드만 통과시킨다.
static func verify(original_json: String, signature: String, token: String, key_b64: String) -> bool:
	if key_b64 == "":
		return OS.is_debug_build()
	if original_json == "" or signature == "":
		return false
	var j: Variant = JSON.parse_string(original_json)
	if not j is Dictionary or str(j.get("purchaseToken", "")) != token:
		return false
	var key := CryptoKey.new()
	if key.load_from_string(_pem(key_b64), true) != OK:
		return false
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA1)
	ctx.update(original_json.to_utf8_buffer())
	var sig := Marshalls.base64_to_raw(signature)
	return Crypto.new().verify(HashingContext.HASH_SHA1, ctx.finish(), sig, key)


static func _pem(b64: String) -> String:
	var s := b64.strip_edges().replace("\n", "")
	var out := "-----BEGIN PUBLIC KEY-----\n"
	var i := 0
	while i < s.length():
		out += s.substr(i, 64) + "\n"
		i += 64
	return out + "-----END PUBLIC KEY-----\n"


func _mock_buy(id: String) -> void:
	await get_tree().create_timer(0.4).timeout
	if mock_next == "cancel":
		changed.emit(tr("결제를 취소했습니다"))
		return
	var p := {"purchase_token": "mock_%d_%d" % [Time.get_ticks_usec(), randi()], "product_ids": [id], "quantity": 1,
		"purchase_state": BillingClient.PurchaseState.PENDING if mock_next == "pending" else BillingClient.PurchaseState.PURCHASED}
	handle_purchase(p)
