extends "res://core/almanac.gd"

# Plain dictionaries are intentionally serializable. No Node, display or wall clock
# participates in a voyage. The UI supplies the seed and the local calendar date.
var book := {
	"xp":0, "marks":[], "found":[], "best":0, "peak":0, "wins":0,
	"cleared":0, "daily":"", "daily_best":0, "sound":true, "motion":true,
	"ship":0, "level":0, "seen":false, "runs":0,
	"week":0, "tasks":[0,0,0], "stamps":0
}
var r := {}
var saves := {"free":{}, "daily":{}}
var slot := "free"

# Monday-based weeks, using the local date supplied by the UI (no network clock).
func calendar(day: String) -> void:
	var days := floori(Time.get_unix_time_from_datetime_string(day+"T00:00:00") / 86400.0)
	var monday := days - posmod(days+3,7)
	if book.week != monday:
		book.week = monday
		book.tasks = [0,0,0]

func contracts() -> Array:
	var cycle := floori(book.week/7.0)
	var kind := posmod(cycle,4)
	var tail := posmod(cycle*5,6)+1
	var combo := posmod(cycle,3)
	return [
		["打出「%s」牌"%SUITS[kind],18,kind],
		["尾牌留 %d 点"%tail,6,tail],
		[["打出顺子","打出同色","三色且两连"][combo],[5,5,4][combo],combo]
	]

func _progress(picks: Array, result: Dictionary) -> void:
	if book.week == 0: return
	var jobs := contracts()
	var gained := [0,0,0]
	for i in picks:
		gained[0] += int(suit(r.hand[i])==jobs[0][2])
	gained[1] = int(rank_of(r.echo)==jobs[1][2])
	gained[2] = int([result.run,result.label in ["同色","同色顺子"],result.varied and result.full][jobs[2][2]])
	for i in 3:
		if book.tasks[i] >= jobs[i][1]: continue
		book.tasks[i]=mini(jobs[i][1],book.tasks[i]+gained[i])
		if book.tasks[i]==jobs[i][1]:
			book.stamps+=1
			_earn(15)

func resume(key: String) -> void:
	slot = key
	r = saves[key]

func start(number: int, ship := 0, level := 0, date := "", guided := false) -> void:
	slot = "daily" if date != "" else "free"
	if slot == "daily":
		ship = 0
		level = 1
		guided = false
		if book.daily != date:
			book.daily = date
			book.daily_best = 0
	book.runs += 1
	r = {"seed":number, "ship":ship, "level":level, "date":date, "island":1,
		"gifts":[], "total":0, "peak":0, "gain":0, "guided":guided, "phase":"play"}
	saves[slot] = r
	_arrive()

