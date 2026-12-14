class_name MicroGoals
extends RefCounted

## 1.4.5: maç içi isteğe bağlı mikro hedef. Tek başına koşularda skorun altında küçük bir
## satır olarak durur; tutturmak zorunlu değil. Tamamlanınca az Kırıntı + ustalık puanı verir.
## Hedef tohumdan seçilir: aynı parkurda (Meydan Oku, Aynı Parkur) herkesin hedefi aynıdır.

const REWARD_KIRINTI: int = 5
## kind: max = olayın değerinin en yükseği sayılır, add = her olay +1
const DEFS: Array[Dictionary] = [
	{"id": "combo3", "event": "combo", "kind": "max", "target": 3, "text": "Art arda 3 kıl payı"},
	{"id": "close6", "event": "close", "kind": "add", "target": 6, "text": "Bu koşuda 6 kıl payı"},
	{"id": "box2", "event": "box", "kind": "add", "target": 2, "text": "2 kutu topla"},
	{"id": "stage3", "event": "stage", "kind": "max", "target": 3, "text": "Aşama 3'e ulaş"},
	{"id": "clean2", "event": "clean", "kind": "max", "target": 2, "text": "2 aşamayı darbesiz geç"},
	{"id": "pass30", "event": "pass", "kind": "add", "target": 30, "text": "30 terlik çifti geç"},
]

## Ustalık unvanları: tamamlanan mikro hedef sayısı -> unvan
const MASTERY_TITLES: Array[Dictionary] = [
	{"at": 3, "title": "Çaylak Kaçak"},
	{"at": 10, "title": "Kıl Payı Çırağı"},
	{"at": 25, "title": "Terlik Bükücü"},
	{"at": 50, "title": "Mutfak Ustası"},
	{"at": 100, "title": "Mahalle Efsanesi"},
]

var def: Dictionary = {}
var progress: int = 0
var done: bool = false


static func for_seed(seed_val: int) -> MicroGoals:
	var g: MicroGoals = MicroGoals.new()
	g.def = DEFS[posmod(seed_val * 7 + 3, DEFS.size())]
	return g


func target() -> int:
	return int(def.get("target", 1))


func text() -> String:
	return str(def.get("text", ""))


## Olay işlenir; hedef BU olayla tamamlandıysa true.
func on_event(event: String, value: int = 1) -> bool:
	if done or str(def.get("event", "")) != event:
		return false
	if str(def.get("kind", "add")) == "max":
		progress = maxi(progress, value)
	else:
		progress += value
	progress = mini(progress, target())
	if progress >= target():
		done = true
		return true
	return false


## n tamamlanan hedefe karşılık unvan ("" = henüz yok).
static func title_for(n: int) -> String:
	var t: String = ""
	for row: Dictionary in MASTERY_TITLES:
		if n >= int(row["at"]):
			t = str(row["title"])
	return t


## Sonraki unvana kalan hedef (en üstteyse 0).
static func next_title_at(n: int) -> int:
	for row: Dictionary in MASTERY_TITLES:
		if n < int(row["at"]):
			return int(row["at"])
	return 0
