extends Node
## 答對／答錯音效

var _ok := AudioStreamPlayer.new()
var _ng := AudioStreamPlayer.new()


func _ready() -> void:
	_ok.stream = load("res://assets/sfx/correct.wav")
	_ng.stream = load("res://assets/sfx/wrong.wav")
	add_child(_ok)
	add_child(_ng)


func play(ok: bool) -> void:
	(_ok if ok else _ng).play()