func _shuffle(data: Array, salt: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = (r.seed * 1013 + r.island * 73123 + salt * 47) ^ 0x5098c29
	for i in range(data.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var value = data[i]
		data[i] = data[j]
		data[j] = value

func _arrive() -> void:
	r.phase = "play"
	r.score = 0
	r.left = 4
	r.hint = true
	r.echo = -1
	r.swaps = 2 if r.ship == 0 else 1
	r.offers = []
	r.deck = range(24)
	_shuffle(r.deck, 0)
	r.hand = []
	if r.guided and r.island == 1:
		for id in [2, 9, 4, 19, 17, 7]:
			r.hand.append(id)
			r.deck.erase(id)
	else:
		for i in 6:
			r.hand.append(r.deck.pop_back())
	var skies := range(1, 8)
	_shuffle(skies, 2)
	r.sky = 0 if r.island == 1 else skies[0]
	if r.island >= 12:
		_mark(9)

func target() -> int:
	var base: int = GOALS[mini(7, r.island - 1)] + maxi(0, r.island - 8) * 13
	return base + r.level * (8 + r.island * 2)

static func suit(card: int) -> int:
	return floori(card / 6.0)

static func rank_of(card: int) -> int:
	return card % 6 + 1

static func links(first: int, second: int) -> bool:
	return first >= 0 and (suit(first) == suit(second) or absi(first % 6 - second % 6) == 1)

func valid(picks: Array) -> bool:
	var seen := {}
	for i in picks:
		if typeof(i) != TYPE_INT or i < 0 or i >= 6 or seen.has(i):
			return false
		seen[i] = true
	return true

# The same pure preview powers live scoring, actual play and hint searches.
func forecast(picks: Array) -> Dictionary:
	if picks.size() != 3 or not valid(picks):
		return {}
	var a: int = r.hand[picks[0]]
	var b: int = r.hand[picks[1]]
	var c: int = r.hand[picks[2]]
	var x := rank_of(a)
	var y := rank_of(b)
	var z := rank_of(c)
	var same := suit(a) == suit(b) and suit(b) == suit(c)
	var varied := suit(a) != suit(b) and suit(b) != suit(c) and suit(a) != suit(c)
	var run := absi(x-y) == 1 and y-x == z-y
	var connected := int(links(a,b)) + int(links(b,c))
	var echo := int(links(r.echo,a))
	var color := int(suit(a) == suit(b)) + int(suit(b) == suit(c))
	var step := int(absi(x-y) == 1) + int(absi(y-z) == 1)
	if echo:
		color += int(suit(r.echo) == suit(a))
		step += int(absi(rank_of(r.echo)-x) == 1)
	var chain := (connected + echo) * 4 + int(connected == 2) * 4
	var pattern := int(same) * 6 + int(run) * 6 + int(x == y and y == z) * 12
	var boat: int = [0, step*2, int(varied)*6, int(x == z)*12][r.ship]
	var wind: int = [0, color*2, step*2, z, int(varied)*5, int(x==z)*8, echo*5, int(same or run)*6][r.sky]
	var extra := 0
	for id in r.gifts:
		match id:
			0,1,2,3: extra += 3 * (int(suit(a)==id) + int(suit(b)==id) + int(suit(c)==id))
			4: extra += int(same)*14
			5: extra += int(run)*12
			6: extra += echo*5
			7: extra += (int(x<=2) + int(y<=2) + int(z<=2))*4
			8: extra += color*3
			9: extra += int(varied)*6
			10: extra += int(r.left==4)*13
			11: extra += int(r.left==1)*16
			12: extra += int(x==z)*10
			13: extra += int(x<y and y<z)*7
			14: extra += int(x>y and y>z)*7
			15: extra += (int(x==y)+int(y==z)+int(x==z))*6
	var label := ["散牌","相连","共鸣"][connected] as String
	if same: label = "同色"
	if run: label = "顺子"
	if same and run: label = "同色顺子"
	if x == y and y == z: label = "三叠"
	return {"points":x+y+z+chain+pattern+boat+wind+extra, "label":label,
		"base":x+y+z,"chain":chain,"pattern":pattern,"boat":boat,"wind":wind,"extra":extra,
		"full":connected == 2, "varied":varied, "run":run, "echo":echo}

func suggestion() -> Array:
	var best := []
	var high := -1
	for a in 6:
		for b in 6:
			if a == b: continue
			for c in 6:
				if c == a or c == b: continue
				var value: int = forecast([a,b,c]).points
				if value > high:
					high = value
					best = [a,b,c]
	return best

func _replace(picks: Array) -> void:
	for i in picks:
		r.hand[i] = r.deck.pop_back()

func swap_cards(picks: Array) -> bool:
	if r.phase != "play" or r.swaps < 1 or picks.size() > 3 or picks.is_empty() or not valid(picks):
		return false
	r.guided = false
	r.swaps -= 1
	_replace(picks)
	return true

func _earn(amount: int) -> void:
	r.gain += amount
	book.xp += amount

func _mark(id: int) -> void:
	if not book.marks.has(id):
		book.marks.append(id)
		_earn(5)

func play(picks: Array) -> bool:
	if r.phase != "play" or picks.size() != 3 or not valid(picks):
		return false
	var f := forecast(picks)
	r.guided = false
	book.seen = true
	r.left -= 1
	r.score += f.points
	r.total += f.points
	r.echo = r.hand[picks[2]]
	_progress(picks,f)
	r.peak = maxi(r.peak, f.points)
	book.peak = maxi(book.peak, f.points)
	book.best = maxi(book.best, r.total)
	if slot == "daily" and book.daily == r.date:
		book.daily_best = maxi(book.daily_best, r.total)
	_mark(0)
	if f.full: _mark(1)
	if f.label == "同色顺子": _mark(2)
	if f.run and f.varied: _mark(3)
	if f.label == "三叠": _mark(4)
	if f.points >= 50: _mark(5)
	if f.points >= 70: _mark(6)
	if r.score >= target():
		_earn(10 + r.left * 2)
		book.cleared = maxi(book.cleared, r.island)
		if r.left >= 2: _mark(7)
		if slot == "daily": _mark(10)
		if r.island == 8:
			book.wins += 1
			_mark(8)
			_earn(25)
			r.phase = "victory"
		else:
			_offer()
	elif r.left == 0:
		r.phase = "lost"
	else:
		_replace(picks)
	return true

func _offer() -> void:
	var pool := range(GIFTS.size())
	for id in r.gifts:
		pool.erase(id)
	if pool.is_empty():
		r.island += 1
		_arrive()
		return
	_shuffle(pool, 1)
	r.offers = pool.slice(0, 3)
	r.phase = "gift"

func onward() -> void:
	if r.phase == "victory":
		_offer()

func take(id: int) -> bool:
	if r.phase != "gift" or not r.offers.has(id):
		return false
	r.gifts.append(id)
	if not book.found.has(id):
		book.found.append(id)
		if book.found.size() == GIFTS.size():
			_mark(11)
	r.island += 1
	_arrive()
	return true
