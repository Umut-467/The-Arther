extends RefCounted
const KEYS={KEY_A:0,KEY_LEFT:0,KEY_D:1,KEY_RIGHT:1,KEY_J:2,KEY_SPACE:3,KEY_W:3,KEY_UP:3,KEY_K:4}
const CENTERS=[Vector2(53,314),Vector2(141,314),Vector2(476,318),Vector2(594,318),Vector2(535,285)]
const LABELS=["Sola git","Sağa git","Yakın saldırı","Zıpla","Ateş et"]
var size_factor=1.
var fingers={}
var edges=[]
var taps=[]
var down=[false,false,false,false,false]
var since=[0,0,0,0,0]
var time=0

func tick(now):
	time=now

func release_all():
	fingers.clear()
	edges.clear()
	taps.clear()
	down.fill(false)

func set_key(finger,code,pressed):
	if not pressed:
		if not fingers.has(finger):return
		code=fingers[finger]
		fingers.erase(finger)
	else:
		if fingers.has(finger):return
		fingers[finger]=code
	var active=code in fingers.values()
	if active!=down[code]:
		down[code]=active
		if active:since[code]=time
		edges.append([code,active,time-since[code]])

func pointer(id,pos,pressed,play,drag=false):
	if not pressed:
		set_key(id,0,false)
		return
	if play:
		var pick=-1
		var best=INF
		for i in 5:
			var d=pos.distance_squared_to(CENTERS[i])/pow((32 if i==4 else 35)*size_factor,2)
			if d<=1 and d<best:
				best=d
				pick=i
		if pick>=0:
			var i=pick
			if drag and fingers.get(id,-1)!=i:
				if i>1 or fingers.get(id,5)>1:return
				set_key(id,0,false)
			set_key(id,i,true)
			return
	if drag:
		if fingers.has(id):set_key(id,0,false)
	elif play:taps.append(pos)

