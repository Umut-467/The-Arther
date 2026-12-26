extends "res://actors/target.gd"
var attack=111
var wave=-1.
var fired=false
var model=preload("res://actors/oak.gd").new()
func init_oak():
	boss=true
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
		available=false
		wave=-1
		room.profile.claim("guardian",0,3)
		room.mix.cue("collapse",1)
	return true

func tick(now):
	n=now
	state_age=n-start
	var h=room.hero
	var dx=h.position.x-position.x
	if state=="approach":
		dir=1 if dx>0 else -1
		if abs(dx)>84:position.x+=dir*1.23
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
				if abs(dx)<106 and h.is_on_floor():h.damage(12,true)
				room.mix.cue("stomp",1)
			else:
				wave=position.x+dir*52
				if dx*dir>=0 and abs(dx)<84 and h.position.y>200:h.damage(15,true)
				room.mix.cue("slam",1)
			room.spark(position+Vector2(dir*38,-3),"fbc984",380)
		if state_age>=R.ms(attack):
			attack=223-attack
			set_state("approach")
			pause_end=n+340
	if wave>=0:
		wave+=dir*3.8
		if abs(wave-h.position.x)<16 and h.position.y>239:h.damage(15,true)
		if abs(wave-position.x)>218 or not room.on_screen(wave):wave=-1
	model.scale.x=dir
	model.pose(attack,state_age,state,not available,n<hit_until,wave if wave<0 else abs(wave-position.x))
