extends RefCounted
const R = preload("res://data/rules.gd")
const SCHEMA = 1
var d := {}
var slot := "main"
var folder := "user://"
var options := {"music":65,"effects":90,"voice":80,"range":1,"vibrate":true,"shake":true,"effects_full":true,"fps":60,"buttons":100,"opacity":85,"subtitles":true,"meter":false}
var error := false
var busy_until := 0
var batching=false
var dirty=false
var job=-1
var writer

# Snapshot ownership passes to a separate profile. Only one job may touch a slot.
func join_write():
	if job<0:return
	WorkerThreadPool.wait_for_task_completion(job)
	job=-1
	if writer.error:
		error=true
		dirty=true
	writer=null

func queue_save():
	if not batching:return save()
	dirty=true
	return true

func flush_frame():
	batching=false
	if job>=0:
		if not WorkerThreadPool.is_task_completed(job):return
		join_write()
	if not dirty or error:return
	dirty=false
	d.rev+=1
	writer=get_script().new()
	writer.folder=folder
	writer.slot=slot
	writer.d=d.duplicate(true)
	job=WorkerThreadPool.add_task(writer.commit_snapshot,false,"The Arther save")

func commit_snapshot():
	error=not write_record(slot,d)


func path(key):
	return folder+key+".sav"

func verified(file:String)->Dictionary:
	if not FileAccess.file_exists(file): return {}
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(file))!=OK: return {}
	var wrap=parser.data
	if not wrap is Dictionary or not wrap.get("body") is String: return {}
	if wrap.body.sha256_text()!=wrap.get("hash"): return {}
	# Variant preserves integer types and full precision for persistent timers.
	var obj = str_to_var(wrap.body)
	if not obj is Dictionary or obj.get("schema")!=SCHEMA: return {}
	return obj

func read_slot(key:String)->Dictionary:
	join_write()
	var best = {}
	for suffix in ["",".tmp",".bak"]:
		var a = verified(path(key)+suffix)
		if a.get("slot") == key and a.get("rev",0)>best.get("rev",0):
			best=a
	return best

func write_record(key:String,obj:Dictionary)->bool:
	var file = path(key)
	var backup = file+".bak"
	var temp = file+".tmp"
	var body = var_to_str(obj)
	# A verified temporary record is a committed transaction after a crash.
	var current=verified(file)
	var previous=current
	if current.is_empty() or FileAccess.file_exists(temp):
		previous=read_slot(key)
	if not previous.is_empty() and current!=previous:
		if verified(temp)==previous:
			if DirAccess.rename_absolute(temp,file)!=OK: return false
			current=previous
	var f = FileAccess.open(temp,FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify({"body":body,"hash":body.sha256_text()}))
	f.flush()
	f.close()
	if verified(temp)!=obj: return false
	if not current.is_empty():
		# Renaming avoids a second full file write per bullet. The verified
		# temporary record remains recoverable between the two renames.
		if DirAccess.rename_absolute(file,backup)!=OK:
			DirAccess.copy_absolute(file,backup)
	# Recovery will finish the swap if the OS interrupts here.
	if DirAccess.rename_absolute(temp,file)!=OK: return verified(temp)==obj
	return true

func save()->bool:
	join_write()
	dirty=false
	d.rev+=1
	error=not write_record(slot,d)
	if error:
		var last=read_slot(slot)
		if not last.is_empty(): d=last
	return not error

func settings(load_only=false):
	var a=read_slot("settings")
	if load_only:
		options.merge(a.get("options",{}),true)
	else:
		error=not write_record("settings",{"schema":SCHEMA,"rev":a.get("rev",0)+1,"slot":"settings","options":options})

func fresh(key:String):
	slot=key
	busy_until=0
	d={"schema":SCHEMA,"slot":slot,"rev":read_slot(slot).get("rev",0),
		"hero":0,"skins":[0,0,0,0],"heroes":[0,1,2,3] if slot=="test" else [0],
		"up":[[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]],
		"gold":12000 if slot=="test" else 0,"spent":0,"ammo":[0,0,0,0,0],"used":[0,0,0,0,0,0,0],
		"weapon":-1,"potion":false,"heart":false,"infinite":false,"immune":false,
		"routes":[R.LAB],"done":[],"stats":{},"stage":R.LAB,"flag":0,"attempt":1,
		"ledger":{},"counts":[0,0,0,0],"badges":[],"active":false,"won":false,
		"run":[0,0,0,0,0,0],"dead":false,"origin":Time.get_unix_time_from_system() as int}
	return save()

