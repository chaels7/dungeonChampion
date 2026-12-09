extends SceneTree
## 저장 서명, 골드 금고, 결제 중복 방지 테스트. 실제 저장이 아니라 user://test_guard.json을 쓴다.
## 실행: godot --headless --path . -s res://tests/test_save_guard.gd
var fails := 0
const P := "user://test_guard.json"

func check(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL: ", what)

func _clean() -> void:
	for s in ["", ".bak", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(P + s):
			DirAccess.remove_absolute(P + s)

func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)

func _write(path: String, t: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(t)
	f.close()

func _init() -> void:
	Save.use_path(P)
	Save.readonly = false
	_clean()

	# 금고: 장부가 저절로 맞는다
	Save._vault_set(0, 0, 0, 0)
	Save.gold = 1000
	Save.gold -= 300
	Save.gold += 50
	check(Save.gold == 750, "gold %d" % Save.gold)
	check(Save.ledger() == [1050, 300, 0], "ledger %s" % str(Save.ledger()))
	check(not Save._vault.has(750), "gold not plain in memory")
	# 결제: 같은 토큰은 한 번만
	check(Save.credit_purchase("tok1", 3000), "credit")
	check(not Save.credit_purchase("tok1", 3000), "credit twice")
	check(Save.gold == 3750 and Save.ledger()[2] == 3000, "after credit %d" % Save.gold)
	# 메모리 변조: 골드 칸만 바꾸면 들킨다
	Save.tampered = false
	Save._vault[0] = Save._vault[0] ^ 999999
	check(Save.gold <= 3750 and Save.tampered, "memory tamper %d" % Save.gold)

	# 저장 → 서명 → 다시 읽기
	Save._vault_set(5000, 5000, 0, 0)
	Save.iap_tokens = ["tokA"]
	Save.items = {"potion": 3}
	check(Save.save_data(), "save")
	check(_text(P).find(Save.SIG_MARK) > 0, "signed file")
	Save.load_data()
	check(Save.gold == 5000 and not Save.tampered, "reload %d" % Save.gold)
	check(Save.iap_tokens == ["tokA"], "tokens kept")
	check(not Save.credit_purchase("tokA", 100), "token persisted")
	check(Save.save_data(), "save 2")  # 이제 .bak도 서명된 저장

	# 파일 수정: 메인이 틀리면 서명된 .bak으로 돌아간다
	_write(P, _text(P).replace("\"gold\":5000", "\"gold\":99999999"))
	Save.load_data()
	check(Save.gold == 5000, "fallback to bak %d" % Save.gold)

	# 모든 파일을 고치면: 진행은 살리고 골드·소모품 0
	_clean()
	Save._vault_set(5000, 5000, 0, 0)
	Save.stage_clear = 3
	Save.items = {"potion": 3}
	Save.save_data()
	_write(P, _text(P).replace("\"gold\":5000", "\"gold\":99999999"))
	Save.load_data()
	check(Save.tampered and Save.gold == 0 and Save.items.is_empty(), "tamper reset %d" % Save.gold)
	check(Save.stage_clear == 3, "progress kept")

	# 서명 없는 파일: 출시 빌드는 받지 않는다
	_clean()
	_write(P, JSON.stringify({"v": 4, "gold": 77777, "stage_clear": 2}))
	Save.allow_unsigned = false
	Save.load_data()
	check(Save.gold == 0 and Save.tampered and Save.stage_clear == 2, "release rejects unsigned %d" % Save.gold)
	_write(P, JSON.stringify({"v": 4, "gold": 777, "stage_clear": 2}))
	Save.allow_unsigned = true
	Save.load_data()
	check(Save.gold == 777 and not Save.tampered, "debug migrates unsigned")
	check(Save.ledger() == [777, 0, 0], "migrated ledger")

	# 장부와 안 맞는 저장(서명은 맞음): 작은 쪽
	Save.allow_unsigned = false
	var body := JSON.stringify({"v": 6, "gold": 9000, "ledger": [100, 0, 0]})
	_write(P, body + Save.SIG_MARK + Save._sign(body))
	Save.load_data()
	check(Save.gold == 100, "ledger clamp %d" % Save.gold)

	# 영수증 확인: 구글처럼 SHA1withRSA로 서명한 영수증
	var c := Crypto.new()
	var k := c.generate_rsa(2048)
	var pub_b64 := k.save_to_string(true).replace("-----BEGIN PUBLIC KEY-----", "").replace("-----END PUBLIC KEY-----", "").replace("\n", "")
	var oj := JSON.stringify({"orderId": "GPA.1", "productId": "gold_3000", "purchaseToken": "tokX", "purchaseState": 0})
	var hc := HashingContext.new()
	hc.start(HashingContext.HASH_SHA1)
	hc.update(oj.to_utf8_buffer())
	var sig := Marshalls.raw_to_base64(c.sign(HashingContext.HASH_SHA1, hc.finish(), k))
	check(Iap.verify(oj, sig, "tokX", pub_b64), "verify ok")
	check(not Iap.verify(oj.replace("gold_3000", "gold_100000"), sig, "tokX", pub_b64), "verify tampered json")
	check(not Iap.verify(oj, sig, "tokY", pub_b64), "verify token mismatch")
	check(not Iap.verify(oj, "", "tokX", pub_b64), "verify no signature")
	var k2 := c.generate_rsa(2048)
	var other := k2.save_to_string(true).replace("-----BEGIN PUBLIC KEY-----", "").replace("-----END PUBLIC KEY-----", "").replace("\n", "")
	check(not Iap.verify(oj, sig, "tokX", other), "verify wrong key")

	# 결제 처리 (가짜 결제 모드: 서명 확인은 건너뜀)
	_clean()
	Save._vault_set(100, 100, 0, 0)
	Save.iap_tokens = []
	var iap := Iap.new()
	iap.mock = true
	var buy := {"purchase_token": "t1", "product_ids": ["gold_16000"], "quantity": 1, "purchase_state": BillingClient.PurchaseState.PURCHASED}
	check(iap.handle_purchase(buy) == 16000 and Save.gold == 16100, "iap credit %d" % Save.gold)
	check(iap.handle_purchase(buy) == 0 and Save.gold == 16100, "iap no double")
	buy["purchase_token"] = "t2"
	buy["purchase_state"] = BillingClient.PurchaseState.PENDING
	check(iap.handle_purchase(buy) == 0 and Save.gold == 16100, "iap pending waits")
	buy["purchase_state"] = BillingClient.PurchaseState.PURCHASED
	buy["product_ids"] = ["gold_hack"]
	check(iap.handle_purchase(buy) == 0, "iap unknown product")
	Save.load_data()
	check(Save.gold == 16100 and Save.ledger()[2] == 16000, "iap saved %d" % Save.gold)
	iap.free()

	_clean()
	print("RESULT fails=%d" % fails)
	quit(1 if fails > 0 else 0)
