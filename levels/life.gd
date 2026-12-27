extends "res://ui/paint.gd"
# One clock for all visible village details.
var room
var stamp=-1
const Rig=preload("res://actors/rig.gd")
var cached=false
var walker
var window
func _ready():
	cached=ResourceLoader.exists("res://art/neighbours.png")
	if cached:
		walker=Sprite2D.new()
		window=Sprite2D.new()
		for a in [walker,window]:
			a.texture=load("res://art/neighbours.png")
			a.hframes=6
		walker.scale=Vector2.ONE*.18
		walker.offset.y=-78
		window.scale=Vector2.ONE*.43/3.
		window.frame=5
	else:
		walker=Rig.new()
		walker.acting="rest"
		walker.scale=Vector2.ONE*.54
		window=Rig.new()
		window.portrait=true
		window.scale=Vector2.ONE*.43
	for a in [walker,window]:
		a.modulate=Color("e8dbc1")
		add_child(a)

func _process(_dt):
	if not is_visible_in_tree() or room.god.screen!="play":return
	var n=room.n
	if stamp==n/80:return
	stamp=n/80
	var cam=room.camera
	var block=roundi((cam+290-666)/1100.)
	var at=666+1100*block
	var stride=n*.00057+block
	walker.visible=abs(at-cam-290)<379 and room.green.has_floor(at+sin(stride)*72,260)
	if walker.visible:
		walker.position=Vector2(at+sin(stride)*72,257)
		if cached:
			walker.flip_h=cos(stride)<0
			walker.frame=stamp%5
		else:
			walker.walk=n
			walker.scale.x=.54*sign(cos(stride))
			walker.pose(6,0,0,n,n)
	window.visible=room.stage_no!=2 and cam<460
	if window.visible:
		window.position=Vector2(448,204+sin(n*.002))
		if not cached:window.pose(6,0,0,n,n)
	queue_redraw()

func _draw():
	var t=room.n*.001
	var cam=room.camera
	for point in [Vector2(451,108),Vector2(1563,94),Vector2(2820,96)]:
		if abs(point.x-cam-290)>326 or (point.x==451 and room.stage_no==2) or point.x>room.end_x:continue
		for i in 4:
			var age=fposmod(t*.38+i*.25,1.)
			var v=point+Vector2(age*19+sin(t+age*6)*3,-age*44)
			draw_circle(v,3+age*5,Color(.99,.91,.89,.45*(1.-age)))
	for start in [52,541,1223,1734,2299,2786]:
		if abs(start+87-cam-290)>406 or start>room.end_x:continue
		for j in 9:
			var x=start+18*j
			var y=83+sin(j*PI/9)*15
			var h=83+sin((j+1)*PI/9)*15
			stroke(x,y,x+18,h,"512233",1.5)
			draw_colored_polygon(PackedVector2Array([Vector2(x+2,y),Vector2(x+16,h),Vector2(x+10+sin(t*4+j)*4,y+14)]),Color([GOLD,RED,MINT][j%3]))
		for i in 6:
			var x=start+i*6
			var y=254-abs(sin(i))*6
			var sway=sin(t*2+i*.3)*2
			stroke(x,259,x+sway,y,"34763a",2)
			disc(x+sway,y,2.6,"74bb27")
			if i%2:disc(x+sway,y-2,1.8,GOLD if i==1 else TEXT)
	for j in 5:
		var x=fposmod(t*21+j*151,725)-58+cam
		var y=fposmod(t*18+j*109,192)+41
		stroke(x,y,x+4,y+sin(t*5+j)*3,"f6c53e" if j%2 else "95d842",2)
