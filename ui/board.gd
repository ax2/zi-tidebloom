extends "res://ui/painter.gd"

const Voyage = preload("res://core/voyage.gd")
var game := Voyage.new()
var panel := ""
var page := 0
var picks: Array = []
var flight := 0.0
var transition := 0.0
var message := ""
var message_left := 0.0

func harbor() -> void:
	var cx := center.x
	var h := extent.y
	var top := 67.0 if phone else 51.0
	var d := 76.0 if phone else 56.0
	var right := extent.x-top
	pill("atlas",Vector2(top+55,top),Vector2(d+110,d),"航 海 录",false,"book",true,24 if phone else 20)
	round_button("help",Vector2(right-d-15,top),"help",d)
	round_button("settings",Vector2(right,top),"sound" if game.book.sound else "silent",d)
	var y := h*(0.214 if phone else 0.139)
	var fs := 118 if phone else 94
	label(Vector2(cx,y+3),"潮 生",fs,Color("ffeecb"),true,TITLE)
	label(Vector2(cx,y),"潮 生",fs,INK,true,TITLE)
	label(Vector2(cx,y+fs*0.75),"T I D E B L O O M",22 if phone else 17,JADE,true)
	for signum in [-1,1]:
		var x: float = cx+signum*fs*1.25
		draw_line(Vector2(x,y+fs*0.75),Vector2(x+signum*46,y+fs*0.75),JADE,1.6,true)
		star(Vector2(x+signum*49,y+fs*0.75),6,JADE)
	var cw := minf(190.0,h*0.151) if phone else minf(161.0,h*0.213)
	for i in 4:
		var spacing := (i-1.5)
		var pos := Vector2(cx+spacing*cw*0.69,h*(0.522 if phone else 0.515)+spacing*spacing*cw*0.137)
		pos.y+=sin(clock*1.28+i*0.58)*3
		card(pos,[2,10,15,23][i],cw,spacing*0.205)
	var cont: bool = not game.saves.free.is_empty()
	var action := "继续航行" if cont else "启   航"
	var by := h*(0.786 if phone else 0.846)
	var dims := Vector2(380,99) if phone else Vector2(289,72)
	pill("free",Vector2(cx,by),dims,action,true,"boat",true,36 if phone else 28)
	var daily_y := by+(133 if phone else 82)
	if phone:
		pill("week",Vector2(cx-137,daily_y-8),Vector2(250,74),"本周委托",false,"hint",true,26)
		pill("daily",Vector2(cx+137,daily_y-8),Vector2(250,74),"每日潮汐",false,"day",true,26)
	else:
		pill("daily",Vector2(cx+278,by),Vector2(193,60),"每日潮汐",false,"day",true,21)
		pill("week",Vector2(cx-278,by),Vector2(193,60),"本周委托",false,"hint",true,21)

