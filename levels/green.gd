extends "res://ui/paint.gd"
const Guard=preload("res://actors/village_guard.gd")
const Oak=preload("res://actors/guardian.gd")
const WAVES=[
	["A","AA","AAB","AA","AAAB","AA","AAB","ABB"],
	["AB","AAB","CAAB","AA","CAB","CABB","AAB","AB","CAA"],
	["CAA","BB","CAB","CBAA","CB","CBAB","CAB","ABB","AC","CBA","CAB"]]
var MARKS=[275,622,1080,1470]
var GATE=3040
var course
var jumper
var alerted=false
func permit(a):
	if is_instance_valid(jumper) and jumper.available and jumper.state=="hop":return false
	jumper=a
	return true
func steps(x):
	return course.steps(x) if course else room.grounds
var room
var level
var waves
var next=0
var runner
var roof_loot=[[334,146,20],[374,146,20],[414,146,20],[464,144,65],[1512,144,70],[1888,150,40]]
var secret=false
var stones=[]
var last_draw=-1
var boss
var last_bird=0
var limit=0
var left_edge=-1
var arrow_until=0


func setup(r):
	room=r
	level=r.stage_no
	waves=WAVES[level-1]
	course=preload("res://levels/course.gd").new()
	r.add_child(course)
	course.setup(self)
	if r.profile.d.flag==3040:r.profile.d.flag=2840
	r.checkpoint=[1600,1320,1710][level-1]
	r.grounds[1][2]=3000-990
	r.grounds[3]=[1220,212,176,12]
	r.crates[1510]=200
	r.pickups=[[350,5],[855,6],[1570,7]]
	if level>1:r.pickups.append_array([[2130,6],[2380,7]])
	if level==3:r.pickups.append_array([[2840,7],[3170,7],[3550,6]])
	# A low step, an awning and two distinct landing heights per route.
	r.grounds.append_array([[225,218,85,12],[311,159,174,12],[755,170,92,12],
		[1070,221,74,12],[1424,162,160,12],[1700,222,80,12],[1820,166,134,12]])
	if level==2:
		r.grounds.append([290,185,50,12])
		for box in r.grounds:
			if box[0]==311:box[1]=142
		roof_loot=roof_loot.duplicate(true)
		for item in roof_loot:
			if item[0]<500:item[1]-=17
	if level>=2:
		r.grounds.append_array([[1980,128,105,12],[2085,184,130,12],[2320,211,86,12]])
	if level==3:r.grounds.append_array([[2580,203,125,12],[2710,149,128,12]])
	# Ground-level stream and short mandatory crossing.
	r.grounds[0][2]=910
	r.grounds[1][0]=1010
	r.grounds[1][2]-=20
	r.grounds.append([952,236,28,12])
	runner=AnimatableBody2D.new()
	r.create_body(runner,[858,184,67,10])
	runner.get_child(0).one_way_collision=true
	for j in waves.size():
		if cleared_wave(j):next=j+1
		else:break
	limit=r.end_x
	z_index=-1
	decor=preload("res://levels/village.gd").new()
	decor.level=level
	decor.finish=3000
	decor.z_index=-2
	r.add_child(decor)

func has_floor(x,y):
	if x>=3000:return course.floor_at(x,y)
	for box in room.grounds:
		if x>=box[0] and x<=box[0]+box[2] and abs(y-box[1])<4:return true
	return false

func separate(h):
	for i in room.targets.size():
		var e=room.targets[i]
		if e.boss or e.state not in ["rest","flinch","idle","wind"] or not e.available:continue
		if e.type=="C" and e.state=="wind":continue
		for j in range(-1,i):
			var b=h if j<0 else room.targets[j]
			if j>=0 and b.state in ["flight","drop","roll","hop","held","fade"]:continue
			if abs(e.position.y-b.position.y)>25:continue
			var gap=e.position.x-b.position.x
			var min_gap=(23 if j<0 else 25)*e.size_factor
			if abs(gap)<min_gap:
				var side=sign(gap) if gap else -e.dir
				e.position.x+=side*minf(4.,min_gap-abs(gap))
				if j>=0 and b.state=="idle":b.position.x-=side*1.5

