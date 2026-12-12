extends SceneTree
# Run with a visible rendering backend. This never opens player saves.
var board
var path: String

func _init():
	call_deferred("run")

func snap(name: String):
	board.transition=0
	board.flight=0
	board.message_left=0
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(path.path_join(name+".png"))
	print(name, " ", image.get_size(), " ",result)
	for key in board.zones:
		var rect: Rect2 = board.zones[key]
		if not Rect2(Vector2.ZERO,board.extent).grow(1).encloses(rect):
			push_error("Outside viewport "+key)
		for other in board.zones:
			if key<other and rect.intersects(board.zones[other]):
				push_error("Overlap %s %s %s"%[name,key,other])

func run():
	path=OS.get_cmdline_user_args()[0]
	board=load("res://main.tscn").instantiate()
	board.testing=true
	root.add_child(board)
	await process_frame
	for dims in [Vector2i(1280,800),Vector2i(450,960),Vector2i(800,800)]:
		root.size=dims
		await process_frame
		await process_frame
		var prefix := str(dims.x)+"-"
		board.go_home()
		board.game.book.seen=false
		board.game.saves.free={}
		await snap(prefix+"home")
		board.activate("week")
		await snap(prefix+"week")
		board.activate("close")
		board.activate("free")
		await snap(prefix+"first")
		board.activate("card0")
		board.activate("card1")
		await snap(prefix+"two")
		board.activate("card2")
		await snap(prefix+"play")
		board.activate("play")
		await snap(prefix+"echo")
		for i in 3:
			if board.panel!="": break
			board.picks=board.game.suggestion()
			board.activate("play")
		await snap(prefix+"result")
		board.go_home()
		board.activate("daily")
		board.activate("hint")
		await snap(prefix+"daily")
		board.activate("help")
		await snap(prefix+"help")
		board.go_home()
		board.activate("atlas")
		await snap(prefix+"atlas")
	quit()
