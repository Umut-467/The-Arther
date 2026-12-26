extends "res://actors/target.gd"
var dash_hits={}
var strike_id
var walked=-1
var height_lock=0
func arrive(y):
	n=room.n
	ground=y
	position.y=-35
	available=false
	strike_id={"A":82,"B":83,"C":84}[type]
	rig.village=type
	special={"A":77,"B":0,"C":78}[type]
	due=n+randi_range(2100,3700)
	set_state("drop")
	sync()

func hit(value,source,attack):
	if state=="drop":return false
	if type=="C" and state!="rest" and (source-position.x)*dir>=0 and attack!=84:
		room.mix.cue("block")
		room.spark(position+Vector2(dir*19,-21),"f2b65a",175)
		value*=.15
	var accepted=super.hit(value,source,attack)
	if accepted and available and type!="C":
		pause_end=n+225
		set_state("flinch")
	elif accepted and not available:room.mix.cue("falling",3)
	return accepted

func tick(now):
	if state in ["fade","flight","held","flinch","down","rest"]:
		super.tick(now)
		if state=="idle" and ground!=260 and abs(position.x-613)>100 and abs(position.x-1340)>100:
			ground=260
			position.y=260
		return
	n=now
	state_age=n-start
	if state=="drop":
		var f=clampf(state_age/500.,0,1)
		position.y=lerpf(-35.,float(ground),f*f)
		if f>=1:
			set_state("rest")
			available=true
			pause_end=n+330
			room.mix.cue("land",3)
		sync()
		return
	var h=room.hero
	var dx=h.position.x-position.x
	var dist=absf(dx)
	var conf=R.TARGETS[type]
	var visible_now=room.on_screen(position.x)
	var line=absf(ground-h.position.y)<44
	walked=-1
	if state=="idle":
		if dx!=0:dir=1 if dx>0 else -1
		if dist<285 and h.alive() and (dist<178 or type=="B" or room.n-due>0):
			if comedy:stop_joke()
			if type=="B" and ground<260 and not line:
				height_lock+=1
				if height_lock>=175 or dist<30:
					ground=260
					position.y=260
			if visible_now and dist<{"A":41,"B":255,"C":119}[type] and line:
				set_state("wind")
				damage_done=false
				dash_hits.clear()
				room.mix.cue("alert",2,1.,-8)
			elif dist>30 and ground==260:
				var goal=position.x+dir*(.72 if type=="C" else .96)
				if goal<918 or goal>991:
					position.x=goal
					walked=n
		elif comedy:joke_tick()
		elif n>=due and visible_now:roll(1)
	elif state=="wind":
		if not visible_now or not h.alive():
			set_state("idle")
		elif state_age<conf.wind*2/3:
			if dx!=0:dir=1 if dx>0 else -1
		elif state_age>=conf.wind:
			var elapsed=state_age-conf.wind
			if not damage_done:
				damage_done=true
				origin=position
				match type:
					"A":
						room.mix.cue("swing")
						if dist<50 and line and dx*dir>=0:
							h.damage(6)
							room.mix.cue("club")
					"B":
						room.green.stone(position+Vector2(19*dir,-26),dir)
						room.mix.cue("bolt",2,1.4)
					"C":room.mix.cue("dash")
			if type=="C":
				position.x=origin.x+dir*104*minf(1,elapsed/400.)
				for other in room.targets+[h]:
					if other==self or dash_hits.has(other):continue
					var d=other.position-position
					if d.x*dir< -7 or d.x*dir>29 or abs(d.y)>42:continue
					if other==h:h.damage(8,true)
					elif not other.hit(8,position.x,84):continue
					dash_hits[other]=1
				for x in room.crates:
					if abs(position.x-x)<23 and not room.profile.d.ledger.has("box%d"%x):room.smash(x)
				if room.danger(position)!="":die("electric");return
			if state_age>=R.ms(strike_id)-conf.rest:
				set_state("rest")
				pause_end=n+conf.rest
	sync()

func sync():
	rig.walk=walked
	rig.lower=state=="rest" and type=="C"
	rig.draw_back=clampf(state_age/float(R.TARGETS[type].wind),0,1) if state=="wind" and not damage_done else 0.
	super.sync()