func table() -> void:
	var r := game.r
	var h := extent.y
	var cx := center.x
	var d := 76.0 if phone else 56.0
	var top := 65.0 if phone else 49.0
	var mid := Vector2(cx,top)
	round_button("home",Vector2(top,top),"back",d)
	round_button("help",Vector2(extent.x-top,top),"help",d)
	if not phone:
		round_button("settings",Vector2(extent.x-top-72,top),"sound" if game.book.sound else "silent",d)
		pill("confirm",Vector2(top+115,top),Vector2(140,49),"结束航行",false,"",true,18)
	var island := "第 %02d 岛"%r.island
	if game.slot=="daily": island="每日  %02d"%r.island
	var loc := island+"   ·   "+str(game.ISLANDS[(r.island-1)%8])
	var title_at := mid+Vector2(0,8 if phone else 0)
	box(title_at,Vector2(396,75) if phone else Vector2(333,56),NIGHT,40,GOLD,1,6)
	label(title_at,loc,29 if phone else 23,PAPER,true)
	var gauge_y := h*0.151 if phone else 119.0
	var gauge := Vector2(cx,gauge_y)
	var gw := 610.0 if phone else 520.0
	var gh := 100.0 if phone else 79.0
	box(gauge,Vector2(gw,gh),Color("fffbefeF"),25,Color.WHITE,2,7)
	var score := "%d  /  %d"%[r.score,game.target()]
	label(gauge+Vector2(-gw*0.285,-gh*0.13),score,32 if phone else 26,JADE,true)
	var turns := "剩余 %d 手"%r.left
	label(gauge+Vector2(gw*0.30,-gh*0.13),turns,27 if phone else 21,INK,true)
	for i in 4:
		star(gauge+Vector2((i-1.5)*23,-gh*0.13),10,Color("e29633") if i<r.left else Color("b4c9bf"))
	var bar := gauge+Vector2(0,gh*0.272)
	var length := gw-66.0
	box(bar,Vector2(length,9),Color("d4e5de"),6)
	var preview := game.forecast(picks)
	var addition: int = preview.get("points",0)
	for count in [r.score+addition,r.score]:
		var width := length*minf(1.0,float(count)/game.target())
		if width>0:
			box(bar+Vector2((width-length)/2,0),Vector2(width,9),JADE if count==r.score else Color("efad4b"),6)
	var banner := game.WEATHER[r.sky] as String
	if r.guided and picks.size()<3: banner="试试  3 → 4 → 5   ·   相邻点数连线"
	elif r.guided: banner="点击出牌，末张留给下一手"
	elif r.echo<0 and r.sky==0: banner="同色或相差 1，连线得分"
	elif r.sky==0: banner="接上左侧尾牌  +4"
	var hint_y := gauge_y+gh*0.5+(43 if phone else 30)
	box(Vector2(cx,hint_y),Vector2(560,59) if phone else Vector2(401,44),NIGHT,28)
	label(Vector2(cx,hint_y),banner,25 if phone else 20,PAPER,false,FONT,510 if phone else 380)
	# A translucent dock accepts any order. Solid gold bridges denote active links.
	var row_y := (hint_y+h*0.49)*0.5 if phone else (hint_y+h*0.535)*0.5
	var sw := clampf(h*0.076,84,111) if phone else 75.0
	var gap := sw*1.54
	var start_x := cx-gap*0.77
	var prev := Vector2(start_x-gap,row_y)
	var landing := Vector2.ZERO
	var item := r.echo as int
	if item>=0: card(prev,item,sw*0.72)
	else:
		box(prev,Vector2.ONE*sw*0.74,NIGHT,60,PALE,1)
		icon(prev,"boat",sw*0.44,GOLD)
	for i in 3:
		var here := Vector2(start_x+i*gap,row_y)
		var selected := i<picks.size()
		var id: int = r.hand[picks[i]] if selected else -1
		var linked := selected and game.links(item,id)
		var line_col := GOLD if linked else Color("e3fff9aa")
		var midgap := (here+prev)*0.5
		draw_line(prev+Vector2(sw*0.49,0),here-Vector2(sw*0.49,0),line_col,5 if linked else 2,true)
		if linked: star(midgap,12,GOLD)
		else: draw_circle(midgap,4,line_col)
		if selected:
			if flight>0 and i==picks.size()-1: landing=here
			else: card(here,id,sw)
			hit("pick"+str(picks[i]),here,Vector2(sw,sw*1.56))
		else:
			box(here,Vector2(sw,sw*1.56),Color("103e4e79"),12,Color("fdf9e5df"),2)
			label(here,str(i+1),int(sw*0.37),Color("fffae9df"),false,TITLE)
		prev=here
		item=id
	var info_y := row_y+sw*0.78+(43 if phone else 29)
	var info := "依次选三张牌"
	if picks.size()>0: info="已选  %d / 3     ·     点按撤回"%picks.size()
	if not preview.is_empty():
		info="%s   +%d    ›"%[preview.label,addition]
		hit("breakdown",Vector2(cx,info_y),Vector2(320,58 if phone else 43))
	box(Vector2(cx,info_y),Vector2(420,58) if phone else Vector2(304,42),NIGHT,32)
	label(Vector2(cx,info_y),info,26 if phone else 20,GOLD if addition>0 else PAPER,true)
	var control_y := h-(79 if phone else 57)
	var cards_top := info_y+(58 if phone else 37)
	var cards_bottom := control_y-(78 if phone else 53)
	var room := cards_bottom-cards_top
	var cw := minf(181,(room-20)/3.12) if phone else minf(145,room/1.56)
	var pitch := minf(208,cw+34) if phone else cw+22
	var last: int = r.echo if picks.is_empty() else r.hand[picks.back()]
	for i in 6:
		var x: float = cx+(i%3-1 if phone else i-2.5)*pitch
		var y := (cards_top+cards_bottom)*0.5
		if phone: y+=(1 if i>=3 else -1)*(cw*0.78+12)
		var ix := picks.find(i)+1
		var key := "card"+str(i)
		var pos := Vector2(x,y)
		if ix>0 or key==focused: pos.y-=8
		if game.book.motion: pos.y+=220*transition*transition
		var match_next := ix==0 and picks.size()<3 and game.links(last,r.hand[i])
		card(pos,r.hand[i],cw,0,match_next,ix)
		if match_next:
			var jewel := pos+Vector2(0,-cw*0.78)
			draw_circle(jewel,12,JADE)
			star(jewel,9,GOLD)
		hit(key,Vector2(x,y),Vector2(cw+10,cw*1.56+12))
	if flight>0 and not picks.is_empty():
		var t:=pow(flight/0.2,2)
		var origin: Vector2=zones["card"+str(picks.back())].get_center()
		var location:=landing.lerp(origin,t)-Vector2(0,sin(t*PI)*54)
		card(location,r.hand[picks.back()],lerpf(sw,cw,t),sin(t*PI)*0.10)
	var btn_h := 89.0 if phone else 67.0
	var width := 216.0 if phone else 235.0
	pill("play",Vector2(cx,control_y),Vector2(width,btn_h),"出  牌",true,"boat",picks.size()==3,30 if phone else 25)
	var dx := 204.0 if phone else 230.0
	pill("swap",Vector2(cx-dx,control_y),Vector2(152 if phone else 170,btn_h*0.9),"换牌 "+str(r.swaps),false,"swap",r.swaps>0 and picks.size()>0,24 if phone else 21)
	pill("bag",Vector2(cx+dx,control_y),Vector2(152 if phone else 170,btn_h*0.9),"信物 "+str(r.gifts.size()),false,"bag",true,24 if phone else 21)
	round_button("clear",Vector2(cx-323 if phone else cx-377,control_y),"close",62)
	if r.hint:
		round_button("hint",Vector2(cx+323 if phone else cx+377,control_y),"hint",62,true)
	else:
		icon(Vector2(cx+323 if phone else cx+377,control_y),"hint",32,Color("ffffff77"))
