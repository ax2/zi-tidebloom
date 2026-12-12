extends "res://ui/board.gd"

var pw: float
var ph: float
var pt: float
var fs: int

func spot(y: float, dx:=0.0) -> Vector2:
	return Vector2(center.x+dx,pt+ph*y)

func line_text(y: float, value: String, px:=0, col:=INK, strong:=false) -> void:
	label(spot(y),value,px if px>0 else fs,col,strong,FONT,pw-74)

func wide(key: String, text: String, y:=0.875, enabled:=true, primary:=true, glyph:="") -> void:
	pill(key,spot(y),Vector2(366,86) if phone else Vector2(302,64),text,primary,glyph,enabled,fs)

func arrows(y: float, left: String, right: String) -> void:
	var d := 78 if phone else 58
	round_button(left,spot(y,83-pw*0.5),"back",d)
	round_button(right,spot(y,pw*0.5-83),"next",d)

func pages(count: int) -> void:
	var d := 76 if phone else 56
	if page>0: round_button("page-",spot(0.89,-138),"back",d)
	if page<count-1: round_button("page+",spot(0.89,138),"next",d)
	line_text(0.89,"%d  /  %d"%[page+1,count],fs,DIM)

func overlay() -> void:
	var r := game.r
	var b := game.book
	var titles := {"week":"本周委托","help":"航行指南","setup":"选择航船","atlas":"航 海 录","bag":"船舱","settings":"偏 好",
		"gift":"择一信物","victory":"八岛归航","lost":"潮 落","confirm":"结束航行","breakdown":"得分预览"}
	pw=650 if phone else 700
	ph=minf(975,extent.y-90) if phone else 622
	pt=center.y-ph*0.5
	fs=29 if phone else 23
	draw_rect(Rect2(-offset/zoom,size/zoom),Color("052d3aa8"))
	box(center,Vector2(pw,ph),PAPER,39,GOLD,3,19)
	box(center,Vector2(pw-28,ph-28),Color.TRANSPARENT,29,Color("d9cda7"),1)
	line_text(0.105,titles[panel],41 if phone else 33,INK,true)
	rule_line(spot(0.18),200,Color("ba8949"))
	if not panel in ["gift","victory","lost"]:
		round_button("close",Vector2(center.x+pw*0.5-64,pt+67),"close",68 if phone else 50)
	match panel:
		"week":
			var jobs:=game.contracts()
			for i in 3:
				var y:=0.303+i*0.16
				var progress: float=float(b.tasks[i])/jobs[i][1]
				label(spot(y,-107),jobs[i][0],fs,INK,true)
				label(spot(y,150),"%d / %d"%[b.tasks[i],jobs[i][1]],fs,JADE,true)
				if progress>=1: icon(spot(y,235),"check",34,JADE)
				box(spot(y+0.052),Vector2(456,10),PALE,7)
				if progress>0: box(spot(y+0.052,(progress-1)*228),Vector2(progress*456,10),JADE,7)
			line_text(0.78,"累计完成  %d  份"%b.stamps,fs,JADE,true)
			line_text(0.878,"每份航历 +15   ·   周一更新",fs-3,DIM)
		"settings":
			wide("sound","音效   "+("开" if b.sound else "关"),0.35,true,b.sound,"sound" if b.sound else "silent")
			wide("motion","动态效果   "+("开" if b.motion else "关"),0.52,true,b.motion,"hint")
			line_text(0.71,"每手自动存档  ·  本地离线",0,DIM)
			line_text(0.82,"潮生    0.1.0",0,DIM)
			line_text(0.903,"Godot Engine   ·   godotengine.org/license",fs-7,DIM)
		"setup":
			var ship: Array=game.SHIPS[b.ship]
			var unlocked: bool=b.xp>=ship[2]
			arrows(0.344,"ship-","ship+")
			icon(spot(0.26),"boat",54,JADE)
			line_text(0.345,ship[0],fs+6,JADE,true)
			line_text(0.45,ship[1],fs-1,DIM)
			arrows(0.634,"level-","level+")
			line_text(0.63,game.LEVELS[b.level],fs+4,INK,true)
			line_text(0.74,"首岛目标   %d"%(65+b.level*10),fs-3,DIM)
			wide("begin","启航" if unlocked else "航历 %d / %d 解锁"%[b.xp,ship[2]],0.875,unlocked,true,"boat")
		"help":
			if page==0:
				for i in 3: card(spot(0.355,(i-1)*124),[2,9,16][i],96)
				line_text(0.565,"按顺序点三张牌，再出牌",fs,JADE,true)
				line_text(0.66,"同色或点数差 1，连线 +4")
				line_text(0.75,"每岛 4 手，达到目标即可过关")
			elif page==1:
				line_text(0.28,"末张会留在下一手左侧",fs,JADE,true)
				line_text(0.38,"接上它，再得 4 分")
				line_text(0.5,"两条内连线额外 +4")
				line_text(0.6,"同色 +6    顺子 +6    三同点 +12")
				line_text(0.727,"点预估分数查看每项加成",fs-2,DIM)
			else:
				line_text(0.275,"选 1 至 3 张换牌，不耗手数")
				line_text(0.39,"金星标记能连上的牌")
				line_text(0.50,"点右下星光，每岛推荐一次")
				line_text(0.62,"信物只在本次航行生效")
				line_text(0.74,"每日潮汐使用相同种子与白帆",fs-2,DIM)
			pages(3)
		"atlas":
			if page==0:
				line_text(0.277,"航历  %d     ·     通关  %d"%[b.xp,b.wins],fs+2,JADE,true)
				line_text(0.39,"最远 %d 岛     总分 %d     单手 %d"%[b.cleared,b.best,b.peak])
				line_text(0.49,"今日最佳   %d"%(b.daily_best if b.daily==Time.get_date_string_from_system() else 0),0,DIM)
				line_text(0.611,"印记 %d / 12      信物 %d / 16"%[b.marks.size(),b.found.size()])
				line_text(0.74,"过岛和新印记积累航历，解锁新船",fs-3,DIM)
			elif page<=2:
				for i in 6:
					var id := (page-1)*6+i
					var row: Array = game.MARKS[id]
					var y := 0.27+i*0.097
					var color := JADE if id in b.marks else Color("7b8d88")
					if id in b.marks: icon(spot(y,-232),"check",32,color)
					label(spot(y,-150),row[0],fs,color,true)
					label(spot(y,86),row[1],fs-2,color,false,FONT,331)
			else:
				for i in 8:
					var id := (page-3)*8+i
					gift_line(id,0.249+i*0.077,id in b.found)
			pages(5)
		"bag":
			var ship: Array=game.SHIPS[r.ship]
			line_text(0.25,ship[0]+"   ·   "+ship[1],fs-1,JADE,true)
			line_text(0.331,game.LEVELS[r.level]+"   ·   总分 "+str(r.total)+"   ·   航历 +"+str(r.gain),fs-3,DIM)
			if r.gifts.is_empty(): line_text(0.516,"过岛后可挑选信物",0,DIM)
			for i in mini(6,r.gifts.size()-page*6):
				gift_line(r.gifts[page*6+i],0.422+i*0.069,true)
			if r.gifts.size()>6:
				if page>0: round_button("page-",spot(.886,-221),"back",62)
				if (page+1)*6<r.gifts.size(): round_button("page+",spot(.886,221),"next",62)
			pill("confirm",spot(.886),Vector2(269,69),"结束航行",false,"",true,fs-2)
		"breakdown":
			var values := game.forecast(picks)
			var rows := ["点数","连线","牌型","航船","海况","信物"]
			for i in 6:
				var value: int=values[["base","chain","pattern","boat","wind","extra"][i]]
				label(spot(0.263+i*0.084,-118),rows[i],fs,DIM)
				label(spot(0.263+i*0.084,118),"+%d"%value,fs,JADE,true)
			wide("close",values.label+"   +"+str(values.points),0.86)
		"confirm":
			line_text(0.37,"放弃本次航行？",fs+4,INK,true)
			line_text(0.475,"已获得的航历和收藏会保留",fs-1,DIM)
			wide("close","继续航行",0.66)
			wide("abandon","结束并返港",0.82,true,false)
		"gift":
			line_text(0.247,"第 %d 岛  ·  %d 分  ·  本航程生效"%[r.island,r.score],fs-2,DIM)
			for i in r.offers.size():
				var id: int = r.offers[i]
				var key := "gift"+str(id)
				var y: float = 0.398+i*0.198
				var dims := Vector2(pw-97,ph*0.157)
				var shade := Color("c7eadc") if key==focused else Color("edf2df")
				box(spot(y),dims,shade,23,Color("bed5bf"),2,4)
				hit(key,spot(y),dims)
				var item: Array = game.GIFTS[id]
				card(spot(y,-197),item[2]*6+i+1,ph*0.083)
				label(spot(y-0.034,10),item[0],fs+2,JADE,true)
				label(spot(y+0.032,10),item[1],fs-2,DIM,false,FONT,322)
				icon(spot(y,226),"next",29,JADE)
		"victory","lost":
			var won:=panel=="victory"
			icon(spot(0.29),"boat",68,JADE)
			line_text(0.418,"第 %d 岛    %d / %d"%[r.island,r.score,game.target()],fs+6,JADE,true)
			line_text(0.524,"总分 %d     单手最佳 %d"%[r.total,r.peak])
			line_text(0.607,"航历  +%d"%r.gain,fs,DIM)
			wide("onward" if won else "retry","驶向远洋" if won else "再来一局",0.745)
			wide("finish","返港",0.888,true,false)

func gift_line(id: int,y: float,found: bool) -> void:
	var item: Array = game.GIFTS[id]
	var col: Color = HUES[item[2]] if found else DIM
	icon(spot(y,-246),str(item[2]),29,col)
	label(spot(y,-146),item[0],fs-3,col,true)
	label(spot(y,90),item[1] if found else "尚未获得",fs-4,DIM,false,FONT,339)
