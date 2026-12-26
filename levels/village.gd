extends "res://ui/paint.gd"
var level=1
var finish=0
func _draw():
	for x in range(30,finish+80,320):
		if level==3:
			var y=139 if x%640==30 else 162
			plate(x,y,128,265-y,"858097","383448")
			for i in 5:
				rect(x+i*26,y-11,22,14,"4f485c")
				rect(x+2+i*26,y-9,18,10,"aba7ac")
			for j in 7:
				rect(x+3,y+j*15,122,2,"62566d")
				for k in 4:rect(x+12+j%2*14+30*k,y+j*15,2,15,"655c74")
			plate(x+49,y+12,30,63,"bc2a3c","61243b")
			emblem(x+64,y+33,.64)
		elif level==2:
			plate(x+32,113,79,148,"ffdb9c","512f35")
			for j in 4:
				rect(x+38+19*j,121,5,139,"a9693f")
			for j in 12:
				rect(x+65-4*j,77+4*j,14+j*8,5,"8c3433" if j%2 else "cd4e2e")
			plate(x+50,167,38,36,"383451","713826")
			rect(x+68,168,3,33,GOLD)
			rect(x+52,184,34,3,GOLD)
			var wheel=Node2D.new()
			add_child(wheel)
			wheel.position=Vector2(x+71,125)
			wheel.draw.connect(func():
				for k in 4:
					wheel.draw_set_transform(Vector2.ZERO,PI*.5*k)
					wheel.draw_rect(Rect2(-3,-66,6,68),Color("573335"))
					wheel.draw_rect(Rect2(0,-67,17,47),Color("874732"))
					for row in 5:wheel.draw_rect(Rect2(2,-65+row*9,13,7),Color("fff1c0"))
				wheel.draw_circle(Vector2.ZERO,9,Color("64382a"))
				wheel.draw_circle(Vector2.ZERO,5,Color("ffc965")))
		else:
			stroke(x,136,x+150,155,DEEP,2)
			stroke(x+150,155,x+320,136,DEEP,2)
			for j in 14:
				var y=155-abs(7-j)*2.7
				var color=["ffce4a","e03b38","47b9ab"][j%3]
				for k in 7:rect(x+j*23+k,y+2*k,15-k*2,2,color)
func _process(delta):
	if level==2 and is_visible_in_tree():
		for wheel in get_children():wheel.rotation+=delta*.55
