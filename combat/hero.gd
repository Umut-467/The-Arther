extends CharacterBody2D
const R=preload("res://data/rules.gd")
const Rig=preload("res://actors/rig.gd")
var room
var p
var mix
var rig=Rig.new()
var h:int
var hp:float
var n=0
var start=0
var move_id=0
var combo=0
var chain=0
var chain_end=0
var buffer=-1
var charge=-1
var marked={}
var contact=-1
var grip=null
var released=false
var held=0
var toss=-1
var requested=0
var fire_lock=0
var shot=-1
var shot_time=0
var last_shot=-5000
var display=-1
var mag=0
var reload_at=-1
var reload_step=0
var dir=1
var turned=-500
var hurt=-5000
var heavy=false
var protect=0
var revive=-1
var death=-1
var landing=-1000
var jet=-1
var jet_used=false
var idle=0
var joke=-1
var again=5000
var safe=Vector2.ZERO
var run_start=-1
var hit_pause=0
var splash_at=-1
var peak_y=260.
var rebound=104.
var spring=false
var coyote_end=-1
var jump_until=-1
var jump_start=-1000
var stop_at=-1000
var released_jump=false
var drop_body
var drop_until=0
var climb_target=-1.
var climb_at=0
var stagger=0.
var surge_until=-1
var was_running=false
const SURFACE=276.
static func rebound_height(fall):
	return clampf(R.HEIGHT*2.+maxf(fall-25.,0.)*.48,104.,215.)

func enter_water():
	interrupt()
	spring=false
	climb_target=-1.
	coyote_end=-1
	jump_until=-1
	hit_pause=0
	velocity=Vector2.ZERO
	run_start=-1
	rebound=rebound_height(SURFACE-peak_y)
	splash_at=n
	var kind=room.danger(position)
	damage(R.HAZARDS.get(kind,R.HAZARDS.liquid) if kind!="electric" else R.HAZARDS.liquid,false,true)
	mix.cue("splash",1)
	room.spark(Vector2(position.x,SURFACE),"79efff",345)
	if alive():protect=maxi(protect,n+660)
	elif death>=0:splash_at=-1

func paddle():
	var elapsed=n-splash_at
	if elapsed<345:
		position.y=lerpf(SURFACE+1.,SURFACE+13.,smoothstep(0.,100.,elapsed))+sin(elapsed*.04)*2
		velocity=Vector2.ZERO
		sync()
		return
	splash_at=-1
	peak_y=position.y
	spring=true
	heavy=false
	released_jump=true
	velocity.y=-sqrt(2.*R.GRAVITY*(rebound+position.y-SURFACE))-R.GRAVITY/120.
	mix.cue("jump",1,1.18)
	room.spark(position,"ceffff",230)
	sync()

func ground_jump(input):
	if drop_body and n>=drop_until:
		if is_instance_valid(drop_body):remove_collision_exception_with(drop_body)
		drop_body=null
	if is_on_floor() and velocity.y>=0:coyote_end=n+100
	if jump_until<n or n>coyote_end or not mobile():return
	jump_until=-1
	coyote_end=-1
	if input.down[0] and input.down[1] and is_on_floor() and position.y<252:
		for idx in get_slide_collision_count():
			var collision=get_slide_collision(idx)
			if collision.get_normal().y<-.7:
				drop_body=collision.get_collider()
				add_collision_exception_with(drop_body)
				drop_until=n+188
				velocity.y=95.
				return
	if room.green and room.green.course:
		var dest=room.green.course.ladder(position)
		if dest>0:
			climb_target=dest
			climb_at=n
			velocity=Vector2.ZERO
			return
	velocity.y=R.JUMP
	jump_start=n
	spring=false
	released_jump=not input.down[3]
	mix.cue("jump",1)
	mix.effort("jump")

var drop=0
var heal=-1000
var recent=[]
var candidate
var guard=0
var grip_hand=Node2D.new()
const WRAPS=preload("res://art/cast.svg")

func draw_grip():
	if not grip:return
	if h==0:
		grip_hand.draw_texture_rect_region(WRAPS,Rect2(-32,-32,64,64),Rect2(768,256,256,256))
	else:
		grip_hand.draw_rect(Rect2(-6,-4,11,9),Color("111429"))
		grip_hand.draw_rect(Rect2(-5,-3,9,7),Color(rig.skin))
		grip_hand.draw_rect(Rect2(-4,-3,7,2),Color(rig.light))
		grip_hand.draw_rect(Rect2(-6,-3,3,7),Color(rig.trim))

