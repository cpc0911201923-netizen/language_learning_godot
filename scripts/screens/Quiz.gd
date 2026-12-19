extends "res://scripts/screens/Screen.gd"
## 測驗本體（單字／文法），與網頁版 Speed Run 規則相同

const Runner := preload("res://scripts/runner/Runner3D.gd")

var q: Array = []
var i := 0
var score := 100
var ok_count := 0
var wrong: Array = []
var limit := 30.0
var left := 0.0
var busy := true
var cur: Dictionary
var ex: Array = []      # 文法：本題的正確例句
var opts: Array = []    # 三個選項（單字：項目；文法：例句）

var _runner: Node3D
var _lbl_score: Label
var _lbl_prompt: Label
var _lbl_q: Label
var _bar: ProgressBar
var _fb: RichTextLabel
var _btns: Array[Button] = []
var _flash: ColorRect
var _touch_start := Vector2.ZERO
var _touch_time := 0
var _touching := false

const SWIPE_MIN := 70.0       ## 最短滑動距離（畫面座標）
const SWIPE_MAX_MS := 800     ## 超過這個時間不算滑動


func scrollable() -> bool:
	return false


func _g() -> bool:
	return main.kind == "g"


func build() -> void:
	q = args["q"]
	limit = float(Settings.GRAMMAR_SECONDS if _g() else Settings.VOCAB_SECONDS)
	top.add_child(UI.button("← 離開", back, false, 22))
	top.add_child(UI.button("重聽（空白鍵）", speak, false, 22))
	_lbl_score = UI.label("", 22, UI.TEXT, false, true)
	_lbl_score.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_lbl_score)

	# 3D 跑酷畫面
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.custom_minimum_size.y = 300
	svc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sv := SubViewport.new()
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_2X
	svc.add_child(sv)
	_runner = Runner.new()
	sv.add_child(_runner)
	body.add_child(svc)
	_flash = ColorRect.new()
	_flash.color = Color(0, 0, 0, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	svc.add_child(_flash)

	var qv := UI.vbox(6)
	_lbl_prompt = UI.label("", 20, UI.MUTED)
	qv.add_child(_lbl_prompt)
	_lbl_q = UI.label("", 30 if _g() else 38, UI.TEXT, true, true)
	qv.add_child(_lbl_q)
	body.add_child(UI.panel(qv))
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = 14
	_bar.max_value = 1.0
	body.add_child(_bar)
	_fb = RichTextLabel.new()
	_fb.bbcode_enabled = true
	_fb.fit_content = true
	_fb.add_theme_font_size_override("normal_font_size", 22)
	_fb.add_theme_font_size_override("bold_font_size", 22)
	body.add_child(_fb)

	# 選項：單字三個並排（對應左中右軌道），文法句子較長改成直排
	var box: BoxContainer = UI.vbox(10) if _g() else UI.hbox(10)
	for k in 3:
		var b := UI.wrap_button("", func(): pick(k), 24 if _g() else 28, true)
		_btns.append(b)
		box.add_child(b)
	body.add_child(box)
	if DisplayServer.is_touchscreen_available():
		var hint := UI.label("← 滑選 1　↑ 滑選 2　→ 滑選 3　↓ 滑重聽", 18, UI.MUTED)
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(hint)
	_next()


func _next() -> void:
	if i >= q.size():
		_end(true)
		return
	cur = q[i]
	busy = false
	if _g():
		ex = cur["ex"][randi() % cur["ex"].size()]
		var pool: Array = []
		for d in Data.items("g", main.lv):
			if d != cur:
				pool.append_array(d["ex"])
		pool.shuffle()
		var tr0 := Settings.grammar_tr(ex)
		var o: Array = []
		for e in pool:
			if o.size() >= 2:
				break
			var t := Settings.grammar_tr(e)
			if t == "" or t == tr0 or e[0] == ex[0]:
				continue
			if o.any(func(z): return Settings.grammar_tr(z) == t):
				continue
			o.append(e)
		opts = [ex] + o
	else:
		var pool := Data.items("v", main.lv).filter(func(d): return d != cur)
		pool.shuffle()
		opts = [cur] + pool.slice(0, 2)
	opts.shuffle()
	_runner.set_lane(0)
	_lbl_score.text = "分數 %d　第 %d / %d 題" % [score, i + 1, q.size()]
	if _g():
		_lbl_prompt.text = "這句日文是什麼意思？" if Settings.gd == "j2t" else "哪一句日文是這個意思？"
	else:
		_lbl_prompt.text = "下面這個意思，是哪一個單字？"
	_fb.text = ""
	for b in _btns:
		b.disabled = false
		_style(b, "")
	_show(Settings.hide)
	left = limit
	if Settings.voice:
		speak()


## 選項文字
func _opt_text(o) -> String:
	if _g():
		return Settings.grammar_tr(o) if Settings.gd == "j2t" else Data.plain(o[0])
	return o["w"] + ("\n" + o["r"] if o["r"] != "" else "")


func _show(hidden: bool) -> void:
	if hidden:
		_lbl_q.text = "（請聽題目）"
		for b in _btns:
			UI.set_wrap_text(b, "？")
		return
	if _g():
		_lbl_q.text = Data.plain(ex[0]) if Settings.gd == "j2t" else Settings.grammar_tr(ex)
	else:
		_lbl_q.text = Settings.vocab_question(cur)
	for k in 3:
		UI.set_wrap_text(_btns[k], ("%d　%s" if _g() else "%d\n%s") % [k + 1, _opt_text(opts[k])])


func _process(dt: float) -> void:
	if busy or q.is_empty():
		return
	left -= dt
	_bar.value = maxf(0.0, left / limit)
	if left <= 0:
		# 語音模式沒按鍵視為選中間；一般模式算超時
		pick(1 if Settings.voice else -1)


func pick(side: int) -> void:
	if busy:
		return
	busy = true
	Speech.stop()
	var answer = ex if _g() else cur
	var ok: bool = side >= 0 and opts[side] == answer
	if Settings.hide:
		_show(false)
	Sfx.play(ok)
	score += 10 if ok else -10
	if ok:
		ok_count += 1
	else:
		wrong.append(cur)
	_runner.set_lane(0 if side < 0 else side - 1)
	_runner.fx(ok)
	_flash_fx(ok)
	_lbl_score.text = "分數 %d　第 %d / %d 題" % [score, i + 1, q.size()]
	for k in 3:
		_btns[k].disabled = true
		if opts[k] == answer:
			_style(_btns[k], "ok")
		elif k == side:
			_style(_btns[k], "ng")
	var head := "[color=#2e9d5b]答對 +10[/color]" if ok else ("[color=#d64545]%s −10[/color]" % ("超時" if side < 0 else "答錯"))
	if _g():
		_fb.text = "%s\n[b]文法：%s[/b]　%s" % [head, Data.plain(cur["g"]), cur["m"]]
	else:
		_fb.text = head + ("" if ok else "　正確答案：[b]%s[/b]" % Data.word_title(cur))
	var dead := score <= 0
	var wait := 1.2 if dead else ((2.2 if ok else 3.5) if _g() else (0.6 if ok else 1.5))
	get_tree().create_timer(wait).timeout.connect(func():
		if not is_inside_tree():
			return
		if dead:
			_end(false)
		else:
			i += 1
			_next())


func _style(b: Button, kind: String) -> void:
	var l: Label = b.get_node("L")
	match kind:
		"ok":
			b.add_theme_stylebox_override("disabled", UI.box(UI.OK, 14))
			l.add_theme_color_override("font_color", Color.WHITE)
		"ng":
			b.add_theme_stylebox_override("disabled", UI.box(UI.NG, 14))
			l.add_theme_color_override("font_color", Color.WHITE)
		_:
			b.remove_theme_stylebox_override("disabled")
			l.add_theme_color_override("font_color", UI.TEXT)


func _flash_fx(ok: bool) -> void:
	_flash.color = Color(0.2, 0.8, 0.4, 0.35) if ok else Color(0.9, 0.2, 0.2, 0.4)
	create_tween().tween_property(_flash, "color:a", 0.0, 0.5)


## 朗讀題目與三個選項（選項前唸 1、2、3）
func speak() -> void:
	if cur.is_empty():
		return
	var seq: Array = [["題目", "zh_TW"]]
	var tl := "en" if Settings.gl == "en" else "zh_TW"
	if _g():
		if Settings.gd == "j2t":
			seq.append([Data.speak_text(ex[0]), "ja"])
			for k in 3:
				seq.append([str(k + 1), "zh_TW"])
				seq.append([Settings.grammar_tr(opts[k]), tl])
		else:
			seq.append([Settings.grammar_tr(ex), tl])
			for k in 3:
				seq.append([str(k + 1), "zh_TW"])
				seq.append([Data.speak_text(opts[k][0]), "ja"])
	else:
		var en: String = cur.get("en", "")
		if Settings.ql != "en" or en == "":
			seq.append([cur["zh"], "zh_TW"])
		if Settings.ql != "zh" and en != "":
			seq.append([en, "en"])
		for k in 3:
			var o: Dictionary = opts[k]
			seq.append([str(k + 1), "zh_TW"])
			seq.append([Data.speak_text(o["r"] if o["r"] != "" else o["w"]), "ja"])
	Speech.speak_seq(seq)


## 手機滑動：左＝1、上＝2、右＝3、下＝重聽
## 用 _input 先攔截，滑動成立時吃掉放開事件，避免同時按到選項按鈕。
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			_touching = true
			_touch_start = e.position
			_touch_time = Time.get_ticks_msec()
		elif _touching:
			_touching = false
			var dir := swipe_dir(e.position - _touch_start, Time.get_ticks_msec() - _touch_time)
			if dir != "":
				get_viewport().set_input_as_handled()
				_on_swipe(dir)


## 判斷滑動方向；不是滑動回傳 ""
static func swipe_dir(d: Vector2, ms: int) -> String:
	if ms > SWIPE_MAX_MS or d.length() < SWIPE_MIN:
		return ""
	if absf(d.x) > absf(d.y) * 1.2:
		return "right" if d.x > 0 else "left"
	if absf(d.y) > absf(d.x) * 1.2:
		return "down" if d.y > 0 else "up"
	return ""


func _on_swipe(dir: String) -> void:
	match dir:
		"left":
			pick(0)
		"up":
			pick(1)
		"right":
			pick(2)
		"down":
			speak()


func _unhandled_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_LEFT, KEY_A, KEY_1, KEY_KP_1:
			pick(0)
		KEY_UP, KEY_DOWN, KEY_W, KEY_S, KEY_ENTER, KEY_KP_ENTER, KEY_2, KEY_KP_2:
			pick(1)
		KEY_RIGHT, KEY_D, KEY_3, KEY_KP_3:
			pick(2)
		KEY_SPACE, KEY_R:
			speak()
		_:
			return
	get_viewport().set_input_as_handled()


func _end(win: bool) -> void:
	busy = true
	main.go("result", {"win": win, "score": score, "ok": ok_count, "n": q.size() if win else i + 1, "total": q.size(), "wrong": wrong})


func back() -> void:
	main.go("list")
