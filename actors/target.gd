extends CharacterBody2D
const R=preload("res://data/rules.gd")
const Rig=preload("res://actors/rig.gd")
var rig=Rig.new()
var room
var id=""
var type=""
var hp=0.
var size_factor=1.
var n=0
var dir=-1
var state="idle"
var start=0
var pause_end=0
var hit_until=0
var state_age=0
var damage_done=false
var origin=Vector2.ZERO
var distance=0.
var duration=0
var power=0
var comedy=0
var prev=0
var due=0
var partner
var special=0
var role=0
var cue_at=0
var ground=0.
var hazard=""
var available=true
var jet=false
var human=true
var boss=false

func setup(world,i,desc):
	room=world
	id="target%d"%i
	type=desc[1]
	hp=R.TARGETS[type].hp
	size_factor=R.TARGETS[type].size
	position=Vector2(desc[0],260)
	ground=position.y
	add_child(rig)
	rig.scale=Vector2.ONE*size_factor
	rig.variant=i%2
	if room.green:rig.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	collision_layer=4
	collision_mask=1
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(21,48)*size_factor
	shape.position.y=-24*size_factor
	add_child(shape)
	due=randi_range(3000,7000)
	special=[77,80,78][i%3]
	sync()

func grabbable():
	return available and human and not boss and not jet and size_factor==1.0 and state in ["idle","wind","rest","flinch"] and abs(position.y-ground)<1

func stop_joke():
	if partner:
		partner.comedy=0
		partner.partner=null
		partner.due=n+randi_range(3000,7000)
		partner=null
	comedy=0
	due=n+randi_range(3000,7000)

func set_state(s):
	state=s
	start=n
	state_age=0

func caught():
	stop_joke()
	set_state("held")

func release():
	position.y=ground
	pause_end=n+300
	set_state("rest")

func launch(facing,length_idx,dmg,now):
	n=now
	dir=facing
	origin=position
	distance=R.HEIGHT*R.THROW[length_idx]*dir
	duration=R.ms(39+length_idx)
	power=dmg
	set_state("flight")
	room.mix.cue("air",1,1.2-length_idx*.2)

func die(material=""):
	if not available:return
	stop_joke()
	available=false
	hazard=material
	collision_layer=0
	set_state("fade")
	room.profile.claim(id,R.REWARD,0)
	var pos=position
	if material!="":
		pos.x=904 if origin.x<955 else 1004
		pos.y=258
		room.spark(position,"52efff" if material=="electric" else "fa954e",160)
	room.gold_flash(pos)
	room.mix.cue("puff",2)

func hit(value,from,attack):
	if not available or state in ["held","flight"]:return false
	stop_joke()
	var front=(from-position.x)*dir>=0
	hp-=value*(.85 if type=="tank" and front else 1.)
	var s="metal" if type=="tank" else ("kick" if attack in [3,5] else ("upper" if attack==4 else ("energy" if attack==6 else ("heavy" if attack in [2,12,13] else "light"))))
	room.mix.cue(s,1)
	room.spark(position-Vector2(0,29),"fff2a8",160)
	hit_until=n+34
	if hp<=.0001:die()
	elif type=="pad":
		set_state("flinch")
		pause_end=n+230
	return true

func play_joke(i,other=null,side=0):
	comedy=i
	prev=i
	start=n
	partner=other
	role=side
	rig.bubble=randi()%9
	cue_at=-1
	if other:
		dir=int(sign(other.position.x-position.x))
		if side==0:other.play_joke(63 if i==62 else i,self,1)

func roll(theme=0):
	var pool=[52,53,54,55,56,57,58,59,60,61]
	if special:pool.append(special)
	var dx=abs(room.hero.position.x-position.x)
	if room.on_screen(position.x) and dx>82:
		pool.append_array([70,71,74,75,76])
		for j in (4 if theme==1 else (2 if theme==2 else 1)):pool.append_array([72,73])
	var other=null
	for e in room.targets:
		if e!=self and e.available and e.state=="idle" and e.comedy==0 and abs(e.position.x-position.x)<74:
			other=e
			break
	if other:pool.append_array([62,65,66,67,68])
	pool=pool.filter(func(v):return v!=prev)
	var choice=pool.pick_random()
	play_joke(choice,other if choice in [62,65,66,67,68] else null)