func setup(world):
	room=world
	p=room.profile
	mix=room.mix
	h=p.d.hero
	hp=p.stat(0)
	mag=p.stat(2) if h==1 else 0
	position=Vector2(118 if p.d.flag==0 else p.d.flag,259)
	safe=position
	collision_layer=2
	collision_mask=1
	floor_snap_length=3
	var shape=CollisionShape2D.new()
	shape.shape=RectangleShape2D.new()
	shape.shape.size=Vector2(20,47)
	shape.position.y=-23.5
	add_child(shape)
	add_child(rig)
	add_child(grip_hand)
	grip_hand.z_index=5
	grip_hand.draw.connect(draw_grip)
	p.select_weapon()
	sync()

func alive():
	return death<0 and revive<0

func cancel():
	charge=-1
	shot=-1
	move_id=0
	buffer=-1
	contact=-1
	combo=0
	joke=-1
	idle=n
	jet=-1
	display=-1
	mix.sustain("hum",false)
	mix.sustain("jet",false)

func interrupt():
	if grip:grip.release()
	grip=null
	toss=-1
	requested=0
	cancel()

func damage(amount,strong=false,terrain=false):
	if (n<protect and not terrain) or not alive() or p.d.immune:return
	interrupt()
	climb_target=-1.
	if not terrain and room.green:stagger=-dir*78.
	if h==0:mix.effort("hurt")
	hp=maxf(0,hp-amount*(1.-(p.stat(4)*.01 if h!=0 and not terrain else 0.)))
	if hp<=0:
		velocity=Vector2.ZERO
		if p.d.potion and p.consume(6):
			revive=n
			protect=n+1500
			mix.cue("glass",1)
			room.spark(position,"59fbea",300)
		else:
			death=n
			p.d.dead=true
			p.save()
			mix.cue("fall",1)
			mix.song("lose")
		return
	hurt=n
	heavy=strong
	protect=n+650
	mix.cue("heavy" if heavy else "light",1)
	room.spark(position-Vector2(0,29),"ff8056",170)

func use_heart():
	if alive() and hp<p.stat(0) and p.d.heart and p.consume(5):
		hp=minf(p.stat(0),hp+p.stat(0)/3.0)
		heal=n
		mix.cue("ready",1,1.3)
		room.spark(position-Vector2(0,20),"ff5261",400)

func attack_ready():
	return n-hurt>=(480 if heavy else 180) and not grip and toss<0 and shot<0 and not move_id

func mobile():
	if room.green and move_id in [1,2,3,5] and n-hurt>180:return true
	if n-hurt<(480 if heavy else 120) or grip or toss>=0:return false
	if move_id:
		var row=R.moves[str(move_id)]
		return n-start>=row[1]-row[4]/2
	return true

func choose(duration:int):
	if h==0:
		if duration>=1200:return 6
		if duration>=250:return 1
		if not is_on_floor():return 5
	if h==2 and duration>=550:return 13
	return R.COMBO[h][combo%R.COMBO[h].size()]

func begin(duration,stamp):
	move_id=choose(duration)
	if move_id in [5,6,13] or h==0 and duration>=250:combo=0
	else:combo=(combo+1)%R.COMBO[h].size()
	start=stamp
	marked.clear()
	display=-1
	shot=-1
	buffer=-1
	mix.cue("air",1,1.2 if move_id in [1,2,7,8] else .82)
	if move_id==6:mix.cue("cell",1)
	if h==0:mix.effort("power" if move_id==6 else ("kick" if move_id in [3,5] else "punch"))
	recent.append(move_id)
	if recent.size()>6:recent.pop_front()

func melee_tick():
	if not move_id:return
	var row=R.moves[str(move_id)]
	var t=n-start
	if t>=row[1]:
		var end=start+int(row[1])
		chain_end=end+300
		move_id=0
		if buffer>=0:begin(buffer,end)
	elif t>=row[2] and t<row[2]+row[3]:
		var dealt=room.strike(p.stat(R.ATTRIBUTE[move_id]),marked,move_id)
		if dealt:
			if move_id in [4,6]:room.impact(dir,move_id==6)
			hit_pause=n+([0,33,33,50,50,50,50][move_id] if move_id<=6 else 33)
			if n>chain_end and chain_end>0:chain=0
			chain+=1
			p.d.run[3]=maxi(p.d.run[3],chain)
			chain_end=start+int(row[1])+300

func aim():
	if n<fire_lock or not attack_ready() or charge>=0:return
	var w=p.d.weapon
	if w<0 or (w==5 and reload_at>=0):return
	shot=w
	shot_time=n
	fire_lock=n+R.ms(R.SHOT[w])
	contact=-1
	joke=-1
	idle=n

