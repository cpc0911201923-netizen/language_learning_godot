extends Node
## 截圖：xvfb-run godot --path . --rendering-driver opengl3 -- --shots=/tmp/shots

var main
var dir := "/tmp/shots"


func run() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			dir = a.substr(8)
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(0.5)
	await _shot("01_home")
	main.kind = "v"
	main.go("levels")
	await _shot("02_levels")
	main.lv = "N5"
	main.go("list")
	await _shot("03_list")
	main.go("card", {"list": Data.items("v", "N5"), "i": 455})
	await _shot("04_card_vocab")
	main.kind = "g"
	main.lv = "N3"
	main.go("card", {"list": Data.items("g", "N3"), "i": 5})
	await _shot("05_card_grammar")
	main.go("menu")
	await _shot("06_menu_grammar")
	main.kind = "v"
	main.lv = "N5"
	main.go("quiz", {"q": Data.items("v", "N5").slice(0, 5)})
	await _wait(1.0)
	await _shot("07_quiz_vocab")
	main._screen.pick(0)
	await _wait(0.3)
	await _shot("08_quiz_vocab_answered")
	main.kind = "g"
	main.lv = "N3"
	Settings.gd = "j2t"
	main.go("quiz", {"q": Data.items("g", "N3").slice(0, 5)})
	await _wait(1.0)
	await _shot("09_quiz_grammar")
	var qz = main._screen
	qz.pick(qz.opts.find(qz.ex))
	await _wait(0.3)
	await _shot("10_quiz_grammar_answered")
	get_tree().quit()


func _shot(name: String) -> void:
	await _wait(0.4)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, name])


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