func cleared_wave(i):
	for j in waves[i].length():
		if not room.profile.d.ledger.has("g%d_%d"%[i,j]):return false
	return true

func spawn(i):
	var wave=waves[i]
	alerted=false
	for j in wave.length():
		var key="g%d_%d"%[i,j]
		if room.profile.d.ledger.has(key):continue
		var unit=Guard.new()
		room.add_child(unit)
		room.targets.append(unit)
		var x=MARKS[i]+123+j*42
		if level==3 and i==0:x=MARKS[i]+[177,138,102][j]
		var elevation=260
		if wave[j]=="B" and i==2:
			x=1340
			elevation=212
		if i>=4 and j==1 and i%2==0:
			x=MARKS[i]+63
			elevation=157
		if level==2 and i==0 and j==1:
			x=613
			elevation=212
		if absf(room.hero.position.x-x)<54:
			for shift in range(248,-119,-36):
				var candidate=MARKS[i]+shift
				if absf(candidate-room.hero.position.x)<54 or not has_floor(candidate,260):continue
				var free=true
				for other in room.targets:
					if other!=unit and absf(other.position.x-candidate)<29:free=false
				if free:
					x=candidate
					elevation=260
					break
		unit.setup(room,j,[x,wave[j]])
		unit.id=key
		unit.arrive(elevation,i,j)

func lock_arena(i):
	left_edge=MARKS[i]-204 if i!=1 else 315
	limit=left_edge+564


func finished():
	return next>=waves.size() and not boss and level!=3

func stone(pos,dir):
	if room.on_screen(pos.x):stones.append([pos,dir,0])

func advance():
	var h=room.hero
	var p=room.profile
	var x=h.position.x
	course.tick(h)
	if x<1690:runner.position.x=932+sin(room.n*.00172)*65
	for item in roof_loot:
		if abs(x-item[0])<20 and abs(h.position.y-item[1]-15)<23 and not p.d.ledger.has("roof%d"%item[0]):
			if item[0]==464:p.grant(0)
			if level>=2 and item[0]==1512:p.grant(1)
			p.claim("roof%d"%item[0],item[2])
			room.mix.cue("ammo")
			room.gold_flash(h.position)
	if p.d.ledger.has("box1510") and not secret:
		secret=true
		room.create_body(StaticBody2D.new(),[1560,210,89,12])
		room.get_child(-1).get_child(0).one_way_collision=true
	if secret and abs(x-1604)<24 and abs(h.position.y-210)<6 and not p.d.ledger.has("secretPath"):
		p.claim("secretPath",110)
		room.mix.cue("buy")
	if room.n>=last_bird+6700:
		last_bird=room.n
		room.mix.cue("chirp" if next%2 else "bird",5,1.,-12)
	for i in range(stones.size()-1,-1,-1):
		var s=stones[i]
		s[0].x+=4*s[1]
		s[2]+=4
		if abs(s[0].x-x)<13 and abs(s[0].y-h.position.y+23)<23:
			h.damage(5)
			stones.remove_at(i)
		elif s[2]>312 or not room.on_screen(s[0].x):stones.remove_at(i)
	if next<waves.size():
		if room.targets.is_empty():
			if x>=MARKS[next]-(80 if next==0 else 166):spawn(next)
		elif room.targets.all(func(e):return e.state=="fade" and e.state_age>=160):
			for e in room.targets:e.queue_free()
			room.targets.clear()
			next+=1
			left_edge=-1
			arrow_until=room.n+1200
			limit=room.end_x
			room.mix.cue("bell",4,1.35,-8)
		if room.targets.size()>0:
			if left_edge<0:
				if x<MARKS[next] and not alerted:return
				lock_arena(next)
			# Keep both sides of the fight reachable, even after long throws.
			h.position.x=clampf(x,left_edge+18,limit)
			separate(h)
			for enemy in room.targets:
				if enemy.state in ["idle","rest","down","flinch"]:
					enemy.position.x=clampf(enemy.position.x,left_edge+19,limit-1)
		elif next<waves.size() and x>MARKS[next]+300:h.position.x=MARKS[next]+1
	elif level==3:
		if not boss and x>=GATE:
			p.d.flag=GATE
			p.save()
			room.flag_time=room.n
			boss=Oak.new()
			room.add_child(boss)
			room.targets.append(boss)
			boss.setup(room,0,[GATE+390,"oak"])
			boss.init_oak()
			if not p.d.ledger.has("scene6"):room.god.film(6,6)
			else:boss.begin()
		if boss:
			left_edge=GATE-17
			h.position.x=clampf(h.position.x,GATE,left_edge+564)
			if not boss.available and boss.state_age>=1250:
				room.god.film(7,7)
				return
	elif x>=room.end_x:
		p.finish()
		room.god.go("won")
		room.mix.cue("done",3)
		return
	var dirty=next*100+stones.size()
	if room.n/66!=int((room.n-17)/66) or dirty!=last_draw or stones.size() or room.targets.any(func(e):return e.state=="drop"):
		last_draw=dirty
		queue_redraw()

