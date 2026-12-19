extends "res://scripts/screens/Screen.gd"


func build() -> void:
	top.add_child(UI.button("← 首頁", back))
	var w: String = main.kind_name()
	body.add_child(UI.label("%s：選擇等級" % w, 30, UI.MUTED))
	for l in Data.LEVELS:
		var n := Data.items(main.kind, l).size()
		var b := UI.wrap_button("%s\n%d 個%s" % [l, n, w], func(): _pick(l), 32)
		b.custom_minimum_size.y = 130
		body.add_child(b)


func _pick(l: String) -> void:
	main.lv = l
	main.go("list")


func back() -> void:
	main.go("home")
