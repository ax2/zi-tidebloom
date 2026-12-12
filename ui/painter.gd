extends Control

const FONT = preload("res://art/body.ttf")
const TITLE = preload("res://art/display.ttf")
const DAWN = preload("res://art/dawn.png")
const DUSK = preload("res://art/dusk.png")
const DECK = preload("res://art/suits.png")
const INK = Color("113f46")
const JADE = Color("086666")
const PALE = Color("d4eee4")
const PAPER = Color("fff9eb")
const GOLD = Color("ffda92")
const DIM = Color("517175")
const NIGHT = Color("0c3c46ef")
const HUES = [Color("155899"),Color("c74620"),Color("146151"),Color("644296")]

var center: Vector2
var phone := false
var extent: Vector2
var offset: Vector2
var zoom := 1.0
var clock := 0.0
var zones: Dictionary = {}
var current := "home"
var held := ""
var focused := ""
var styles := {}

func canvas() -> void:
	draw_set_transform(offset,0,Vector2.ONE*zoom)

func layout() -> void:
	var bounds := Rect2(Vector2.ZERO,size)
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var screen := Vector2(DisplayServer.screen_get_size())
		if safe.has_area() and screen.x > 0 and screen.y > 0:
			bounds = Rect2(safe.position*size/screen,safe.size*size/screen)
	phone = bounds.size.x < bounds.size.y*0.93
	var base := Vector2(720,1130) if phone else Vector2(1060,720)
	zoom = minf(bounds.size.x/base.x,bounds.size.y/base.y)
	extent = bounds.size/zoom
	extent.x = minf(extent.x,1460)
	extent.y = minf(extent.y,1600 if phone else 930)
	offset = bounds.get_center() - extent*zoom*0.5
	center = extent * 0.5
	zones.clear()
	canvas()

func backdrop(night: bool) -> void:
	var tex := DUSK if night else DAWN
	var src := tex.get_size()
	var visible := size/maxf(size.x/src.x,size.y/src.y)
	var anchor := Vector2(0.27 if night else 0.73,0.45)
	draw_texture_rect_region(tex,Rect2(Vector2.ZERO,size),Rect2((src-visible)*anchor,visible))
	for i in 32:
		var at := Vector2(fposmod(i*167.7+clock*3.0,size.x),size.y*(0.53+0.41*fposmod(i*0.376,1.0)))
		var blink := pow(maxf(sin(i*2.14+clock*1.5),0.0),4)
		if blink > 0.42: star(at, (2.5+i%5)*blink,Color(PAPER,0.8))

func box(pos: Vector2, dims: Vector2, fill: Color, radius:=20, line:=Color.TRANSPARENT, stroke:=0, shadow:=0) -> void:
	var key := hash([fill,radius,line,stroke,shadow])
	if not styles.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = fill
		style.set_corner_radius_all(radius)
		style.border_color = line
		style.set_border_width_all(stroke)
		style.shadow_color = Color("092d394d")
		style.shadow_size = shadow
		style.shadow_offset = Vector2(0,shadow*0.55)
		style.corner_detail = 10
		styles[key] = style
	draw_style_box(styles[key],Rect2(pos-dims*0.5,dims))

