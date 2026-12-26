extends RefCounted
var cards=[]
var index=0
var elapsed=0
var wait=0
var mouth=0
var done=false
var shown=0
var visible_skip=true
var until=0
var next=0
var check=0
var line=""
var duration=0
var speaker=0
var mix
var closing=-1
signal finished

func start(h,mixer):
	mix=mixer
	cards=[[h,["Sargılar sıkı. Bakalım hedefler hazır mı?","Hücreler hazır. Sırada şarjör deneyi var.","Baltam hazır. Hedefleri biraz açalım!","Gözlük tamam, jet tamam... Uçuyoruz!"][h],700],[6,"Bir şey mi dedin?",400],[h,"Bob?!",200]]
	done=false
	index=0
	advance()

func advance():
	until=0
	mouth=0
	next=0
	check=0
	closing=-1
	elapsed=0
	shown=0
	wait=0
	visible_skip=true
	speaker=cards[index][0]
	line=cards[index][1]
	duration=cards[index][2]

func silence():
	mouth=0
	mix.voice.stop()
	until=0

func tap(skip=false):
	if done or closing>=0:return
	wait=0
	if not visible_skip:
		visible_skip=true
		return
	silence()
	if skip:
		close()
	elif shown<line.length():
		elapsed=duration+120
		shown=line.length()
	else:closing=0

func close():
	if done:return
	silence()
	done=true
	finished.emit()

func tick(dt):
	if done:return
	if closing>=0:
		closing+=dt
		if closing>=100:
			index+=1
			if index>=cards.size():close()
			else:advance()
		return
	elapsed+=dt
	wait+=dt
	visible_skip=wait<3000
	var ms=maxi(0,elapsed)
	var n=mini(line.length(),int(ceil(ms*line.length()/duration)))
	if ms>=duration:
		shown=line.length()
		silence()
		return
	if ms>=until:silence()
	elif ms>=until-84:mouth=1
	for i in range(shown,n):
		if line[i] in [",",".","!","?"]:
			silence()
			next=ms+(400 if line.substr(i,3)=="..." else 150)
		elif ms>=next and i>=check and mouth==0:
			var h=speaker if speaker!=6 else 0
			var gaps=[[120,180],[90,140],[130,190],[85,135],[0,0],[0,0],[140,220]][speaker]
			var voice_len=167 if i%2==0 else 250
			until=ms+voice_len
			next=until+randi_range(gaps[0],gaps[1])
			check=i+randi_range(2,4)
			mouth=2
			if speaker==6:mix.talk("Bob",voice_len)
			else:mix.syllable(h,voice_len,line.ends_with("?!"))
	shown=n

