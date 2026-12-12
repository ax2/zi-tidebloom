extends SceneTree

# Use game controls and public rules to verify transitions, without a player save.
var board
var failed := 0
var played := 0

func _init():
	call_deferred("run")

func check(ok, reason):
	if not ok:
		printerr("FAIL ",reason)
		failed+=1

func run():
	board=load("res://main.tscn").instantiate()
	board.testing=true
	root.add_child(board)
	var g=board.game
	board.activate("free")
	board.activate("card0")
	board.activate("card1")
	board.activate("home")
	board.activate("daily")
	check(board.picks==[] and g.slot=="daily","daily")
	board.activate("hint")
	check(board.picks.size()==3 and not g.r.hint,"hint")
	board.activate("home")
	board.activate("free")
	check(board.picks==[0,1] and g.slot=="free","resume")
	board.activate("card2")
	board.activate("breakdown")
	board.back()
	board.activate("play")
	check(g.r.score==30 and g.r.left==3 and g.r.echo==4,"guided play")
	board.activate("card0")
	board.activate("swap")
	check(g.r.left==3 and g.r.swaps==1 and board.picks.is_empty(),"swap")
	board.activate("bag")
	board.activate("confirm")
	board.activate("abandon")
	check(g.saves.free.is_empty() and not g.saves.daily.is_empty(),"independent retirement")
	board.activate("free")
	check(board.panel=="setup","ship picker")
	board.activate("begin")
	for phase in ["victory","lost"]:
		g.start(1729)
		board.enter("free")
		for n in 55:
			if board.panel=="gift":
				board.activate("gift"+str(g.r.offers[0]))
				check(board.panel=="" and g.r.phase=="play","continue after gift")
			elif board.panel=="":
				var selects=g.suggestion() if phase=="victory" else [0,1,2]
				for i in selects:
					board.activate("card"+str(i))
				board.activate("play")
				played+=1
			else:
				break
		check(board.panel==phase,phase)
		if board.panel=="victory":
			board.activate("onward")
			check(board.panel=="gift","enter endless")
			board.activate("gift"+str(g.r.offers[0]))
			check(g.r.island==9 and board.panel=="","endless")
		else:
			board.activate("retry")
			check(board.panel=="setup","retry")
	board.go_home()
	board.activate("daily")
	check(board.picks.size()==3 and not g.r.hint,"pending hint")
	print("played=",played," failed=",failed)
	quit(int(failed>0))