func _draw():
	if not room:return
	var ms=room.n
	var cam=room.camera
	timber_draw()
	for item in roof_loot:
		if abs(item[0]-cam-290)>330 or room.profile.d.ledger.has("roof%d"%item[0]):continue
		if item[2]==20:coin(item[0]-6,item[1]-7,ms)
		else:
			plate(item[0]-14,item[1]-8,28,21,"a34a24","3e2532")
			rect(item[0]-12,item[1]-3,24,4,GOLD)
			rect(item[0]-3,item[1]-1,6,7,TEXT)
	for s in stones:
		disc(s[0].x,s[0].y,5,DEEP)
		disc(s[0].x,s[0].y,3.6,"a3a6ae")
		disc(s[0].x-1,s[0].y-1,1.6,TEXT)
	if level==3 and abs(room.camera+320-GATE)<360:
		flag(GATE,260,room.n-room.flag_time if room.profile.d.flag==GATE else -1,room.n)
	if next<waves.size() and not room.targets.is_empty() and left_edge>=0:
		for x in [left_edge+6,limit+12]:
			for i in 5:rect(x,218+i*8,3,5,"ffcf59")
		for e in room.targets:
			if e.state=="drop":
				mid("!",e.position.x-10,e.ground-52,20,18,RED)
				draw_set_transform(Vector2(e.position.x,e.ground),0,Vector2(1,.18))
				disc(0,0,17,"33183099")
				draw_set_transform(Vector2.ZERO)
			elif e.state=="wind" and e.type=="C":
				rect(e.position.x-104 if e.dir<0 else e.position.x,256,104,3,"ff492eac")

func timber_draw():
	var x=runner.position.x-33
	var t=room.n*.003
	if abs(room.camera+290-952)<425:
		plate(x,179,67,10,"915227","40262c")
		rect(x+3,180,61,2,GOLD)
		for j in 4:rect(x+6+j*16,182,3,5,"d29a47")
		rect(910,276,100,113,"287094")
		for i in 10:
			var y=273+sin(i+t)*3
			rect(910+i*10,y,10,8,"65d8e5")
			rect(910+i*10,y,7,2,TEXT)
	if secret and absf(room.camera-1300)<650:
		rect(1560,210,89,10,"ac713e")
		if not room.profile.d.ledger.has("secretPath"):coin(1597,188,room.n)

var decor
func panels(r,back,front):
	if not ResourceLoader.exists("res://art/village%d2.png"%level):return
	back.hide()
	front.hide()
	decor.baked=true
	decor.queue_redraw()
	for i in 3:
		var strip=Sprite2D.new()
		strip.texture=load("res://art/village%d%d.png"%[level,i])
		strip.scale=Vector2.ONE/2.2
		strip.position.x=i*1000
		strip.centered=false
		strip.z_index=-3
		r.add_child(strip)

func lesson(r):
	if not ResourceLoader.exists("res://art/v2lesson.png"):return false
	var strip=Sprite2D.new()
	strip.texture=load("res://art/v2lesson.png")
	strip.centered=false
	strip.vframes=4
	strip.frame=r.profile.d.hero
	strip.position=Vector2(910,77)
	strip.scale=Vector2.ONE/3.
	r.add_child(strip)
	return true
