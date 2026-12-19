extends "res://scripts/screens/Screen.gd"
## 測驗選單：設定與題數

var _vt: Label


func build() -> void:
	top.add_child(UI.button("← 離開", back))
	var g: bool = main.kind == "g"
	body.add_child(UI.label("測驗 · %s %s" % [main.lv, main.kind_name()], 36, UI.TEXT, false, true))
	var desc := "角色會一直往前跑。"
	if g:
		desc += "題目是一句例句（日文或翻譯），請從三個選項中選出對應的那一句，答完會顯示考的是哪個文法。"
	else:
		desc += "畫面上方會出現一個意思，請從三個選項中選出對應的單字。"
	desc += "\n操作：1／← 選左、2／↑ 選中、3／→ 選右，空白鍵重聽。\n手機：往左滑選 1、往上滑選 2、往右滑選 3、往下滑重聽（也可以直接點選項）。\n起始 100 分，答對 +10，答錯或超時 −10；分數歸零就失敗，題目全部出完就通關。"
	body.add_child(UI.label(desc, 22, UI.MUTED))

	var v := UI.vbox(12)
	var cv := CheckBox.new()
	cv.text = "語音模式：先念題目，再依序念 1、2、3 三個選項"
	cv.button_pressed = Settings.voice
	cv.add_theme_font_size_override("font_size", 24)
	cv.toggled.connect(func(on): _save_setting("voice", on))
	v.add_child(cv)
	var ch := CheckBox.new()
	ch.text = "隱藏文字（純聽力，答完才顯示）"
	ch.button_pressed = Settings.hide
	ch.add_theme_font_size_override("font_size", 24)
	ch.toggled.connect(func(on): _save_setting("hide", on))
	v.add_child(ch)
	var row := UI.hbox()
	row.add_child(UI.button("測試語音", _test, false, 22))
	_vt = UI.label("", 20, UI.MUTED)
	_vt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_vt)
	v.add_child(row)
	var sec := Settings.GRAMMAR_SECONDS if g else Settings.VOCAB_SECONDS
	v.add_child(UI.label("每題作答時間：%d 秒" % sec, 24))
	if g:
		v.add_child(UI.toggle_row("出題方向：", [["j2t", "日文→翻譯"], ["t2j", "翻譯→日文"]], Settings.gd, func(x): _save_setting("gd", x)))
		v.add_child(UI.toggle_row("翻譯語言：", [["zh", "中文"], ["en", "English"]], Settings.gl, func(x): _save_setting("gl", x)))
	else:
		v.add_child(UI.toggle_row("題目語言：", [["zh", "中文"], ["en", "English"], ["both", "中英"]], Settings.ql, func(x): _save_setting("ql", x)))
	body.add_child(UI.panel(v))

	var pool := _pool()
	body.add_child(UI.label("選擇題數（此等級共 %d 題）：" % pool.size(), 24))
	var counts := UI.hbox()
	for k in [20, 50, 0]:
		if k == 0 or k < pool.size():
			var b := UI.button(("%d 題" % k) if k else "全部", func(): _start(k), true)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			counts.add_child(b)
	body.add_child(counts)


func _pool() -> Array:
	var p := Data.items(main.kind, main.lv)
	if main.kind == "g":
		p = p.filter(func(d): return d["ex"].size() > 0)
	return p


func _save_setting(key: String, val) -> void:
	Settings.set(key, val)
	Settings.save()


func _test() -> void:
	var j := Speech.voice_name("ja")
	var c := Speech.voice_name("zh_TW")
	var lines := []
	lines.append("系統日文語音：" + (j if j != "" else "沒有（有預錄音檔的字仍可播放）"))
	lines.append("系統中文語音：" + (c if c != "" else "沒有"))
	_vt.text = "\n".join(lines)
	# 用第一個有預錄音檔的單字測試
	var sample := ""
	for d in Data.items("v", "N5"):
		var k := Data.speak_text(d["r"] if d["r"] != "" else d["w"])
		if Speech.has_clip(k):
			sample = k
			break
	Speech.speak_seq([[sample if sample != "" else "こんにちは", "ja"]])


func _start(n: int) -> void:
	var p := _pool()
	p.shuffle()
	if n > 0:
		p = p.slice(0, n)
	main.go("quiz", {"q": p})


func back() -> void:
	main.go("list")
