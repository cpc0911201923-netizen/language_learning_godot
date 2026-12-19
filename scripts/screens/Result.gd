extends "res://scripts/screens/Screen.gd"


func build() -> void:
	var win: bool = args["win"]
	var t := UI.label("通關！題庫全部出完" if win else "分數歸零，遊戲結束", 40, UI.TEXT, false, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(t)
	var s := UI.label("最終分數：%d" % args["score"], 34, UI.ACCENT, false, true)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(s)
	var c := UI.label("答對 %d / %d 題（共 %d 題）" % [args["ok"], args["n"], args["total"]], 26, UI.MUTED)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(c)
	var row := UI.hbox()
	for b in [UI.button("再玩一次", func(): main.go("menu"), true), UI.button("列表", func(): main.go("list")), UI.button("首頁", func(): main.go("home"))]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	body.add_child(row)
	var wrong: Array = args["wrong"]
	if wrong.size() > 0:
		body.add_child(UI.label("答錯的題目（可回去複習）：", 24, UI.MUTED))
		var v := UI.vbox(10)
		for d in wrong.slice(0, 40):
			if main.kind == "g":
				v.add_child(UI.label("%s　%s" % [Data.plain(d["g"]), d["m"]], 24, UI.TEXT, true))
			else:
				var en: String = d.get("en", "")
				v.add_child(UI.label("%s　%s%s" % [Data.word_title(d), d["zh"], ("｜" + en) if en != "" else ""], 24, UI.TEXT, true))
		if wrong.size() > 40:
			v.add_child(UI.label("…還有 %d 題" % (wrong.size() - 40), 22, UI.MUTED))
		body.add_child(UI.panel(v))


func back() -> void:
	main.go("list")
