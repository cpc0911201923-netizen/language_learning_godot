extends Node
## 載入單字與文法資料，並提供日文文字處理工具。
## 單字欄位：w 單字, r 讀音, zh 中文, en 英文, pos 詞性, ex 例句, exzh 例句中譯, exen 例句英譯, lv 等級
## 文法欄位：g 文法, m 說明, u 接續, lv 等級, ex [[日文, 中譯, 英譯], ...]
## 日文句子可能用「漢字{かな}」標振假名。

const LEVELS := ["N5", "N4", "N3", "N2", "N1"]

var vocab: Array = []
var grammar: Array = []

var _re_furi := RegEx.new()
var _re_brace := RegEx.new()
var _re_paren := RegEx.new()


func _ready() -> void:
	_re_furi.compile("[\\x{4e00}-\\x{9faf}\\x{3005}]+\\{([^}]*)\\}")
	_re_brace.compile("\\{[^}]*\\}")
	_re_paren.compile("[（(][^）)]*[）)]")
	vocab = _load_json("res://data/vocab.json")
	grammar = _load_json("res://data/grammar.json")


func _load_json(path: String) -> Array:
	var txt := FileAccess.get_file_as_string(path)
	var v = JSON.parse_string(txt)
	if v is Array:
		return v
	push_error("讀取資料失敗：" + path)
	return []


## kind: "v" 單字, "g" 文法
func items(kind: String, lv: String) -> Array:
	var src := vocab if kind == "v" else grammar
	return src.filter(func(d): return d["lv"] == lv)


## 去掉振假名，只留一般書寫：学校{がっこう} -> 学校
func plain(s: String) -> String:
	return _re_brace.sub(s, "", true)


## 換成假名讀法：学校{がっこう} -> がっこう
func kana(s: String) -> String:
	return _re_furi.sub(s, "$1", true)


func has_furigana(s: String) -> bool:
	return s.find("{") >= 0


## 給語音朗讀用的文字（與網頁版 spk() 相同規則）
func speak_text(s: String) -> String:
	var t := kana(s)
	t = t.replace("～", "").replace("〜", "").replace("~", "")
	t = _re_paren.sub(t, "", true)
	t = t.replace("／", "、").replace("/", "、").replace("…", "")
	return t.strip_edges()


## 單字的顯示標題：漢字（讀音）
func word_title(d: Dictionary) -> String:
	if d.get("r", "") != "":
		return "%s（%s）" % [d["w"], d["r"]]
	return d["w"]
