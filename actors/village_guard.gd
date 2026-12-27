extends "res://actors/target.gd"
var dash_hits={}
var strike_id
var rank=0
var patrol_x=0.
var taunt=0
var acted=false
var walked=-1
var last_jump=-1200
var last_dodge=-5000
var cooldown=3000
var observed=-5000
var scan_at=0
var start_pos=Vector2.ZERO
var goal_pos=Vector2.ZERO
func travel(mode,destination):
	if mode=="hop" and not room.green.permit(self):
		scan_at=n+92+rank*11
		return
	stop_joke()
	set_state(mode)
	start_pos=position
	goal_pos=destination
	if mode=="roll":
		last_dodge=n
		cooldown=randi_range(3000,5000)
		room.mix.cue("air",3)
	else:last_jump=n

func evade():
	if type not in ["A","B"] or n-last_dodge<cooldown or state!="idle":return false
	var x=position.x+dir*78
	if x<room.green.left_edge+19 or x>room.green.limit-1 or (x>915 and x<993):return false
	if not room.green.has_floor(x,ground):return false
	travel("roll",Vector2(x,ground))
	return true

func pursue(h):
	if n<scan_at or n-last_jump<760 or not h.is_on_floor():return false
	var y=round(h.position.y)
	if abs(y-ground)<30:return false
	scan_at=n+110
	var left=room.green.left_edge+19
	var right=room.green.limit-1
	var x=clampf(h.position.x-dir*29,left,right)
	if not room.green.has_floor(x,y):x=h.position.x
	if not room.green.has_floor(x,y):return false
	if ground-y<=83 and abs(x-position.x)<=147:
		travel("hop",Vector2(x,y))
		return true
	if ground-y<=83:
		var near=move_toward(position.x,x,1.)
		if room.green.has_floor(near,ground):
			position.x=near
			walked=n
			sync()
			return true
		return false
	# Choose a step with a reachable ascent and a landing inside this arena.
	var cost=INF
	var goal=Vector2.ZERO
	for box in room.green.steps(position.x):
		if box[1]>=ground or ground-box[1]>83 or box[1]<=y:continue
		var a=maxf(box[0]+6,left)
		var b=minf(box[0]+box[2]-6,right)
		if a>b:continue
		var step=clampf(x,a,b)
		var approach=absf(step-position.x)
		var remaining=absf(x-step)
		if remaining>147 or box[1]-y>83:continue
		var score=approach+remaining
		if score<cost:
			cost=score
			goal=Vector2(step,box[1])
	if cost==INF:return false
	if abs(goal.x-position.x)>147:
		# Walk towards the jump point even when the player is directly overhead.
		dir=sign(goal.x-position.x)
		var ahead=position.x+dir*.96
		if room.green.has_floor(ahead,ground):
			position.x=ahead
			walked=n
			scan_at=n
			sync()
			return true
		return false
	travel("hop",goal)
	return true

func arrive(y,group=0,slot=0):
	n=room.n
	ground=y
	rank=slot
	patrol_x=position.x
	taunt=[71,72,62,74,73,70,75,76][group%8] if not slot else 0
	var falling=slot==2 and group>=4 and group%3==2
	position.y=-35 if falling else y
	available=not falling
	if type=="C" and group==room.green.waves.size()-1:
		size_factor=1.61
		hp=54.
		rig.scale=Vector2.ONE*size_factor
		get_child(1).shape.size=Vector2(22,49)*size_factor
		get_child(1).position.y=-24.5*size_factor
	strike_id={"A":82,"B":83,"C":84}[type]
	rig.village=type
	special={"A":77,"B":0,"C":78}[type]
	due=n+70
	set_state("drop" if falling else "idle")
	sync()

func hit(value,source,attack):
	if state in ["drop","roll"]:return false
	room.green.alerted=true
	if type=="C" and state!="rest" and (source-position.x)*dir>=0 and attack!=84:
		room.mix.cue("block")
		room.spark(position+Vector2(dir*19,-21),"f2b65a",175)
		value*=.15
	var accepted=super.hit(value,source,attack)
	if accepted and available and type!="C":
		var sign_x=signf(position.x-source)
		var knock=sign_x*(38 if attack==6 else (14 if attack==4 else 5))
		if room.green.has_floor(position.x+knock,ground):position.x+=knock
		position.y=ground
		pause_end=n+225
		set_state("flinch")
	elif accepted and not available:room.mix.cue("falling",3)
	return accepted

