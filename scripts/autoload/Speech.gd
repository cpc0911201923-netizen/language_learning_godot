extends Node
## 語音朗讀（使用系統 TTS：Windows、Android、iOS、網頁都支援）
## speak_seq([["文字", "ja"], ["文字", "zh_TW"], ...]) 會依序唸完。
## 日文若有預錄音檔就播音檔，沒有才用系統 TTS。
## 音檔放在語音包：assets/voice/ja_<等級>.bin（多個 ogg 串接）＋ ja_<等級>.json（{文字md5: [位移, 長度]}）。
## 之後 N4～N1 語音包可改成下載到 user://voice/，同樣格式。

var _queue: Array = []
var _token := 0
var _utt := 0
var _waiting := -1
var _timer: SceneTreeTimer
var _player := AudioStreamPlayer.new()
var _clip_tok := -1

const PACK_DIRS := ["res://assets/voice/", "user://voice/"]
var _clips := {}   # md5 -> [bin 路徑, 位移, 長度]


func available() -> bool:
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)


func _load_packs() -> void:
	for dir in PACK_DIRS:
		var da := DirAccess.open(dir)
		if da == null:
			continue
		for f in da.get_files():
			if f.begins_with("ja_") and f.ends_with(".json"):
				var idx = JSON.parse_string(FileAccess.get_file_as_string(dir + f))
				if idx is Dictionary:
					var bin: String = dir + f.get_basename() + ".bin"
					for k in idx:
						_clips[k] = [bin, int(idx[k][0]), int(idx[k][1])]


func has_clip(text: String) -> bool:
	return _clips.has(text.md5_text())


func clip_count() -> int:
	return _clips.size()


func _clip_stream(text: String) -> AudioStream:
	var c: Array = _clips[text.md5_text()]
	var f := FileAccess.open(c[0], FileAccess.READ)
	if f == null:
		return null
	f.seek(c[1])
	return AudioStreamOggVorbis.load_from_buffer(f.get_buffer(c[2]))


func _ready() -> void:
	_load_packs()
	add_child(_player)
	_player.finished.connect(func():
		if _clip_tok == _token:
			_clip_tok = -1
			_advance(_token))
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
	_clip_tok = -1
	_player.stop()
	if available():
		DisplayServer.tts_stop()


func speak(text: String, lang: String) -> void:
	speak_seq([[text, lang]])


func speak_seq(items: Array) -> void:
	stop()
	_queue = items.duplicate()
	_next(_token)


func _next(tok: int) -> void:
	if tok != _token or _queue.is_empty():
		return
	var it: Array = _queue.pop_front()
	var text: String = it[0]
	if text.strip_edges() == "":
		_next(tok)
		return
	# 日文預錄音檔優先
	if String(it[1]).begins_with("ja") and has_clip(text):
		var st := _clip_stream(text)
		if st:
			_player.stream = st
			_clip_tok = tok
			_player.play()
			return
	if not available():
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
