extends Node
const VARIANTS={"light":5,"heavy":5,"kick":4,"upper":3,"energy":3,"air":6,"metal":5,"shield":4,"fall":5}
var bank={}
var last_index={}
var effort_until=0
var exertion
const EVENTS={"splash":["drop","puff","dash"],"skid":["air1","air3","step"],"splinter":["wood","knock","impact"],"pot":["vase","glass","clack"],"loot":["bell","coin","buy"]}
const VOICES={"jump":[0,3,4],"hurt":[10,11,13],"power":[10,12,11],"punch":[2,5,8],"kick":[3,6,9],"joy":[0,4,7],"tired":[2,6,8],"surprise":[11,12,13]}
func pick(key,count):
	var i=randi()%count
	if last_index.get(key,-1)==i:i=(i+1+randi()%(count-1))%count
	last_index[key]=i
	return i
func effort(key):
	if stamp<effort_until and key not in ["power","hurt","joy"]:return
	var list=VOICES[key]
	var index=list[pick("voice_"+key,list.size())]
	exertion.stream=bank["v0_"+str(index)]
	exertion.pitch_scale=1.06 if key!="hurt" else .85
	exertion.volume_db=-13 if key!="power" else -6
	exertion.play()
	effort_until=stamp+(600 if key in ["power","joy"] else 265)
var voices=[]
var fx=[]
var priorities=[]
var played={}
var songs=[]
var loops={}
var last=[]
var stamp=0
var duck=0.0
var scene=""
var fight=0.0
var voice
var speech_end=0

func player(bus):
	var a=AudioStreamPlayer.new()
	add_child(a)
	a.bus=bus
	return a

func _ready():
	for file in ResourceLoader.list_directory("res://audio/"):
		if file.ends_with(".wav"):sound(file.get_basename())
	for name in ResourceLoader.list_directory("res://audio/field/"):
		if name.ends_with(".ogg"):bank[name.get_basename()]=load("res://audio/field/"+name)
	for label in ["music","effects","voice","ambience"]:
		if AudioServer.get_bus_index(label)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,label)
	if AudioServer.get_bus_effect_count(0)==0:AudioServer.add_bus_effect(0,AudioEffectLimiter.new())
	for i in 24:
		fx.append(player("effects"))
		priorities.append(8)
	voice=player("voice")
	exertion=player("voice")
	for k in ["dusk","pulse","win","lose","bob"]:bank["music_"+k]=load("res://audio/"+k+".ogg")
	for i in 3:songs.append(player("music"))
	for n in ["hum","jet","wind"]:
		var a=player("ambience" if n=="wind" else "effects")
		a.stream=sound(n).duplicate()
		a.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		a.stream.loop_end=a.stream.get_length()*a.stream.mix_rate
		a.volume_db=-30 if n=="wind" else -15
		loops[n]=a
	loops.wind.play()

func sound(key):
	if not bank.has(key):bank[key]=load("res://audio/"+key+".wav")
	return bank[key]

func levels(o):
	for k in ["music","effects","voice","ambience"]:
		var v=o["effects" if k=="ambience" else k]
		var id=AudioServer.get_bus_index(k)
		AudioServer.set_bus_mute(id,v==0)
		AudioServer.set_bus_volume_db(id,linear_to_db(maxf(.001,v*.01)))

func song(label):
	if scene==label:return
	scene=label
	for a in songs:a.stop()
	if label=="":return
	for i in (2 if label=="dusk" else 1):
		var a=songs[i]
		var track=label if i==0 else "pulse"
		if not bank.has("music_"+track):bank["music_"+track]=load("res://audio/"+track+".ogg")
		a.stream=bank["music_"+track]
		a.stream.loop=label in ["dusk","bob"]
		a.volume_db=-8 if i==0 else -70
		a.play()

func tick(ms,dialog,battle):
	stamp=ms
	duck=move_toward(duck,float(dialog),1.0/(6 if dialog else 18))
	songs[0].volume_db=-8-duck*4
	loops.wind.volume_db=-30-duck*6
	fight=move_toward(fight,float(battle),.05)
	songs[1].volume_db=linear_to_db(.42*fight+.0001)
	if voice.playing and stamp>=speech_end:voice.stop()

func sustain(key,on):
	if on and not loops[key].playing:loops[key].play()
	elif not on:loops[key].stop()

func quiet():
	exertion.stop()
	for k in ["hum","jet"]:sustain(k,false)
	voice.stop()
	for p in fx:p.stop()

func cue(key,priority=2,pitch=1.,gain=0.0):
	if key=="":return
	if priority>0 and stamp-played.get(key,-60)<60:return
	played[key]=stamp
	if EVENTS.has(key):key=EVENTS[key][pick(key,EVENTS[key].size())]
	if VARIANTS.has(key):key+=str(pick(key,VARIANTS[key]))
	var ch=-1
	for i in 24:
		if not fx[i].playing:
			ch=i
			break
		if priorities[i]>priority and (ch<0 or priorities[i]>priorities[ch]):ch=i
	if ch<0:return
	var p=fx[ch]
	priorities[ch]=priority
	p.stream=sound(key)
	p.volume_db=(-14 if priority>=4 else -6)+randf_range(-1,0)+gain
	p.pitch_scale=pitch*randf_range(.96,1.04)
	p.play()

func syllable(h,ms,reaction=false):
	var id=(10+randi()%4 if reaction else randi()%10)
	while id in last:id=(id+1)%(4 if reaction else 10)+(10 if reaction else 0)
	last.push_front(id)
	if last.size()>2:last.pop_back()
	var sample=sound("v%d_%d"%[h,id]).duplicate()
	var data=sample.data
	var limit=mini(data.size()/2, int(sample.mix_rate*(ms-5)*.001))
	data.resize(limit*2)
	for i in range(maxi(0,limit-130),limit):
		data.encode_s16(i*2,int(data.decode_s16(i*2)*(limit-i)/130.))
	sample.data=data
	voice.stream=sample
	voice.pitch_scale=1.
	voice.volume_db=-7
	voice.play()
	speech_end=stamp+ms-5


func finish():
	quiet()
	song("")
	loops.wind.stop()

const SPEAKERS={"Bob":"csKingTalk","Satıcı":"csBoganHatTalkLP","Değirmenci":"csSuitStandTalkLP","Muhafız":"csGuardHappyTalkLP","Varron":"csNinjaTalkInterrogateLP","Bilinmeyen Adam":"csNinjaTalkInterrogateLP","Elena":"csVillagerTalk00LP"}
func talk(who,ms):
	if who in ["Jack","Track","Mena","Rossa"]:
		syllable(["Jack","Track","Mena","Rossa"].find(who),ms)
		return
	voice.stream=bank[SPEAKERS.get(who,"csBoganBaldTalkLP")]
	voice.pitch_scale=.69 if who in ["Varron","Bilinmeyen Adam"] else (.84 if who=="Bob" else 1.)
	voice.volume_db=-7
	voice.play()
	speech_end=stamp+ms
