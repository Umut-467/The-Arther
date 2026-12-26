extends "res://ui/paint.gd"
var level=1
var finish=0
const LANDS=[preload("res://art/land1.png"),preload("res://art/land2.png"),preload("res://art/land3.png")]
func _draw():
	for x in range(30,finish+80,320):
		draw_texture_rect(LANDS[level-1],Rect2(x-30,0,440,270),false)
		if level==2:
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
func _process(delta):
	if level==2 and is_visible_in_tree():
		for wheel in get_children():
			if abs(wheel.position.x-get_parent().camera-320)<420:wheel.rotation+=delta*.55
