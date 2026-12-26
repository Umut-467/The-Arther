extends "res://ui/paint.gd"
const Guard=preload("res://actors/village_guard.gd")
const Oak=preload("res://actors/guardian.gd")
const WAVES=[
	["A","AA","AAB","AA","AAAB"],
	["AB","AAB","CAAB","AA","CAB","CABB"],
	["CAA","BB","CAB","CBAA","CB","CBAB","CAB"]]
const MARKS=[275,622,1080,1470,1860,2250,2640]
const GATE=3040
var room
var level
var waves
var next=0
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
	r.end_x=[2250,2640,3610][level-1]
	r.checkpoint=[1600,1320,1710][level-1]
	r.grounds[1][2]=r.end_x+130-990
	r.grounds[3]=[1220,212,176,12]
	r.crates[1510]=200
	r.pickups.append_array([[1370,3],[1570,7],[1810,2],[2000,4],[2150,7]])
	if level>=2:
		r.grounds.append([1940,197,210,12])
		r.pickups.append_array([[2230,3],[2390,6],[2510,4]])
	if level==3:
		r.grounds.append([2590,204,153,12])
		r.pickups.append_array([[2820,3],[2940,7],[3080,4],[3130,3],[3180,4],[3550,6]])
	for j in waves.size():
		if cleared_wave(j):next=j+1
		else:break
	limit=r.end_x
	z_index=-1
	var decor=preload("res://levels/village.gd").new()
	decor.level=level
	decor.finish=r.end_x
	decor.z_index=-2
	r.add_child(decor)

func cleared_wave(i):
	for j in waves[i].length():
		if not room.profile.d.ledger.has("g%d_%d"%[i,j]):return false
	return true

func spawn(i):
	var wave=waves[i]
	room.mix.cue("drop")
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
		if level==2 and i==0 and j==1:
			x=613
			elevation=212
		unit.setup(room,j,[x,wave[j]])
		unit.id=key
		unit.arrive(elevation)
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
	if level==1 and next==0:
		for id in [4,5]:
			if x>=[178,255][id-4] and not p.d.ledger.has("scene%d"%id):
				room.god.film(id,id)
				return
	if next<waves.size():
		if room.targets.is_empty():
			if x>=MARKS[next]:spawn(next)
		elif room.targets.all(func(e):return e.state=="fade" and e.state_age>=160):
			for e in room.targets:e.queue_free()
			room.targets.clear()
			next+=1
			left_edge=-1
			arrow_until=room.n+1200
			limit=room.end_x
			room.mix.cue("bell",4,1.35,-8)
		if room.targets.size()>0:
			# Keep both sides of the fight reachable, even after long throws.
			h.position.x=clampf(x,left_edge+18,limit)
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
			boss.setup(room,0,[3430,"oak"])
			boss.init_oak()
			if not p.d.ledger.has("scene6"):room.god.film(6,6)
			else:boss.begin()
		if boss:
			left_edge=GATE-17
			h.position.x=clampf(x,GATE,left_edge+564)
			if not boss.available and boss.state_age>=1250:
				room.god.film(7,7)
				return
	elif x>=room.end_x:
		p.finish()
		room.god.go("won")
		room.mix.cue("done",3)
		return
	var dirty=next*100+stones.size()+room.targets.filter(func(e):return e.state in ["drop","wind"]).size()*1000
	if dirty!=last_draw or stones.size() or level==3 and room.n%100<18 or room.targets.any(func(e):return e.state in ["drop","wind"]):
		last_draw=dirty
		queue_redraw()

func _draw():
	if not room:return
	for s in stones:
		disc(s[0].x,s[0].y,5,DEEP)
		disc(s[0].x,s[0].y,3.6,"a3a6ae")
		disc(s[0].x-1,s[0].y-1,1.6,TEXT)
	if level==3 and abs(room.camera+320-GATE)<360:
		flag(GATE,260,room.n-room.flag_time if room.profile.d.flag==GATE else -1,room.n)
	if next<waves.size() and not room.targets.is_empty():
		for x in [left_edge+6,limit+12]:
			for i in 5:rect(x,218+i*8,3,5,"ffcf59")
		for e in room.targets:
			if e.state=="drop":
				draw_set_transform(Vector2(e.position.x,e.ground),0,Vector2(1,.18))
				disc(0,0,17,"33183099")
				draw_set_transform(Vector2.ZERO)
			elif e.state=="wind" and e.type=="C":
				rect(e.position.x-104 if e.dir<0 else e.position.x,256,104,3,"ff492eac")
