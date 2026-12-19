extends Control
## 所有頁面的基底：提供頁面邊距、標題列、可捲動內容區。

var main  # Main.gd
var args := {}

var body: VBoxContainer
var top: HBoxContainer


func _ready() -> void:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pad := 24
	m.add_theme_constant_override("margin_left", pad)
	m.add_theme_constant_override("margin_right", pad)
	m.add_theme_constant_override("margin_top", pad + int(_safe_top()))
	m.add_theme_constant_override("margin_bottom", pad)
	add_child(m)
	var v := UI.vbox(16)
	m.add_child(v)
	top = UI.hbox(12)
	v.add_child(top)
	if scrollable():
		var sc := ScrollContainer.new()
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		v.add_child(sc)
		body = UI.vbox(18)
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(body)
	else:
		body = UI.vbox(14)
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(body)
	build()


## 子類別覆寫：建構畫面
func build() -> void:
	pass


## 子類別覆寫：內容是否要可捲動
func scrollable() -> bool:
	return true


## 子類別覆寫：返回鍵
func back() -> void:
	pass


func _safe_top() -> float:
	# 手機瀏海／狀態列的安全區
	var safe := DisplayServer.get_display_safe_area()
	var scr := DisplayServer.screen_get_size()
	if scr.y <= 0:
		return 0
	return safe.position.y * get_viewport_rect().size.y / scr.y