func tick(now):
	if state in ["fade","flight","held","flinch","down","rest"]:
		super.tick(now)
		if state=="idle" and ground!=260 and not room.green.has_floor(position.x,ground):
			ground=260
			position.y=260
		return
	n=now
	state_age=n-start
	if state in ["roll","hop"]:
		var rolling=state=="roll"
		var t=clampf(state_age/(380. if rolling else 520.),0,1)
		position=start_pos.lerp(goal_pos,t)
		position.y-=sin(t*PI)*(11 if rolling else 50)
		if rolling:
			rig.rotation=dir*TAU*t
			rig.position=Vector2(-dir*sin(TAU*t)*19,19*(cos(TAU*t)-1))
		if t>=1:
			rig.rotation=0
			rig.position=Vector2.ZERO
			ground=goal_pos.y
			set_state("idle")
		sync()
		return
	if state=="drop":
		if state_age<360:return
		if absf(position.x-room.hero.position.x)<45:
			position.x=clampf(position.x+(-6 if room.hero.position.x>=position.x else 6),patrol_x-110,patrol_x+95)
			ground=260
		var f=clampf((state_age-360)/500.,0,1)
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
	var line=absf(ground-h.position.y)<(29 if h.is_on_floor() else 44)
	walked=-1
	if state=="idle":
		if dx!=0:dir=1 if dx>0 else -1
		if room.green.left_edge<0:
			if not acted and taunt and visible_now and n>=due:
				acted=true
				var other=room.targets[1] if taunt==62 and room.targets.size()>1 and room.targets[1].available else null
				play_joke(taunt if taunt!=62 or other else 74,other)
			if comedy:joke_tick()
			else:
				var x=move_toward(position.x,patrol_x+sin(n*.0024+rank)*29,.7)
				if room.green.has_floor(x,ground):
					dir=1 if x>=position.x else -1
					position.x=x
					walked=n
			sync()
			return
		if dist<580 and h.alive():
			if comedy and dist>110 and n-start<(3200 if comedy in [62,63] else R.ms(comedy)):
				joke_tick()
				sync()
				return
			if comedy:stop_joke()
			if pursue(h):return
			if type!="C" and dist<45 and h.move_id in [1,2,7,8,10,11,14,15] and h.start!=observed and h.n-h.start>=50:
				observed=h.start
				if randf()<[.10,.2,.25][room.stage_no-1] and evade():return
			if type=="B" and dist<116 and n-last_jump>1200 and ground==260:
				var retreat=position.x-dir*.85
				if retreat>room.green.left_edge+30 and retreat<room.green.limit-10 and room.green.has_floor(retreat,ground):
					position.x=retreat
					walked=n
					sync()
					return
			if visible_now and dist<{"A":41,"B":255,"C":119}[type] and line:
				set_state("wind")
				damage_done=false
				dash_hits.clear()
				room.mix.cue("alert",2,1.,-8)
			elif dist>30:
				var goal=position.x+dir*(.72 if type=="C" else .96)
				if ground<260 and not room.green.has_floor(goal,ground):
					if n-last_jump>760 and room.green.has_floor(goal+dir*24,260):travel("hop",Vector2(goal+dir*24,260))
				elif ground>=259 and goal>909 and goal<1011:
					if n-last_jump>760:travel("hop",Vector2(1021 if dir>0 else 899,260))
				else:
					position.x=goal
					walked=n
		elif comedy:joke_tick()
		elif n>=due and visible_now:roll(1)
	elif state=="wind":
		if not visible_now or not h.alive():
			set_state("idle")
		elif not line and state_age>=100 and state_age<conf.wind*.55 and h.is_on_floor() and pursue(h):
			return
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
	if state=="roll":rig.position.x=-sin(rig.rotation)*19
