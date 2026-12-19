extends Node
## 自動測試：godot --headless --path . -- --selftest
## 依序走過所有畫面與兩種測驗，有錯誤會印出 FAIL。

var main


func run() -> void:
	var tree := get_tree()
	await _wait(0.2)
	var hit := 0
	var n5 := Data.items("v", "N5")
	for d in n5:
		if Speech.has_clip(Data.speak_text(d["r"] if d["r"] != "" else d["w"])):
			hit += 1
	_check(hit == n5.size(), "N5 預錄音檔 %d / %d" % [hit, n5.size()])
	Speech.speak_seq([[Data.speak_text(n5[0]["r"]), "ja"]])
	await _wait(0.2)
	_check(Speech._player.playing, "播放預錄音檔")
	Speech.stop()
	for k in ["v", "g"]:
		main.kind = k
		main.go("levels")
		await _wait(0.1)
		for lv in Data.LEVELS:
			main.lv = lv
			main.go("list")
			await _wait(0.1)
			var items := Data.items(k, lv)
			_check(items.size() > 0, "%s %s 有資料" % [k, lv])
			main.go("card", {"list": items, "i": 0})
			await _wait(0.1)
			main.go("menu")
			await _wait(0.1)
		var settings := [["j2t", "zh"], ["t2j", "en"]] if k == "g" else [["zh", ""], ["both", ""]]
		for st in settings:
			if k == "g":
				Settings.gd = st[0]
				Settings.gl = st[1]
			else:
				Settings.ql = st[0]
			var pool := Data.items(k, "N3")
			main.lv = "N3"
			main.go("quiz", {"q": pool.slice(0, 3)})
			await _wait(0.3)
			var qz = main._screen
			_check(qz.opts.size() == 3, "%s 選項數=3 (%s)" % [k, st])
			print("  題目：", qz._lbl_q.text)
			for b in qz._btns:
				print("    選項：", b.get_node("L").text)
			var ans = qz.ex if k == "g" else qz.cur
			qz.pick(qz.opts.find(ans))
			_check(qz.score == 110, "%s 答對加分" % k)
			await _wait(4.0)
			qz.pick(-1)
			_check(qz.score == 100, "%s 超時扣分" % k)
			await _wait(4.0)
			qz.speak()
	main.kind = "v"
	main.go("result", {"win": true, "score": 120, "ok": 2, "n": 3, "total": 3, "wrong": [Data.vocab[0]]})
	await _wait(0.2)
	print("SELFTEST DONE")
	tree.quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _check(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
