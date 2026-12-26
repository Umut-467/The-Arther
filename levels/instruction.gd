extends "res://levels/scenery.gd"
var stage=0

func _draw():
	var x=1060
	post(x-58,105,260,2)
	post(x+106,105,260,-1)
	board(x,124,280,64,-.018)
	for i in 4:
		var u=x-102+i*68
		if stage==i:
			rect(u-24,149,48,2,"ffe483")
			rect(u-19,151,34,1,"f8c842")
		if i<3:
			var dx=u+34
			disc(dx,117,10,"714023")
			rect(dx-6,115,8,4,TEXT)
			for j in 6:rect(dx+j,111+j,1,12-2*j,TEXT)
		var word=["Basılı tut","Kavra","Bırak","Yön seç"][i]
		mid(word,u-30,134,60,10,"361e1a")
		if stage==i:mid(word,u-30,133,60,10,"fff3ae")
