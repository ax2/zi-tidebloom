extends SceneTree

const Voyage = preload("res://core/voyage.gd")

func _init():
	var args := OS.get_cmdline_user_args()
	var count := 100 if args.is_empty() else int(args[0])
	for policy in [-1,0,1,2]:
		var passed := [0,0,0,0,0,0,0,0]
		var peak := 0
		for i in count:
			var game := Voyage.new()
			game.start(1729+i, 0, maxi(0,policy))
			while true:
				if game.r.phase == "play":
					game.play([0,1,2] if policy < 0 else game.suggestion())
				elif game.r.phase == "gift":
					passed[game.r.island-1] += 1
					game.take(game.r.offers[0])
				else:
					if game.r.phase == "victory":
						passed[7] += 1
					peak = maxi(peak, game.r.peak)
					break
		print("policy=%d n=%d clear=%s peak=%d" % [policy,count,passed,peak])
	quit()
