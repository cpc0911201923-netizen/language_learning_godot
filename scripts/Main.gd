extends Control
## 主畫面：負責切換各個頁面，保存目前的種類（文法／單字）與等級。

var kind := "v"   ## "v" 單字, "g" 文法
var lv := "N5"
var _screen: Control

const Screens := {
	"home": preload("res://scripts/screens/Home.gd"),
	"levels": preload("res://scripts/screens/Levels.gd"),
	"list": preload("res://scripts/screens/LevelList.gd"),
	"card": preload("res://scripts/screens/Card.gd"),
	"menu": preload("res://scripts/screens/QuizMenu.gd"),
	"quiz": preload("res://scripts/screens/Quiz.gd"),
	"result": preload("res://scripts/screens/Result.gd"),
}


func _ready() -> void:
	theme = UI.make_theme()
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	go("home")
	if "--selftest" in OS.get_cmdline_user_args():
		var t = load("res://tests/SelfTest.gd").new()
		t.main = self
		add_child(t)
		t.run()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots"):
			var s = load("res://tests/Shots.gd").new()
			s.main = self
			add_child(s)
			s.run()


## 切換頁面；args 會放進新頁面的 args，build() 時可用
func go(name: String, args := {}) -> void:
	Speech.stop()
	if _screen:
		_screen.queue_free()
	var s: Control = Screens[name].new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.set("main", self)
	s.set("args", args)
	add_child(s)  # 觸發 _ready() → build()
	_screen = s


func kind_name() -> String:
	return "文法" if kind == "g" else "單字"


func _notification(what: int) -> void:
	# Android 返回鍵
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _screen and _screen.has_method("back"):
		_screen.back()