func label(at: Vector2, value: String, px: int, col:=INK, bold:=false, face: Font=FONT, width:=0.0) -> void:
	var sz := face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
	if width>0 and sz.x>width:
		px = maxi(10,floori(px*width/sz.x))
		sz = face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
	var point := at+Vector2(-sz.x*0.5,(face.get_ascent(px)-face.get_descent(px))*0.5)
	if bold:
		draw_string_outline(face,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,1,col)
	draw_string(face,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func star(pos: Vector2, r: float, color: Color) -> void:
	if r<1.25: return
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(pos+Vector2.RIGHT.rotated(i*PI/4.0)*r*(1 if i%2==0 else 0.31))
	draw_colored_polygon(pts,color)

func poly(pos: Vector2, pts: Array, scale_factor: float, color: Color, thickness:=2.5) -> void:
	var line := PackedVector2Array()
	for i in range(0,pts.size(),2):
		line.append(pos+Vector2(pts[i],pts[i+1])*scale_factor)
	draw_polyline(line,color,thickness*scale_factor,true)

func icon(pos: Vector2, shape: String, d: float, color: Color) -> void:
	var u := d/32
	match shape:
		"back": poly(pos,[5,-10,-6,0,5,10],u,color,3)
		"next": poly(pos,[-5,-10,6,0,-5,10],u,color,3)
		"close":
			poly(pos,[-9,-9,9,9],u,color)
			poly(pos,[-9,9,9,-9],u,color)
		"book":
			poly(pos,[0,11,-5,8,-13,8,-13,-10,-6,-10,0,-7,6,-10,13,-10,13,8,5,8,0,11,0,-7],u,color)
		"sound","silent":
			poly(pos,[-12,-4,-7,-4,0,-11,0,11,-7,4,-12,4,-12,-4],u,color)
			if shape=="sound":
				for i in [6,11]: draw_arc(pos,i*u,-0.9,0.9,15,color,2.4*u,true)
			else:
				poly(pos,[5,-4,13,4],u,color)
				poly(pos,[5,4,13,-4],u,color)
		"swap":
			for i in [-1,1]:
				poly(pos,[-12,5,11,5,5,11],u*i,color,2.7*i)
		"day":
			box(pos+Vector2(0,1)*u,Vector2(24,22)*u,Color.TRANSPARENT,4,color,2)
			poly(pos,[-11,-3,11,-3],u,color)
			for i in [-6,6]: poly(pos,[i,-14,i,-6],u,color)
			star(pos+Vector2(0,4)*u,4*u,color)
		"boat":
			poly(pos,[-14,6,14,6,8,12,-8,12,-14,6],u,color,2)
			draw_colored_polygon(PackedVector2Array([pos+Vector2(-1,-15)*u,pos+Vector2(-1,3)*u,pos+Vector2(-12,3)*u]),color)
			poly(pos,[3,-8,10,2,3,2,3,-8],u,color,2)
		"hint":
			star(pos+Vector2(-3,1)*u,12*u,color)
			star(pos+Vector2(8,-8)*u,6*u,color)
		"bag":
			poly(pos,[-12,-4,0,-12,12,-4,12,9,0,14,-12,9,-12,-4,0,2,12,-4],u,color,2.2)
			poly(pos,[0,1,0,13],u,color,2.2)
		"check": poly(pos,[-10,0,-3,7,11,-8],u,color,3)
		"0":
			for k in [-4,4]: poly(pos,[-13,k,-7,k-3,0,k,7,k+3,13,k],u,color,3)
		"1":
			draw_circle(pos,7*u,color,true,-1,true)
			for i in 8:
				var v := Vector2.RIGHT.rotated(i*PI/4)
				draw_line(pos+v*10*u,pos+v*14*u,color,2*u,true)
		"2": poly(pos,[-14,9,-3,-10,8,9,-14,9,-3,-10,1,-3,5,-8,14,9,7,9],u,color,2.6)
		"3":
			draw_line(pos+Vector2(-2.75,-11.7)*u,pos+Vector2(-.3,-10.75)*u,color,2.6*u,true)
			draw_arc(pos,12*u,0.28,4.48,32,color,2.6*u,true)
			draw_arc(pos+Vector2(4,-4)*u,8*u,0.53,4.15,24,color,2.8*u,true)
		_: label(pos,"?",int(d),color,true)

func hit(key: String, at: Vector2, dims: Vector2) -> void:
	zones[key] = Rect2(at-dims*0.5,dims)

func pill(key: String, at: Vector2, dims: Vector2, value: String, primary:=false, glyph:="", enabled:=true, px:=23) -> void:
	var bg := JADE if primary else PAPER
	var fg := PAPER if primary else INK
	if enabled:
		hit(key,at,dims)
		if key==held:
			at.y += 3
			bg = bg.darkened(0.1)
		elif key==focused:
			bg = bg.lightened(0.1)
			at.y -= 2
	else:
		bg = Color("c6d7ce")
		fg = Color("648381")
	box(at,dims,bg,int(dims.y*0.5),GOLD if primary and enabled else Color("f4f1dad4"),2,6)
	if glyph!="":
		var dx := 0.0
		if not value.is_empty(): dx = minf(dims.x*0.32,FONT.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5+7)
		icon(at-Vector2(dx,0),glyph,minf(dims.y*0.52,px*1.24),GOLD if primary and enabled else fg)
		if value.is_empty(): return
		at.x += px*0.76
	label(at,value,px,fg,true,FONT,dims.x-(px*2.2 if glyph!="" else 22))

func round_button(key: String, at: Vector2, glyph: String, d:=56.0, active:=false) -> void:
	pill(key,at,Vector2.ONE*d,"",active,glyph,true,int(d*0.42))

# The four suit paintings share an atlas. Rounded UVs keep corners clean at any scale.
func card(at: Vector2, id: int, w: float, angle:=0.0, marked:=false, badge:=0) -> void:
	draw_set_transform(offset+at*zoom,angle,Vector2.ONE*zoom)
	var h := w*1.56
	var side := floori(id/6.0)
	var hue: Color = HUES[side]
	var radius := w*0.105
	var dims := Vector2(w,h)
	box(Vector2.ZERO,dims+Vector2.ONE*(7 if marked else 0),GOLD if marked else PAPER,int(radius+2),Color.WHITE,2,9)
	var half := dims*0.5-Vector2.ONE*maxf(2,w*0.029)
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	var corners := [Vector2(1,1),Vector2(-1,1),Vector2(-1,-1),Vector2(1,-1)]
	for i in 4:
		for j in 10:
			var p: Vector2 = corners[i]*(half-Vector2.ONE*radius)+Vector2.RIGHT.rotated((i+j/9.0)*PI*0.5)*radius
			pts.append(p)
			var q := (p/half+Vector2.ONE)*0.5
			uv.append(Vector2((side+0.011+q.x*0.978)/4.0,0.044+q.y*0.904))
	draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,DECK)
	box(Vector2.ZERO,dims-Vector2.ONE*w*0.116,Color.TRANSPARENT,int(radius*0.64),Color("e8bd7299"),1)
	label(Vector2(-w*0.23,-h*0.335),str(id%6+1),int(w*0.345),hue,false,TITLE)
	icon(Vector2(w*0.245,-h*0.327),str(side),w*0.245,hue)
	if badge>0:
		draw_rect(Rect2(-dims*0.5+Vector2.ONE*6,dims-Vector2.ONE*12),Color("0639393d"))
		draw_circle(Vector2.ZERO,w*0.18,INK,true,-1,true)
		draw_circle(Vector2.ZERO,w*0.18,GOLD,false,2,true)
		label(Vector2.ZERO,str(badge),int(w*0.215),PAPER,true)
	canvas()

func rule_line(at: Vector2, w: float, color: Color) -> void:
	for i in [-1,1]:
		draw_line(at+Vector2(12*i,0),at+Vector2(w*i*0.5,0),color,1.5,true)
	star(at,7,color)
