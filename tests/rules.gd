extends SceneTree

const Voyage = preload("res://core/voyage.gd")
const Journal = preload("res://core/journal.gd")
var checks := 0
var failed := 0

func check(condition, label):
	checks += 1
	if not condition:
		printerr("FAILED ",label)
		failed += 1

func _init():
	var game := Voyage.new()
	game.start(47)
	game.r.hand = [2,3,4,8,14,10]
	var best := [0,1,2]
	check(game.forecast(best).points == 36, "same-suit straight")
	check(game.forecast([0,3,4]).points == 21, "triple")
	check(game.forecast([2,1,0]).label == "同色顺子","reverse")
	check(not game.play([0,0,2]) and not game.swap_cards([-1]), "invalid selection")
	check(game.play(best) and game.r.echo == 4 and game.r.score == 36, "echo")
	check(game.links(4,3) and game.links(4,9) and not game.links(4,10), "link rule")
	for n in 36:
		var other := Voyage.new()
		other.start(n, n%4, n%3)
		game.start(n, n%4, n%3)
		check(game.r == other.r, "deterministic")
		for i in game.r.swaps:
			check(game.swap_cards([1,2,3]),"swap")
		check(not game.swap_cards([1]),"no more redraws")
		for turn in 4:
			if game.r.phase != "play": break
			var ids := {}
			for id in game.r.hand: ids[id] = true
			check(ids.size() == 6 and game.r.deck.size() >= 3, "no duplicates or short draw")
			var old: int = game.r.score
			var picks := game.suggestion()
			var points: int = game.forecast(picks).points
			game.play(picks)
			check(game.r.score == old+points, "forecast")
		check(game.r.phase in ["gift","lost"], "end of island")
		if game.r.phase == "gift":
			check(not game.take(-1), "bad gift")
			check(game.take(game.r.offers[0]) and game.r.island == 2 and game.r.gifts.size()==1,"choose")
	game.start(22,2,1)
	var snapshot := game.r.duplicate(true)
	game.start(20261212,3,2,"2026-12-12")
	check(game.r.ship==0 and game.r.level==1, "fair daily")
	game.play(game.suggestion())
	check(game.book.daily_best == game.r.total, "best daily")
	game.resume("free")
	check(game.r == snapshot,"independent runs")
	for i in 18:
		game.r.score = game.target()
		game.play([0,1,2])
		if i==7:
			check(game.r.phase=="victory" and game.book.wins==1,"win")
			game.onward()
		if i < 16: check(game.take(game.r.offers[0]), "gift exhaustion")
		check(game.r.island == i+2 and game.r.phase == "play","endless")
	check(game.book.found.size()==16 and game.book.marks.has(11),"collection")
	game.calendar("2026-12-12")
	var monday: int=game.book.week
	var tasks:=game.contracts()
	game.book.tasks=[17,5,tasks[2][1]-1]
	game.r.hand=[tasks[0][2]*6,9,12+tasks[1][2]-1,1,2,3]
	game.play([0,1,2])
	check(game.book.tasks[0]==18 and game.book.tasks[1]==6 and game.book.stamps>=2,"weekly stamps")
	game.calendar("2026-12-13")
	check(game.book.week==monday and game.book.tasks[0]==18,"same week")
	game.calendar("2026-12-14")
	check(game.book.week==monday+7 and game.book.tasks==[0,0,0] and game.book.stamps>=2,"weekly reset")
	var path := "user://unit-test-"
	var store := Journal.new(path)
	check(store.save(game),"save")
	game.book.xp += 1
	check(store.save(game),"second save")
	var loaded := Voyage.new()
	check(Journal.new(path).restore(loaded) and loaded.saves==game.saves and loaded.book==game.book,"round trip")
	FileAccess.open(path+"0",FileAccess.WRITE).store_8(42)
	check(Journal.new(path).restore(loaded) and loaded.book.xp==game.book.xp-1,"recover")
	for i in 2:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+str(i)))
	print("checks=",checks," failed=",failed)
	quit(int(failed>0))
