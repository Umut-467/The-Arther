extends "res://ui/paint.gd"
var move=0
var elapsed=0
var state=""
var dead=false
var glow=false
var wave=-1.
func pose(id,t,s,d=false,flash=false,dist=-1):
	move=id
	elapsed=t
	state=s
	dead=d
	glow=flash
	wave=dist
	queue_redraw()

func timber_plate(x,y,w,h):
	plate(x,y,w,h,"7b3f23","221a29",6)
	rect(x+5,y+4,w-10,h-11,"bf7435")
	for j in range(8,w-6,11):
		rect(x+j,y+4,2,h-10,"804223")
		rect(x+j+2,y+5,1,h-15,"e6a454")
	rect(x+5,y+3,w-10,3,"ffd479")
	for k in [6,w-7]:
		disc(x+k,y+h-8,3,DEEP)
		disc(x+k,y+h-9,1.7,"d5b584")
func gear(x,y):
	for j in 8:
		var v=Vector2.from_angle(j*PI/4+(elapsed*.004 if not dead else 0.))
		stroke(x,y,x+v.x*13,y+v.y*13,"302635",6)
	disc(x,y,10,"a89b8a")
	disc(x,y,7,"423746")
	disc(x,y,4,GOLD)
func piston(a,b):
	for k in [[19,"251e2c"],[13,"656080"],[5,"cdc7bd"]]:
		draw_line(a,b,Color(k[1]),k[0])
	gear(a.x,a.y)
func _draw():
	var t=elapsed
	var wind=800 if move==111 else 1100
	var charging=state=="wind" and t<wind
	var smash=state=="wind" and not charging
	var f=clampf(t/float(wind),0.,1.)
	var sink=clampf(t/980.,0.,1.)*39 if dead else (14. if smash and move==112 else 0.)
	var y=-87+sink+sin(t*.005)*2
	draw_set_transform(Vector2.ZERO,0,Vector2(1,.14))
	disc(0,0,63,"24193170")
	if charging:
		var x=0 if move==111 else 47
		var radius=106 if move==111 else 40
		disc(x,0,radius,"ff432359")
		draw_arc(Vector2(x,0),radius*f,0,TAU,40,Color("ffe382"),4)
	draw_set_transform(Vector2.ZERO)
	for d in [-1,1]:
		var step=sin(t*.016)*d if state=="approach" else 0.
		var lift=36*f if move==111 and charging and d==1 else maxf(0.,step*12)
		var foot=Vector2(d*21+step*7,-9-lift)
		piston(Vector2(d*17,y+31),foot)
		gear(d*21,-33-lift*.65+sink*.42)
		timber_plate(foot.x-18,foot.y-10,40,19)
	timber_plate(-37,y-14,74,49)
	for j in 4:rect(-29+j*15,y+4,12,4,"76391a")
	for d in [-1,1]:
		plate(d*26-5,y-11,10,44,"56536a","282132",2)
		for line in 4:rect(d*26-3,y-6+10*line,6,3,"c9bfa9")
	plate(-20,y-10,40,37,"464057","231e29",5)
	gear(0,y+8)
	disc(0,y+8,8,"342533")
	var heat="55313c" if dead else ("ff5527" if charging else "42e3ea")
	disc(0,y+8,6,heat)
	if not dead:disc(-1,y+6,3,"fffae0")
	for d in [-1,1]:
		for i in 3:rect(d*14-2,y+1+6*i,4,3,heat)
	timber_plate(-23,y-47,58,38)
	plate(-15,y-36,47,15,"2b1f29","452124")
	for x in [-6,17]:
		rect(x,y-33,10,8,"3b333d" if dead or state=="dormant" else ("ff4731" if charging else "ffbe31"))
		if not dead and state!="dormant":rect(x+3,y-32,4,5,TEXT)
	for j in 6:
		rect(-21+j*9,y-48,10,5+j%3*3,"426230")
		rect(-21+j*9,y-50,10,4,"9ec943")
	for d in [-1,1]:
		var hand=Vector2(d*54+10,y+47)
		if move==112 and state=="wind":
			hand=Vector2(d*42+10,-149) if charging and f>.76 else hand.lerp(Vector2(d*42+10,-149),minf(f*1.32,1.))
			if smash:hand=Vector2(50+d*17,-19)
		var shoulder=Vector2(d*34,y)
		var elbow=shoulder.lerp(hand,.51)+Vector2(d*12,4)
		piston(shoulder,elbow)
		piston(elbow,hand)
		var base=hand.lerp(elbow,.3)
		stroke(base.x-10,base.y,base.x+10,base.y,"272338",8)
		stroke(base.x-9,base.y-1,base.x+9,base.y-1,"afa396",4)
		timber_plate(hand.x-18,hand.y-16,37,33)
		for i in 3:rect(hand.x-14+i*10,hand.y+2,8,9,"633421")
	if wave>=0:
		for j in 4:rect(wave-j*6,-23+j*4,5,23-j*4,"ff9a35" if j%2 else "fff6b9")
	if glow:disc(3,y+7,20,"fffbd9c0")
