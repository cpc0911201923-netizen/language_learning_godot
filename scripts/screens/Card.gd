extends "res://scripts/screens/Screen.gd"
## 學習卡：單字或文法的詳細內容

var _list: Array
var _i := 0


func build() -> void:
	_list = args["list"]
	_i = args["i"]
	top.add_child(UI.button("← %s 列表" % main.lv, back))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(UI.button("◀", func(): _move(-1)))
	top.add_child(UI.button("▶", func(): _move(1)))
	_render()


func _move(step: int) -> void:
	_i = clampi(_i + step, 0, _list.size() - 1)
	Speech.stop()
	_render()


func _render() -> void:
	for c in body.get_children():
		c.queue_free()
	var d: Dictionary = _list[_i]
	body.add_child(UI.label("%d / %d" % [_i + 1, _list.size()], 20, UI.MUTED))
	if main.kind == "v":
		_vocab(d)
	else:
		_grammar(d)


func _vocab(d: Dictionary) -> void:
	var v := UI.vbox(10)
	var head := UI.hbox()
	var w := UI.label(d["w"], 56, UI.TEXT, true, true)
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(w)
	head.add_child(UI.button("▶ 朗讀", func(): Speech.speak(Data.speak_text(d["r"] if d["r"] != "" else d["w"]), "ja")))
	v.add_child(head)
	if d["r"] != "":
		v.add_child(UI.label(d["r"], 28, UI.ACCENT2, true))
	v.add_child(_kv("中文", d["zh"]))
	if d["en"] != "":
		v.add_child(_kv("英文", d["en"]))
	if d.get("pos", "") != "":
		v.add_child(_kv("詞性", d["pos"]))
	body.add_child(UI.panel(v))
	if d["ex"] != "":
		body.add_child(_example(d["ex"], d["exzh"], d["exen"]))


func _grammar(d: Dictionary) -> void:
	var v := UI.vbox(10)
	v.add_child(UI.label(Data.plain(d["g"]), 46, UI.TEXT, true, true))
	v.add_child(_kv("意思", d["m"]))
	if d["u"] != "":
		v.add_child(_kv("接續", d["u"]))
	body.add_child(UI.panel(v))
	for e in d["ex"]:
		body.add_child(_example(e[0], e[1], e[2] if e.size() > 2 else ""))


func _example(jp: String, zh: String, en: String) -> Control:
	var v := UI.vbox(8)
	var row := UI.hbox()
	var t := UI.label("例句", 22, UI.MUTED)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(t)
	row.add_child(UI.button("▶ 朗讀", func(): Speech.speak(Data.speak_text(jp), "ja"), false, 22))
	v.add_child(row)
	v.add_child(UI.label(Data.plain(jp), 32, UI.TEXT, true))
	if Data.has_furigana(jp):
		v.add_child(UI.label(Data.kana(jp), 22, UI.ACCENT2, true))
	if zh != "":
		v.add_child(UI.label(zh, 26))
	if en != "":
		v.add_child(UI.label(en, 22, UI.MUTED))
	return UI.panel(v)


func _kv(k: String, val: String) -> Control:
	var h := UI.hbox(14)
	var a := UI.label(k, 22, UI.MUTED)
	a.autowrap_mode = TextServer.AUTOWRAP_OFF
	a.custom_minimum_size.x = 70
	h.add_child(a)
	var b := UI.label(val, 28)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(b)
	return h


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_left"):
		_move(-1)
	elif e.is_action_pressed("ui_right"):
		_move(1)


func back() -> void:
	main.go("list")
