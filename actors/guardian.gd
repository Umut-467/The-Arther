extends "res://actors/target.gd"
var attack=111
var side=-1
var canopy=-1
var aim_at=0.
var high_since=-1
func contain(h):
	var gate=room.green.GATE
	position.x=clampf(position.x,gate+104,gate+443)
	var dx=h.position.x-position.x
	if h.position.y<=119:
		if absf(dx)>3:side=signf(dx)
	elif absf(dx)<47:
		h.position.x=position.x+side*47
		h.velocity.x=0
	else:side=signf(dx)
func high_attack(h):
	if h.position.y>185:high_since=-1
	elif high_since<0:high_since=n
	if high_since>=0 and n-high_since>1500 and canopy<0:
		canopy=n
		aim_at=h.position.x
		room.mix.cue("alert",1)
	if canopy>=0 and n-canopy>780:
		if absf(h.position.x-aim_at)<29 and h.position.y<=190:h.damage(10,true)
		room.spark(Vector2(aim_at,120),"ff9832",260)
		room.mix.cue("slam",1)
		high_since=n
		canopy=-1
	if canopy>=0 or n-high_since<60:queue_redraw()
func _draw():
	if canopy<0 or not available:return
	var x=aim_at-position.x
	var k=clampf((n-canopy)/780.,0.,1.)
	draw_rect(Rect2(x-26,-231,52,168),Color(1,.22,.06,.08+.14*k))
	for d in [1,-1]:
		draw_line(Vector2(x+d*25,-208),Vector2(x+d*25,-70),Color("ffd365"),2)
	draw_circle(Vector2(x,-238+160*k),11,Color("e45821"))
	draw_circle(Vector2(x,-238+160*k),6,Color("fff280"))

var wave=-1.
var fired=false
var model=preload("res://actors/oak.gd").new()
func init_oak():
	boss=true
	get_child(1).shape.size=Vector2(78,140)
	get_child(1).position.y=-70
	human=false
	rig.hide()
	add_child(model)
	model.position.y=0
	model.scale.x=-1
	set_state("dormant")

func begin():
	n=room.n
	set_state("approach")
	pause_end=n+460
	room.mix.cue("readygate",2,1,-7)

func hit(amount,source,move):
	if not available or state=="dormant":return false
	hp=maxf(0,hp-amount)
	hit_until=n+34
	room.spark(position-Vector2(0,36),"ffdb8e",165)
	room.mix.cue("wood",2)
	if hp<=0:
		set_state("kneel")
		canopy=-1
		queue_redraw()
		available=false
		wave=-1
		room.profile.claim("guardian",0,3)
		room.mix.cue("collapse",1)
	return true

func tick(now):
	n=now
	state_age=n-start
	var h=room.hero
	if available and state!="dormant":
		contain(h)
		high_attack(h)
	var dx=h.position.x-position.x
	if state=="approach":
		dir=1 if dx>0 else -1
		if abs(dx)>84:position.x=clampf(position.x+dir*1.23,room.green.GATE+104,room.green.GATE+443)
		elif n>=pause_end:
			set_state("wind")
			fired=false
			room.mix.cue("rise")
	elif state=="wind":
		var wind=R.moves[str(attack)][2]
		if state_age<wind*.66:dir=1 if dx>0 else -1
		if not fired and state_age>=wind:
			fired=true
			if attack==111:
				if abs(dx)<106 and h.position.y>232 and h.is_on_floor():h.damage(12,true)
				room.mix.cue("stomp",1)
			else:
				wave=position.x+dir*52
				if dx*dir>=0 and abs(dx)<84 and h.position.y>200:h.damage(15,true)
				room.mix.cue("slam",1)
			room.spark(position+Vector2(dir*38,-3),"fbc984",380)
		if state_age>=R.ms(attack):
			attack=223-attack
			set_state("approach")
			pause_end=n+510
	if wave>=0:
		wave+=dir*3.8
		if abs(wave-h.position.x)<16 and h.position.y>239:h.damage(15,true)
		if abs(wave-position.x)>218 or not room.on_screen(wave):wave=-1
	model.scale.x=dir
	model.pose(attack,state_age,state,not available,n<hit_until,wave if wave<0 else abs(wave-position.x))
