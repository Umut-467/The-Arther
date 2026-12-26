extends "res://ui/paint.gd"

var tiles=R.GROUNDS
var stage_no=0
func _draw():
	# Backdrop is rendered by the stage canvas in screen coordinates.
	for g in tiles:
		if g[3]>12:
			deck(g[0],g[1],g[2],g[3])
			rect(g[0],g[1]+g[3],g[2],32,"3f261e")
		else:timber(g[0],g[1],g[2])
	for x in [20,838,1540]:
		rect(x,184,6,76,"45252a")
		rect(x+1,184,2,76,"a4592c")
		plate(x-5,169,16,20,"9d5532","362331")
		rect(x-3,172,12,13,GOLD)
		rect(x,173,6,10,TEXT)
	if stage_no==1:
		for j in [0,5,7]:
			var u=[153,496,700,1100,1300,1665,1840,2210][j]
			post(u,185,260,2)
			board(u,180,91,30,-.04)
			mid(["İlerle  →","Zıpla","Saldır","Art arda vur","Basılı tut","Kır","Kayıt","Dükkân"][j],u-42,171,84,11,"3c1c18")
		return
	if stage_no:return
	signpost(65,210,0,-.14)
	signpost(316,179,1,.12)
	signpost(855,213,2,-.15)
	signpost(1598,219,0,-.13)

func timber(x,y,w):
	rect(x,y,w,11,"30192a")
	rect(x+1,y+1,w-2,7,"8e4731")
	rect(x+2,y+1,w-4,2,"ffc177")
	for j in range(1,w-6,17):
		rect(x+j,y+1,1,8,"462635")
		rect(x+j+4,y+4,2,2,"58312c")
		rect(x+j+5,y+7,7,1,"cf7941")

# Signs are part of the scenery, shared by every training ground.
func post(x,y,base,tilt):
	var top=Vector2(x,y)
	var root=Vector2(x+tilt,base)
	for layer in [[0,9,"28191a"],[0,6,"77402b"],[-1,3,"af6d37"],[-2,1,"da9450"]]:
		var d=Vector2(layer[0],0)
		draw_line(top+d,root+d,Color(layer[2]),layer[1])
	var joint=top.lerp(root,.36)
	for j in 3:stroke(joint.x-4,joint.y+j*2,joint.x+4,joint.y+j*2-1,"583122" if j!=1 else "d7954e",1)

func signpost(x,y,symbol,angle):
	post(x,y-21,260,-5 if angle>0 else 6)
	board(x,y-19,49,35,angle)
	draw_set_transform(Vector2(x,y-19),angle)
	if symbol==1:
		disc(0,0,12,"713622")
		disc(0,0,10,"fdda59")
		disc(0,0,8,"c78129")
		rect(-2,-7,4,14,"ffea82")
		rect(-5,-4,10,2,"ffea82")
		rect(-5,3,10,2,"ffea82")
	else:
		if symbol==2:draw_set_transform(Vector2(x,y-19),angle-PI/2)
		var path=PackedVector2Array([Vector2(-15,-5),Vector2(1,-5),Vector2(1,-12),Vector2(16,0),Vector2(1,12),Vector2(1,5),Vector2(-15,5)])
		draw_colored_polygon(path,Color("ad2925"))
		rect(-14,-4,17,1,"e15429")
		for j in [0,3,9]:rect(j-14,5,1,2+j%3,"a93523")
	draw_set_transform(Vector2.ZERO)
