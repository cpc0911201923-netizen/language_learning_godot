class_name UI
## 共用的介面建構工具與配色

const BG := Color("f7f3ea")
const CARD := Color("ffffff")
const TEXT := Color("2b2b2b")
const MUTED := Color("7a7468")
const ACCENT := Color("d0503c")
const ACCENT2 := Color("2f6fb5")
const OK := Color("2e9d5b")
const NG := Color("d64545")
const LINE := Color("e3dccb")

static var font_tc: Font
static var font_tc_bold: Font
static var font_jp: Font
static var font_jp_bold: Font


static func init_fonts() -> void:
	if font_tc:
		return
	var jp: FontFile = load("res://assets/fonts/NotoSansJP-400.ttf")
	var jpb: FontFile = load("res://assets/fonts/NotoSansJP-700.ttf")
	var tc: FontFile = load("res://assets/fonts/NotoSansTC-400.ttf")
	var tcb: FontFile = load("res://assets/fonts/NotoSansTC-700.ttf")
	# 互為備援：繁中字型缺的字用日文字型補，反之亦然（用 FontVariation 避免循環）
	tc.fallbacks = [jp]
	tcb.fallbacks = [jpb]
	font_tc = tc
	font_tc_bold = tcb
	font_jp = _with_fallback(jp, tc)
	font_jp_bold = _with_fallback(jpb, tcb)


static func _with_fallback(base: FontFile, fb: Font) -> FontVariation:
	var v := FontVariation.new()
	v.base_font = base
	v.fallbacks = [fb]
	return v


static func make_theme() -> Theme:
	init_fonts()
	var th := Theme.new()
	th.default_font = font_tc
	th.default_font_size = 26
	th.set_color("font_color", "Label", TEXT)
	th.set_color("font_color", "Button", TEXT)
	th.set_color("font_hover_color", "Button", TEXT)
	th.set_color("font_pressed_color", "Button", TEXT)
	th.set_color("font_focus_color", "Button", TEXT)
	th.set_color("font_disabled_color", "Button", MUTED)
	th.set_color("font_color", "CheckBox", TEXT)
	th.set_color("font_hover_color", "CheckBox", TEXT)
	th.set_color("font_pressed_color", "CheckBox", TEXT)
	th.set_color("font_color", "ItemList", TEXT)
	th.set_color("font_selected_color", "ItemList", Color.WHITE)
	th.set_color("font_color", "LineEdit", TEXT)
	th.set_color("default_color", "RichTextLabel", TEXT)
	th.set_font("bold_font", "RichTextLabel", font_tc_bold)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		th.set_stylebox(state, "Button", _btn_box(state))
	th.set_stylebox("normal", "LineEdit", box(CARD, 12, LINE))
	th.set_stylebox("focus", "LineEdit", box(CARD, 12, ACCENT2))
	th.set_stylebox("panel", "ItemList", box(CARD, 14, LINE))
	th.set_stylebox("selected", "ItemList", box(ACCENT2, 8))
	th.set_stylebox("selected_focus", "ItemList", box(ACCENT2, 8))
	th.set_stylebox("hovered", "ItemList", box(Color("f0ebdd"), 8))
	th.set_constant("v_separation", "ItemList", 14)
	th.set_stylebox("background", "ProgressBar", box(LINE, 6))
	th.set_stylebox("fill", "ProgressBar", box(ACCENT, 6))
	return th


static func box(bg: Color, radius := 14, border := Color(0, 0, 0, 0), pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	if border.a > 0:
		s.border_color = border
		s.set_border_width_all(2)
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad * 0.7
	s.content_margin_bottom = pad * 0.7
	return s


static func _btn_box(state: String) -> StyleBoxFlat:
	match state:
		"hover":
			return box(Color("fbf8f1"), 14, ACCENT2)
		"pressed":
			return box(Color("e9e2d0"), 14, ACCENT2)
		"focus":
			return box(CARD, 14, ACCENT2)
		"disabled":
			return box(Color("f1ede3"), 14, LINE)
	return box(CARD, 14, LINE)


static func label(text: String, size := 26, color := TEXT, jp := false, bold := false) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if jp or bold:
		l.add_theme_font_override("font", (font_jp_bold if bold else font_jp) if jp else font_tc_bold)
	return l


static func button(text: String, cb: Callable, primary := false, size := 26) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(0, 64)
	if primary:
		b.add_theme_stylebox_override("normal", box(ACCENT, 14))
		b.add_theme_stylebox_override("hover", box(ACCENT.lightened(0.1), 14))
		b.add_theme_stylebox_override("pressed", box(ACCENT.darkened(0.15), 14))
		b.add_theme_stylebox_override("focus", box(ACCENT, 14))
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, Color.WHITE)
	b.pressed.connect(cb)
	return b


## 可換行的大按鈕（用於選項、等級卡）
static func wrap_button(text: String, cb: Callable, size := 26, jp := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 88)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := label(text, size, TEXT, jp)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.offset_left = 12
	l.offset_right = -12
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.name = "L"
	b.add_child(l)
	b.pressed.connect(cb)
	return b


static func set_wrap_text(b: Button, text: String) -> void:
	var l: Label = b.get_node("L")
	l.text = text
	# 依文字長度調整按鈕高度
	var lines := 0
	for part in text.split("\n"):
		lines += maxi(1, ceili(part.length() / 16.0))
	b.custom_minimum_size.y = maxi(88, 24 + lines * 38)


static func hbox(sep := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func vbox(sep := 16) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


## 帶外框的卡片容器
static func panel(content: Control, bg := CARD) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, 18, LINE, 22))
	p.add_child(content)
	return p


## 一列互斥的切換按鈕；options = [["值", "顯示文字"], ...]
static func toggle_row(title: String, options: Array, current: String, on_change: Callable) -> HBoxContainer:
	var row := hbox(8)
	var t := label(title, 22, MUTED)
	t.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(t)
	var btns: Array[Button] = []
	for opt in options:
		var b := Button.new()
		b.text = opt[1]
		b.toggle_mode = true
		b.button_pressed = opt[0] == current
		b.add_theme_font_size_override("font_size", 22)
		b.add_theme_stylebox_override("pressed", box(ACCENT2, 12))
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btns.append(b)
		row.add_child(b)
	for i in btns.size():
		var val: String = options[i][0]
		btns[i].pressed.connect(func():
			for j in btns.size():
				btns[j].set_pressed_no_signal(j == i)
			on_change.call(val))
	return row