func open(key:String)->bool:
	var next=read_slot(key)
	if next.is_empty(): return false
	busy_until=0
	slot=key
	d=next
	return true

func cheat(action:int):
	if slot!="cheat":
		d=d.duplicate(true)
		d.rev=read_slot("cheat").get("rev",0)
		slot="cheat"
		d.slot=slot
		d.badges=[]
	match action:
		0: d.gold+=1000
		2: d.immune=not d.immune
		3: d.infinite=not d.infinite
	return save()

func unlocked(stage):
	return stage==1 or "1-"+str(stage-1) in d.done

func select_level(key):
	if key==d.stage:return
	if not d.has("sessions"):d.sessions={}
	var fields=["run","ledger","flag","won","active","attempt","dead"]
	var prior={}
	for field in fields:prior[field]=d[field]
	d.sessions[d.stage]=prior
	var fresh_run={"run":[0,0,0,0,0,0],"ledger":{},"flag":0,"won":false,"active":false,"attempt":1,"dead":false}
	d.stage=key
	var next=d.sessions.get(key,fresh_run)
	for field in fields:d[field]=next[field]
	d.sessions.erase(key)

func begin():
	select_weapon()
	if d.won:
		d.attempt+=1
		d.ledger.clear()
		d.run=[0,0,0,0,0,0]
		d.flag=0
	d.dead=false
	d.active=true
	d.won=false
	return save()

func finish():
	if d.won: return
	d.won=true
	d.active=false
	if not d.stage in d.done:
		d.done.append(d.stage)
	var s=d.stats.get(d.stage,d.run.duplicate())
	s[0]=mini(s[0],d.run[0])
	for i in range(1,6): s[i]=maxi(s[i],d.run[i])
	d.stats[d.stage]=s
	save()

func stat(i:int)->int:
	return R.STATS[d.hero][i][d.up[d.hero][i]]

func weapons()->Array:
	var a=[]
	for i in 5:
		if d.ammo[i]>0 and stocked(i): a.append(i)
	if d.hero==1: a.append(5)
	return a

func select_weapon(cycle=false):
	var a=weapons()
	var idx=a.find(d.weapon)
	if a.is_empty(): d.weapon=-1
	elif idx<0: d.weapon=a[0]
	elif cycle: d.weapon=a[(idx+1)%a.size()]

func grant(w:int):
	if w<5:
		d.ammo[w]+=R.STOCK[w]
		select_weapon()
	elif w==5: d.heart=true
	else: d.potion=true

func stocked(i):
	if i>=5 or slot=="test" or d.stage==R.LAB:return true
	var rank=int(d.stage.left(1))
	return rank>=[1,1,2,4,6][i] and (i!=1 or d.stage!="1-1")

func buy(i:int,now:int)->String:
	if not stocked(i):return "Henüz açılmadı"
	if now<busy_until: return ""
	if (i==5 and d.heart) or (i==6 and d.potion): return "Yuva dolu"
	if d.gold<R.COST[i]: return "Altın yetersiz"
	busy_until=now+350
	d.gold-=R.COST[i]
	d.spent+=R.COST[i]
	grant(i)
	return "Satın alındı" if save() else "Kayıt hatası"

func upgrade(h:int,i:int,now:int)->String:
	var n=d.up[h][i]
	if h not in d.heroes: return "Kahraman kilitli"
	if n>=4 or now<busy_until: return ""
	if d.gold<R.PRICES[n]: return "Altın yetersiz"
	d.gold-=R.PRICES[n]
	d.spent+=R.PRICES[n]
	d.up[h][i]+=1
	busy_until=now+350
	return "Yükseltildi" if save() else "Kayıt hatası"

func claim(id:String,amount=0,counter=-1)->bool:
	if d.ledger.has(id): return false
	d.ledger[id]=true
	d.gold+=amount
	d.run[2]+=amount
	if counter==0: d.run[1]+=1
	if counter==2: d.run[4]+=1
	if id.begins_with("secret"): d.run[5]+=1
	if slot!="cheat":
		if counter>=0: d.counts[counter]+=1
		d.counts[1]+=amount
		for i in 4:
			for goal in R.GOALS[i]:
				var tag="%d-%d"%[i,goal]
				if d.counts[i]>=goal and not tag in d.badges: d.badges.append(tag)
	return queue_save()

func consume(i:int)->bool:
	if i<5:
		if d.ammo[i]<1: return false
		if d.infinite: return true
		d.ammo[i]-=1
		select_weapon()
	elif i==5 and d.heart: d.heart=false
	elif i==6 and d.potion: d.potion=false
	else: return false
	d.used[i]+=1
	return queue_save()

