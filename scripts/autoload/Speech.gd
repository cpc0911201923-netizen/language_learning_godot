extends Node
## 語音朗讀（使用系統 TTS：Windows、Android、iOS、網頁都支援）
## speak_seq([["文字", "ja"], ["文字", "zh_TW"], ...]) 會依序唸完。

var _queue: Array = []
var _token := 0
var _utt := 0
var _waiting := -1
var _timer: SceneTreeTimer


func available() -> bool:
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)


func _ready() -> void:
	if available():
		DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, _on_end)


## lang 例如 "ja"、"zh_TW"、"en"
func voice_for(lang: String) -> String:
	if not available():
		return ""
	var want := lang.to_lower().replace("-", "_")
	var base := want.substr(0, 2)
	var fallback := ""
	for v in DisplayServer.tts_get_voices():
		var l := String(v.get("language", "")).to_lower().replace("-", "_")
		if l == want:
			return v["id"]
		if fallback == "" and l.substr(0, 2) == base:
			fallback = v["id"]
	return fallback


func voice_name(lang: String) -> String:
	var id := voice_for(lang)
	if id == "":
		return ""
	for v in DisplayServer.tts_get_voices():
		if v["id"] == id:
			return v.get("name", id)
	return id


func stop() -> void:
	_token += 1
	_queue.clear()
	_waiting = -1
	if available():
		DisplayServer.tts_stop()


func speak(text: String, lang: String) -> void:
	speak_seq([[text, lang]])


func speak_seq(items: Array) -> void:
	stop()
	_queue = items.duplicate()
	_next(_token)


func _next(tok: int) -> void:
	if tok != _token or _queue.is_empty() or not available():
		return
	var it: Array = _queue.pop_front()
	var text: String = it[0]
	if text.strip_edges() == "":
		_next(tok)
		return
	_utt += 1
	_waiting = _utt
	var my := _utt
	DisplayServer.tts_speak(text, voice_for(it[1]), 60, 1.0, 0.95, my)
	# 保險：有些平台不會回報唸完，逾時就自動接下一句
	get_tree().create_timer(2.5 + text.length() * 0.5).timeout.connect(func():
		if _waiting == my:
			_advance(tok))


func _on_end(id: int) -> void:
	if id == _waiting:
		_advance(_token)


func _advance(tok: int) -> void:
	if tok != _token:
		return
	_waiting = -1
	get_tree().create_timer(0.25).timeout.connect(func(): _next(tok))
