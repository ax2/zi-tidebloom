extends SceneTree
## Run in Movie Maker at 20 FPS, 1280x800. Daily hand depends on local date.
var b
var n=0
var seq=[]
func _initialize():
	b=load("res://main.tscn").instantiate()
	b.testing=true
	root.add_child(b)
	b.audio.enabled=false
	seed(1729)
func _process(_dt):
	n+=1
	if n%20: return false
	var t=int(n/20)
	var actions={4:"free",8:"card0",10:"card1",12:"card2",15:"breakdown",19:"close",21:"play",25:"hint",29:"play",44:"home",47:"daily",50:"hint",54:"play",57:"home"}
	if actions.has(t): b.activate(actions[t])
	if t==31 and b.panel=="": seq=b.game.suggestion()
	if t>=32 and t<=34 and seq: b.activate("card"+str(seq[t-32]))
	if t==36 and seq:b.activate("play")
	if t==40 and b.panel=="gift":b.activate("gift"+str(b.game.r.offers[0]))
	return t>=60

