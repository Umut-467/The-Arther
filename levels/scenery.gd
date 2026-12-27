extends "res://ui/paint.gd"

var tiles=R.GROUNDS
var stage_no=0
func _draw():
	# Backdrop is rendered by the stage canvas in screen coordinates.
	if stage_no:
		deck(-336,260,336)
		deck(tiles[1][0]+tiles[1][2],260,336)
		if stage_no!=2:cut(3,299,101,198,160)
		cut(4,1400,83,199,179)
		if stage_no==3:cut(4,2702,81,145,180)
		for x in [1819,1950]:
			rect(x,166,8,95,"41232a")
			rect(x+2,166,4,94,"ae6132")
			stroke(x,209,x+(39 if x<1900 else -39),171,"6b3828",5)
			stroke(x,137,x,166,"693020",6)
		stroke(1819,140,1950,140,"562b24",4)
		for x in range(1824,1949,18):stroke(x,141,x,166,"926145",2)
	for g in tiles:
		if stage_no==2 and g[0]==311:continue
		if g[3]>12:
			deck(g[0],g[1],g[2],g[3])
			rect(g[0],g[1]+g[3],g[2],32,"3f261e")
		elif stage_no and g[0] in [225,1070,1700,2320,2580]:
			rect(g[0],g[1],g[2],12,"2e2b39")
			for x in range(g[0]+1,g[0]+g[2]-1,17):
				var w=mini(16,g[0]+g[2]-x-1)
				rect(x,g[1]+1,w,9,"887373")
				rect(x,g[1]+1,w,3,"ecd5a6")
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