func shoot_tick():
	if shot<0:return
	var row=R.moves[str(R.SHOT[shot])]
	if n-shot_time<row[2]:return
	var w=shot
	shot=-1
	if w==5:
		mag-=1
		if mag<=0:
			reload_at=n
			reload_step=0
			mix.cue("clack",1)
	elif not p.consume(w):return
	room.projectile(w,position+Vector2(28*dir if w<2 else 18*dir,-21 if w>=2 else -27),dir)
	mix.cue(["star","knife","pistol","rifle","rocket","cell"][w],1,[1.,1.45,1.,1.,1.,1.2][w])
	last_shot=n
	display=w

func reload_tick():
	if reload_at<0:return
	var dt=n-reload_at
	if dt>=600 and reload_step==0:
		reload_step=1
		mix.cue("cell",1)
	if dt>=1350 and reload_step==1:
		reload_step=2
		mix.cue("ready",1)
	if dt>=1500:
		reload_at=-1
		mag=p.stat(2)

func grab_tick(xdir,touch):
	if grip:
		if toss>=0:
			if n-toss>=120:
				grip.launch(dir,p.options.range,p.stat(3 if h==1 else 1),n)
				grip=null
			return
		if n-held>=2000:
			grip.release()
			grip=null
			contact=-1
			return
		if requested and n-held>=140:
			dir=requested
			toss=n
			mix.cue("air",1)
		grip.dir=-dir
		grip.position=Vector2(clampf(position.x+dir*32,18,room.end_x+52),position.y-minf(8,(n-held)*.06))
		return
	if toss>=0:
		if n-toss>=280:toss=-1
		return
	if not touch or not touch.grabbable() or not xdir or not is_on_floor() or charge>=0 or not attack_ready() or n<fire_lock:
		contact=-1
		candidate=null
		return
	if candidate!=touch or contact<0:
		contact=n
		candidate=touch
	if n-contact>=350:
		grip=touch
		grip.caught()
		mix.cue("wood",1,1.4)
		held=n
		released=false
		requested=0
		display=-1
		contact=-1

func input_edges(input):
	for e in input.edges:
		again=5000
		idle=n
		joke=-1
		if grip:
			if e[0]<2:
				if not e[1]:released=true
				elif released and not requested:requested=e[0]*2-1
			continue
		match e[0]:
			2:
				if e[1]:
					if attack_ready() or (move_id and n-start>=R.ms(move_id)-120):
						charge=n
						display=-1
				elif charge>=0:
					var duration=n-charge
					charge=-1
					mix.sustain("hum",false)
					if move_id and n-start>=R.ms(move_id)-120:buffer=duration
					elif attack_ready():begin(duration,n)
			3:
				if e[1] and room.green:jump_until=n+133
				elif e[1] and mobile() and is_on_floor():
					velocity.y=R.JUMP
					mix.cue("jump",1)
				elif not e[1]:
					jet=-1
					released_jump=true
			4:
				if e[1]:aim()