func joke_tick():
	var elapsed=n-start
	var end=3200 if comedy in [62,63] else R.ms(comedy)
	if elapsed>=end:
		stop_joke()
		return
	var cues={52:"hum",53:"puff",54:"wood",55:"tap",56:"tap",57:"glass",58:"clack",60:"step",61:"air",64:"puff",65:"air",66:"wood",68:"knock",71:"puff",73:"wood",74:"puff",75:"step",79:"clack",80:"metal",81:"jet"}
	if cue_at<0 and comedy in cues:room.mix.cue(cues[comedy],5,1.24)
	if comedy==62 and cue_at<850 and elapsed>=850:room.mix.cue("shutter",3)
	if comedy in [62,63] and cue_at<2150+role*120 and elapsed>=2150+role*120:
		room.mix.syllable(1,200,true)
	if comedy in [77,78] and cue_at<900 and elapsed>=900:room.mix.cue("wood" if comedy==77 else "shield",4)
	if comedy==72:
		for q in [450,750]:
			if cue_at<q and elapsed>=q:room.mix.cue("knock",4)
	cue_at=elapsed

func tick(now):
	n=now
	state_age=n-start
	if state=="fade":
		visible=state_age<160
		rig.modulate.a=.7 if state_age<80 else .26
		return
	var hero=room.hero
	var dx=hero.position.x-position.x
	var dist=abs(dx)
	var conf=R.TARGETS[type]
	match state:
		"flight":
			var f=clampf(state_age/float(duration),0.,1.)
			position.x=clampf(origin.x+distance*f,18,room.end_x+53)
			position.y=lerpf(origin.y,ground,f)-sin(PI*f)*32
			if position.x<=18 or position.x>=room.end_x+53:f=1
			var zone=room.danger(position)
			if zone!="" and f>=.52:
				die(zone)
			elif f>=1:
				position.y=ground
				hp-=power
				room.mix.cue("fall",2)
				if hp<=0:die()
				else:
					set_state("down")
					pause_end=n+280
		"rest","flinch","down":
			if n>=pause_end:set_state("idle")
		"idle":
			if dist<74 and room.on_screen(position.x) and hero.alive():
				stop_joke()
				dir=1 if dx>0 else -1
				if dist<46 and abs(hero.position.y-ground)<47:
					set_state("wind")
					damage_done=false
					room.mix.cue("alert",0)
			elif comedy:joke_tick()
			elif n>=due and room.on_screen(position.x):roll()
		"wind":
			if not room.on_screen(position.x):
				set_state("idle")
			elif state_age>=conf.wind:
				if not damage_done:
					damage_done=true
					room.mix.cue("air")
					if dist<49 and dx*dir>=0 and abs(hero.position.y-ground)<43:
						hero.damage(conf.hit,type=="tank")
				if state_age>=conf.wind+120:
					pause_end=n+conf.rest
					set_state("rest")
			elif state_age<conf.wind*2/3:dir=1 if dx>0 else -1
	sync()

func sync():
	var m=0
	var e=n-start
	match state:
		"held":m=35
		"flight","down":m=42
		"wind":m=82 if damage_done else 83
		"flinch":m=26
		"idle":
			m=comedy
			if comedy==62 or comedy==63:
				if e>=2150:
					m=64
					e-=2150
				elif e>=1250:
					m=69
					e-=1250
	rig.visible=abs(position.x-room.camera-320)<440
	if not rig.visible:return
	rig.phase=1
	rig.role=role
	rig.flash=int(n<hit_until)
	rig.mood=3 if m==26 else 0
	rig.position.x=-dir*3 if n<hit_until else 0
	rig.scale.x=dir*size_factor*(-1 if m in [72,73] else 1)
	rig.pose(5 if type in ["tank","C"] else 4,0,m,e,n,dir)

