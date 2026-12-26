extends "res://ui/paint.gd"

func _draw():
	var room=get_parent().get_parent()
	var near=room.near
	var knock=room.knock
	var phase=room.phase
	var x=0
	# Low tiled roof, beam frame, two display bays and a recessed central door.
	rect(x-118,149,236,111,"331e27")
	rect(x-115,153,230,105,"ffcf89")
	for y in range(169,251,9):
		rect(x-114,y,228,1,"dc985f")
	for i in range(-114,115,16):
		rect(x+i,247,15,11,"976053")
		rect(x+i,247,15,2,"e49668")
	for off in [-115,-38,30,107]:
		rect(x+off,154,9,104,"4a2323")
		rect(x+off+2,157,5,100,"94442b")
		rect(x+off+2,160,1,94,"d98644")
		for v in [175,237]:
			rect(x+off,v,9,6,"472530")
			rect(x+off+2,v+1,5,2,"bd9263")
	for dir in [-1,1]:
		var u=x+dir*73
		plate(u-29,181,58,51,"6e3934","371e26")
		plate(u-25,184,50,42,"27344a","af6035")
		for i in range(3):
			var g=u-21+15*i
			rect(g,187,13,33,"644044")
			rect(g,187,13,16,"ac7050")
			stroke(g,196,g+8,187,"ffc779",2)
			rect(g,191,13,2,"7f4737")
		rect(u-24,219,48,4,"c37a40")
		if dir<0:
			item_art(6,u-11,209,.64)
			item_art(5,u+10,210,.6)
		else:
			item_art(2,u,209,.85)
		rect(u-32,226,64,7,"462425")
		rect(u-31,227,62,3,"cd7740")
		var lamp=u-22*dir
		rect(lamp-1,168,3,16,"382533")
		plate(lamp-5,179,11,15,"f49231","402336",2)
		rect(lamp-2,182,5,9,"ffed85")
		rect(lamp,183,2,7,"fff8d2")
	plate(x-29,177,58,83,"5d352f",GOLD if near else "351c27")
	var open=knock>=0 and phase==3
	rect(x-24,182,48,77,"1c142a")
	if not open:
		for j in 6:
			rect(x-23+j*8,184,7,74,"85432f")
			rect(x-23+j*8,186,1,71,"ad5c36")
		for j in [188,218,250]:
			rect(x-23,j,46,5,"4c2628")
			rect(x-22,j,44,1,"bf7242")
		plate(x-16,189,32,27,"ffce67","341e26")
		rect(x-1,190,2,25,"613131")
		rect(x-15,201,31,2,"613131")
		disc(x+16,232,4,"351c27")
		disc(x+16,231,2.5,GOLD)
	rect(x-32,256,64,4,"b7957b")
	rect(x+61,99,24,38,"422031")
	for i in 5:
		for q in range(2):
			rect(x+62+11*q,100+i*7,10,6,"9e4735" if (i+q)%2 else "ba633c")
	rect(x+58,94,30,6,"482735")
	rect(x+60,95,26,2,"d27946")
	for j in 6:
		var left=x-130+j*6
		var width=260-j*12
		rect(left,146-j*7,width,10,"402036")
		for k in range(2,width-6,12):
			var w=mini(width-k-1,11)
			rect(left+k,147-j*7,w,6,"962f2c" if (k+j)%5 else "af3b2c")
			rect(left+k,147-j*7,w,2,"f47442")
			rect(left+k,151-j*7,w-2,1,"cd492b")
	rect(x-131,154,262,6,"461f29")
	for j in 20:
		var u=x-120+j*12
		var c="fff4cc" if j%2 else "d33939"
		rect(u,159,12,12,c)
		rect(u,159,12,3,"ffca8a" if j%2 else "ff6550")
		rect(u+1,171,10,4,"d49965" if j%2 else "84253a")
		rect(u+1,170,10,3,c)
	board(x,133,130,39,-.025)
	for side in [-1,1]:
		emblem(x+side*46,133,.58)
	for offset in [2,1,0]:
		mid("BOB",x-37,116+offset,74,26,"4b2020" if offset else "fff19d")
