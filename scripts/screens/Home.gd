extends "res://scripts/screens/Screen.gd"


func build() -> void:
	var title := UI.label("日語學習", 52, UI.TEXT, false, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(title)
	var sub := UI.label("JLPT N5～N1 文法與單字", 24, UI.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(sub)
	body.add_child(_spacer(30))
	body.add_child(UI.label("想學什麼？", 28, UI.MUTED))
	body.add_child(_big("文法", "句型與助詞", func(): _pick("g")))
	body.add_child(_big("單字", "詞彙與例句", func(): _pick("v")))


func _pick(k: String) -> void:
	main.kind = k
	main.go("levels")


func _big(t: String, s: String, cb: Callable) -> Button:
	var b := UI.wrap_button(t + "\n" + s, cb, 34)
	b.custom_minimum_size.y = 160
	return b


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	return c


func back() -> void:
	get_tree().quit()
