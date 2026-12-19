extends Node
## 使用者設定，存在 user://settings.cfg

const PATH := "user://settings.cfg"

var ql := "zh"      ## 單字題目語言：zh / en / both
var gd := "j2t"     ## 文法出題方向：j2t 日文→翻譯 / t2j 翻譯→日文
var gl := "zh"      ## 文法翻譯語言：zh / en
var voice := false  ## 語音模式
var hide := false   ## 隱藏文字（純聽力）

const VOCAB_SECONDS := 30
const GRAMMAR_SECONDS := 60


func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(PATH) == OK:
		ql = c.get_value("quiz", "ql", ql)
		gd = c.get_value("quiz", "gd", gd)
		gl = c.get_value("quiz", "gl", gl)
		voice = c.get_value("quiz", "voice", voice)
		hide = c.get_value("quiz", "hide", hide)


func save() -> void:
	var c := ConfigFile.new()
	c.set_value("quiz", "ql", ql)
	c.set_value("quiz", "gd", gd)
	c.set_value("quiz", "gl", gl)
	c.set_value("quiz", "voice", voice)
	c.set_value("quiz", "hide", hide)
	c.save(PATH)


## 單字題目文字（依題目語言）
func vocab_question(d: Dictionary) -> String:
	var en: String = d.get("en", "")
	if ql == "en" and en != "":
		return en
	if ql == "both" and en != "":
		return d["zh"] + "｜" + en
	return d["zh"]


## 文法例句的翻譯（依翻譯語言）
func grammar_tr(e: Array) -> String:
	if gl == "en" and e.size() > 2 and e[2] != "":
		return e[2]
	return e[1] if e.size() > 1 else ""