func tick(now,dt,input):
	n=now
	if death>=0:
		sync()
		return
	if revive>=0:
		var age=n-revive
		hp=p.stat(0)*clampf((age-300)/1200.,0,1)
		if age>=300 and age-dt<300:mix.cue("ready",1)
		if age>=1500:revive=-1
		elif age<750:
			sync()
			return
	if splash_at>=0:
		paddle()
		return
	if climb_target>=0:
		velocity=Vector2(0,-123)
		move_and_slide()
		if position.y<=climb_target-2 or n-climb_at>1200:
			climb_target=-1.
			velocity=Vector2.ZERO
		sync()
		return
	reload_tick()
	if n-last_shot>=1000:display=-1
	if not move_id and n>chain_end:
		combo=0
		chain=0
	melee_tick()
	input_edges(input)
	if room.green:ground_jump(input)
	if input.down[4] and p.d.weapon in [3,5]:aim()
	shoot_tick()
	var x=int(input.down[1])-int(input.down[0])
	if not mobile():x=0
	if not x and was_running and is_on_floor():
		stop_at=n
		mix.cue("skid",3)
	was_running=x!=0
	if x and move_id==0:
		if x!=dir:
			turned=n
			mix.cue("skid",4,1.18)
		dir=x
	var floor_before=is_on_floor()
	if heavy and not floor_before and n-hurt>=280 and n-hurt<480:hurt=n-279
	var blocker=room.nearest(x)
	grab_tick(x,blocker)
	var desired=x*R.RUN*(.55 if room.green and move_id and move_id!=5 else 1.)
	if blocker or grip or toss>=0:velocity.x=0
	elif room.green and not floor_before:velocity.x=move_toward(velocity.x,desired,25.)
	else:velocity.x=desired
	if not blocker:velocity.x+=stagger
	stagger=move_toward(stagger,0.,11.)
	if room.green and not spring and released_jump and n-jump_start>100 and velocity.y< -160 and n-jump_start<350:velocity.y=-160
	if floor_before:
		jet_used=false
		jet=-1
	if h==3 and not floor_before and input.down[3] and not jet_used and mobile():
		jet=n
		jet_used=true
		guard=0
		marked.clear()
	if jet>=0:
		if n-jet>=1500 or not input.down[3]:jet=-1
		else:
			velocity.y=move_toward(velocity.y,-24,10 if velocity.y< -24 else 28)
			if position.y<88:velocity.y=maxf(0,velocity.y)
			room.strike(p.stat(3),marked,191)
	mix.sustain("jet",jet>=0)
	if jet<0:velocity.y+=R.GRAVITY/60.
	move_and_slide()
	position.x=clampf(position.x,18,room.end_x+52)
	if is_on_floor():
		peak_y=position.y
		spring=false
		if not floor_before:
			landing=n
			mix.cue("step",4)
		if position.y>=258 and (position.x<896 or position.x>1013):safe=position
		if abs(velocity.x)>5:
			if run_start<0:run_start=n
			if (n-run_start)%200<dt:mix.cue("step",4,1.3 if position.y<251 else .89)
		else:run_start=-1
	else:
		run_start=-1
		peak_y=minf(peak_y,position.y)
	if room.green and position.y>=SURFACE and velocity.y>0 and not is_on_floor() and alive():
		enter_water()
		sync()
		return
	if position.y>346 and not room.green:
		position=safe
		velocity=Vector2.ZERO
		damage(R.HAZARDS.void,true,true)
	if charge>=0 and h in [0,2]:
		var age=n-charge
		mix.sustain("hum",h==0 and age>=250)
		if age-dt<1200 and age>=1200 and h==0:mix.cue("ready",1)
		if age-dt<400 and age>=400 and h==2:mix.cue("wood",1)
	if input.down.has(true) or not is_on_floor() or move_id or grip or n-hurt<480:
		joke=-1
		idle=n
	elif joke<0 and n-idle>=again:
		joke=n
		mix.cue(["wood","clack","puff","jet"][h],3)
	elif joke>=0 and n-joke>=R.ms(44+h):
		joke=-1
		idle=n
		again=randi_range(8000,12000)
	sync()

func sync():
	grip_hand.visible=grip!=null
	if grip:
		grip_hand.scale.x=dir
		grip_hand.position=grip.position-position+Vector2(-8*dir,-15)
		grip_hand.queue_redraw()
	if n<hit_pause and alive() and n-hurt>=480:return
	var m=0
	var age=0
	rig.walk=n-run_start if run_start>=0 else -1
	rig.turn=clampf(1.-(n-turned)/145.,0,1)
	rig.air=0 if is_on_floor() else (1 if velocity.y<-40 else (3 if h==0 and velocity.y<=30 else 2))
	rig.mood=3 if n-hurt<280 else (2 if hp<=p.stat(0)*.2 else int(hp<=p.stat(0)*.5))
	rig.gun=display
	rig.shot_age=n-last_shot
	if death>=0:
		m=185
		age=n-death
	elif revive>=0 and n-revive<750:
		m=185 if n-revive<300 else 183
		age=n-revive if m==185 else n-revive-300
	elif splash_at>=0:
		m=201
		age=n-splash_at
	elif climb_target>=0:
		m=202
		age=n-climb_at
	elif n-hurt<(480 if heavy else 180):
		m=27 if heavy and n-hurt>=100 else 26
		age=n-hurt
	elif toss>=0:
		m=37 if n-toss<120 else 38
		age=n-toss if m==37 else n-toss-120
	elif grip:
		m=34 if n-held<140 else 36
		age=n-held
	elif move_id:
		m=move_id
		var row=R.moves[str(m)]
		age=n-start
		rig.phase=0 if age<row[2] else (1 if age<row[2]+row[3] else 2)
	elif shot in [0,1] or (display in [0,1] and n-shot_time<R.ms(16+display)):
		m=16+(shot if shot>=0 else display)
		age=n-shot_time
		rig.gun=shot
	elif charge>=0 and h in [0,2] and n-charge>=(100 if h==0 else 250):
		m=188 if h==0 else 190
		age=n-charge
	elif jet>=0:m=191
	elif joke>=0:
		m=44+h
		age=n-joke
	elif n-jump_start<67:
		m=203
		age=n-jump_start
	elif n-stop_at<120 and is_on_floor() and run_start<0:
		m=204
		age=n-stop_at
	elif n-landing<100:
		m=25
		age=n-landing
	elif n-last_shot<1000:rig.phase=int(n-last_shot<75)
	rig.scale.x=dir
	rig.modulate.a=.65 if n<protect and n/80%2==0 else 1.
	rig.pose(h,p.d.skins[h],m,age,n,dir)

