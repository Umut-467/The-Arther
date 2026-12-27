extends Node2D
const Zone=preload("res://levels/district.gd")
const START=3000
const WIDTH=1520
const COUNTS=[47,52,55]
var w
var zones={}
var cell=-9
var arenas=[]
var count=0

func setup(world):
	w=world
	count=COUNTS[w.level-1]
	for i in range(4,w.waves.size()):
		var index=roundi((i-3.55)*(count-2.)/(w.waves.size()-4.))
		arenas.append(index)
		w.MARKS.append(START+index*WIDTH+945)
	w.GATE=START+count*WIDTH+640
	w.room.end_x=w.GATE+(570 if w.level==3 else 210)

func stream(x):
	var next=floori((x-START)/WIDTH)
	if next==cell:return
	cell=next
	for j in zones.keys():
		if absi(j-cell)>1:
			zones[j].queue_free()
			zones.erase(j)
	for j in range(maxi(0,cell-1),mini(cell+2,count+1)):
		if zones.has(j):continue
		var node=Zone.new()
		node.position.x=START+j*WIDTH
		node.z_index=-1
		add_child(node)
		node.make(w,j,arenas.has(j),j==count)
		zones[j]=node

func tick(h):
	stream(h.position.x)
	for node in zones.values():
		var close=absf(node.position.x+760-w.room.camera-290)<1310+w.room.god.inset.x*.5
		node.visible=close
		if close:node.tick(h)

func zone(x):
	return zones.get(floori((x-START)/WIDTH))
func floor_at(x,y):
	var z=zone(x)
	return z!=null and z.floor_at(x-z.position.x,y)
func ladder(pos):
	var z=zone(pos.x)
	if z:
		for step in z.ladders:
			if abs(pos.x-z.position.x-step.x)<18 and abs(pos.y-step.z)<8:return step.y
	return -1.
func break_at(pos,dir,reach):
	var z=zone(pos.x)
	if z:return z.strike(pos-z.position,dir,reach)
	return false
func steps(x):
	var z=zone(x)
	return z.world_steps if z else w.room.grounds
