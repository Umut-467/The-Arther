extends "res://levels/scenery.gd"
var z
const POT=["b8422e","3a7396","764690"]
func jar(x,y,k):
	var base=POT[k%3]
	for i in 11:
		var w=[7,6,5,6,8,10,11,11,10,9,7][i]
		var top=y-27+i*2
		rect(x-w-1,top,2*w+2,4,"321f33")
		rect(x-w,top+1,2*w,2,base if i not in [0,4,8] else GOLD)
		rect(x-w+1,top+1,2,2,"ffc592")
	rect(x-7,y-4,14,4,"452735")
	rect(x-6,y-4,12,2,GOLD)
	rect(x-3,y-13,6,4,"ffe292")
func box(x,y,k):
	if k in [2,3,4]:
		jar(x,y,k)
		return
	if k==7:
		for i in 4:
			for j in 2:
				var u=x-14+j*14+i%2*2
				rect(u,y-50+i*12,14,13,"302237")
				rect(u+1,y-49+i*12,12,10,"796377")
				rect(u+1,y-49+i*12,12,3,"ccaa94")
		sparkle(x,y-22,GOLD)
		return
	var w=[12,18,0,0,0,13,17][k]
	var h=w*2 if k!=6 else 22
	plate(x-w,y-h,w*2,h,"864425","3d2030")
	for i in range(0,2*w-4,5):rect(x-w+2+i,y-h+2,3,h-4,"b46132")
	if k==5:
		for i in [6,h-7]:
			rect(x-w-1,y-i-2,w*2+2,5,"353346")
			rect(x-w,y-i-1,w*2,2,"a2a2ab")
	elif k==6:
		rect(x-w+1,y-h+1,w*2-2,5,RED)
		rect(x-w,y-15,w*2,3,GOLD)
		rect(x-3,y-15,6,7,"fff1b1")
		rect(x-1,y-12,2,4,DEEP)
	else:
		for n in [-1,1]:stroke(x-(w-3)*n,y-3,x+(w-3)*n,y-h+3,"eda452",3)
func _draw():
	if not z:return
	var r=z.world.room
	var cam=r.camera+290-z.position.x
	var side=425+r.god.inset.x*.5
	var t=r.n
	if not z.ground_path:
		for i in range(maxi(0,int(cam-side)/41),mini(37,int(cam+side)/41+1)):
			var y=273+sin(t*.004+i)*3
			rect(i*41,y,42,8,"58c1de")
			rect(i*41,y,23,2,"b5fcff")
	for a in z.moving:
		if a[0].get_child(0).disabled:continue
		var pos=a[0].position
		var x=pos.x-a[4]*.5
		timber(x,pos.y-5,a[4])
		if a[2]==3:
			for j in 5:stroke(x+18+j*17,pos.y-4,x+12+j*17,pos.y+4,"ff7b67" if a[3]>=0 else DEEP,2)
		else:
			for d in [-1,1]:
				var point=pos+(Vector2(d*12,0) if a[2]==1 else Vector2(0,d*4))
				for j in range(-2,3):
					if a[2]==1:rect(point.x-abs(j)*d,point.y+j,2,1,GOLD)
					else:rect(point.x+j,point.y-abs(j)*d,1,2,GOLD)
	if z.flag_x>=0 and absf(cam-z.flag_x)<side:
		var current=r.profile.d.flag==z.position.x+z.flag_x
		flag(z.flag_x,260,t-r.flag_time if current else -1,t)
		if current and t-r.flag_time<850:mid("Kaydedildi",z.flag_x-44,165,88,11,MINT)
	for item in z.prizes:
		if not item[3] and absf(item[0].x-cam)<side:
			coin(item[0].x-6,item[0].y-8,t)
			if item[1]>20 and t%950<255:sparkle(item[0].x+5,item[0].y-6)
	for item in z.crates:
		if not item[3] and absf(item[0].x-cam)<side:box(item[0].x,item[0].y,item[1])
	for part in z.fragments:
		var f=(t-part[1])/375.
		for i in 7:
			var point=part[0]+Vector2((i-3)*14*f,-12-sin(f*PI)*(24+i%3*13)+11*f)
			rect(point.x,point.y,5 if part[2]<2 else 3,3,"f7bd67" if i%2 else ("a56137" if part[2]<2 else "92c9dc"))
