extends RefCounted

const HEROES = ["jack","track","mena","rossa"]
const NAMES = ["Jack","Track","Mena","Rossa"]
const UNLOCK = [0,9,16,20]
const SKINS = ["Bordo kuşak","Bakır çerçeve","Mor zırh","Fildişi"]
const TYPES = [
	["Can","Yumruk","Tekme","Aparkat","Enerji"],
	["Can","Tüfek","Şarjör","Yumruk","Zırh %"],
	["Can","Normal hasar","Son vuruş","Balta dönüşü","Zırh %"],
	["Can","Yumruk","İkinci vuruş","Jet alevi","Zırh %"]]
const STATS = [
	[[100,115,130,150,175],[10,12,14,17,20],[15,17,19,22,25],[20,23,27,31,35],[55,60,65,70,75]],
	[[85,100,115,135,155],[8,9,10,11,12],[10,12,15,18,20],[6,7,8,9,10],[0,3,6,9,12]],
	[[110,125,145,165,190],[11,13,15,17,19],[18,21,24,27,30],[40,50,60,70,80],[0,4,8,12,16]],
	[[90,105,120,140,165],[9,11,13,15,17],[13,16,19,22,25],[15,20,25,29,35],[0,3,6,9,12]]]
const PRICES = [150,300,550,900]
const WEAPONS = ["star","knife","pistol","rifle","rocket","cell"]
const ITEMS = ["Ninja yıldızı","Bıçak","Tabanca","Tüfek","Bazuka","Kalp","İksir"]
const COST = [60,80,160,300,650,120,400]
const STOCK = [12,10,20,35,4]
const SHOT = [16,17,18,19,20,9]
const POWER = [12,16,14,11,55]
const COMBO = [[1,2,3,4],[7,8],[10,11,12],[14,15]]
const ATTRIBUTE = [0,1,1,2,3,2,4,3,3,1,1,1,2,3,1,2]
const TARGETS = {
	"A":{"hp":25,"size":1.0,"hit":6,"wind":550,"rest":800},
	"B":{"hp":20,"size":1.0,"hit":5,"wind":650,"rest":850},
	"C":{"hp":30,"size":1.39,"hit":8,"wind":700,"rest":1000},
	"oak":{"hp":765,"size":2.6,"hit":12,"wind":800,"rest":1000},
	"pad":{"hp":35,"size":1.0,"hit":9,"wind":650,"rest":900},
	"tank":{"hp":100,"size":1.5,"hit":18,"wind":900,"rest":1100}}
const HAZARDS = {"spike":10,"liquid":12,"electric":15,"lava":20,"void":20}
const FOOD = [0.05,0.08,0.12]
const GOALS = [[25,150,500],[500,3000,10000],[10,50,150],[1,4,7]]
const COUNTERS = ["Yenilen düşman","Toplanan altın","Kırılan kutu","Ana boss"]
const THEMES = ["Yeşil Krallık","Kanalizasyon","Kristal Madeni","Volkanik Yanardağ","Buz Dağları","Gökyüzü Filosu","Yörünge İstasyonu"]
const LEVELS = [
	["Köy yolu","Değirmen","Avlu"],["Izgaralar","Fare tüneli","Savak","Kazan dairesi"],
	["Raylar","Yeraltı gölü","Asansör","Kırıcı odası"],["Kül yolu","Bacalar","Lav köprüsü","Krater"],
	["Kar geçidi","Donmuş göl","Ayı ini","Zirve"],["Kargo","Kanat","Hangar","Üst güverte","Pist"],
	["Hava kilidi","Beyaz halka","Laboratuvar","Savunma hattı","Deney salonu"]]
const SHOPS = ["1-2","2-2","2-4","3-3","4-2","4-4","5-2","5-4","6-2","6-5","7-1","7-3","7-5"]
const HUES = ["67ce94","54cebd","ac86ff","fc7955","74d3f7","ffb85e","b4c5ff"]
const RUN = 165.0
const JUMP = -345.0
const GRAVITY = 770.0
const HEIGHT = 52.0
const THROW = [1.0,1.5,2.0]
const REWARD = 9
const LAB = "lab"
const CRATES = {290:1000,670:200}
const FLAG = 775
const DOOR = 455
const END = 1640
const GROUNDS = [[0,260,920,104],[990,260,780,104],[560,212,152,12],[1190,212,96,12]]
const DUMMIES = [[1080,"pad"],[1140,"pad"],[1400,"tank"]]
const PICKUPS = [[167,0],[590,1],[725,2],[1010,3],[1240,4],[350,5],[855,6],[1510,7]]
static var moves: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/moves.json"))

static func ms(id:int)->int:
	return int(moves[str(id)][1])

static func time_text(ms_total:int)->String:
	return "%02d:%02d" % [ms_total/60000,ms_total/1000%60]
