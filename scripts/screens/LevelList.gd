extends "res://scripts/screens/Screen.gd"
## 等級的項目列表＋搜尋

var _all: Array = []
var _shown: Array = []
var _list: ItemList
var _search: LineEdit


func scrollable() -> bool:
	return false


func build() -> void:
	top.add_child(UI.button("← 等級", back))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(UI.button("測驗", func(): main.go("menu"), true))
	body.add_child(UI.label("%s %s" % [main.lv, main.kind_name()], 36, UI.TEXT, false, true))
	if main.kind == "v":
		body.add_child(UI.toggle_row("題目語言：", [["zh", "中文"], ["en", "English"], ["both", "中英"]], Settings.ql, _set_ql))
	_search = LineEdit.new()
	_search.placeholder_text = "搜尋日文、中文或英文…"
	_search.custom_minimum_size.y = 60
	_search.clear_button_enabled = true
	_search.text_changed.connect(func(_t): _filter())
	body.add_child(_search)
	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.add_theme_font_size_override("font_size", 26)
	_list.item_selected.connect(_open)
	body.add_child(_list)
	_all = Data.items(main.kind, main.lv)
	_filter()


func _set_ql(v: String) -> void:
	Settings.ql = v
	Settings.save()


func _filter() -> void:
	var k := _search.text.strip_edges().to_lower()
	_shown = []
	_list.clear()
	for i in _all.size():
		var d: Dictionary = _all[i]
		var title := _title(d)
		var sub: String = d["zh"] if main.kind == "v" else d["m"]
		if k != "":
			var hay := (title + sub + String(d.get("en", ""))).to_lower()
			if hay.find(k) < 0:
				continue
		_shown.append(i)
		_list.add_item("%d. %s　%s" % [i + 1, title, sub])
	if _shown.is_empty():
		_list.add_item("找不到相關內容")
		_list.set_item_disabled(0, true)


func _title(d: Dictionary) -> String:
	return Data.word_title(d) if main.kind == "v" else Data.plain(d["g"])


func _open(idx: int) -> void:
	if idx >= _shown.size():
		return
	main.go("card", {"list": _all, "i": _shown[idx]})


func back() -> void:
	main.go("levels")
