extends Node2D
func _draw():
	for k in 4:
		draw_set_transform(Vector2.ZERO,PI*.5*k)
		draw_rect(Rect2(-3,-66,6,68),Color("573335"))
		draw_rect(Rect2(0,-67,17,47),Color("874732"))
		for row in 5:draw_rect(Rect2(2,-65+row*9,13,7),Color("fff1c0"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2.ZERO,9,Color("64382a"))
	draw_circle(Vector2.ZERO,5,Color("ffc965"))
