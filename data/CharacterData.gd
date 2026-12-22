class_name CharacterData
extends RefCounted

## Karakter tanımları, yetenek parametreleri ve replik havuzları.

const ORDER: Array[String] = ["klasik", "diva", "duktur", "halaybasi"]
const ALL_ORDER: Array[String] = ["klasik", "diva", "duktur", "halaybasi", "plaza", "usta", "emlakci", "siber", "yurt", "dayi", "taraftar", "saftirik", "deli"]

const CHARACTERS: Dictionary = {
	"klasik": {
		"id": "klasik",
		"display_name": "Klasik Böcek",
		"sprite_path": "res://assets/sprites/char_klasik.png",
		"front_path": "res://assets/sprites/char_klasik_front.png",
		"angry_path": "res://assets/sprites/char_klasik_angry.png",
		"fallback_kind": "char_klasik",
		"tagline": "Mutfağın eskisi",
		"passive_text": "Pasif: Çevik Kanatlar (Çarpma alanı %20 küçük)",
		"ability_name": "Ani Fren",
		"ability_text": "Düşüşü durdurur, 0.5 sn havada asılı kalır.",
		"cooldown": 8.0,
		"duration": 0.5,
		"hitbox_scale": 0.8,
		"gravity_mult": 0.95,
		"flap_mult": 1.05,
		"ability_line": "Kaç, kaç, kaç!",
		"taunt_line": "Ben bu mutfağın eskisiyim, çömez!",
		"voice_pitch": 1.15,
		"tap_lines": ["Efendim?", "Ben buranın eskisiyim lan.", "Işığı kapat, utanıyorum."],
		"poke_line": "Dürtme beni, hıyar!",
		"flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "cevik_kanatlar", "name": "Çevik Kanatlar", "type_label": "PASİF", "desc": "Çarpma alanı %20 küçük, kanat çırpması biraz daha keskin.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "ani_fren", "name": "Ani Fren", "type_label": "AKTİF", "desc": "Düşüşü anında durdurur, 0.5 sn havada asılı kalır.", "cooldown": 8.0, "duration": 0.5, "line": "Kaç, kaç, kaç!"},
			{"slot": "aktif2", "id": "kanat_toplama", "name": "Kanat Toplama", "type_label": "KÜÇÜLME", "desc": "Hafif (%70 boyut) ama sık kullanılabilen küçülme.", "cooldown": 10.0, "duration": 2.0, "scale": 0.7, "gravity_mult": 1.0, "line": "Kendimi topluyorum."},
		],
		"death_lines": [
			"Kaybettin lan g.t!!!",
			"Ulan @#% yine mi terlik?!",
			"Böcek gibi ezildin lan!",
			"Ah be #@%& gitti maç!",
			"Gahpe oğlu gahpe!",
			"Aaaa duktur yok mu duktur!",
		],
		"win_lines": ["Kim tutar beni!", "Mutfağın kralı benim!", "Makara abi bunlar!", "Makarayız abiiii!"],
	},
	"diva": {
		"id": "diva",
		"display_name": "Diva Böcek",
		"sprite_path": "res://assets/sprites/char_diva.png",
		"front_path": "res://assets/sprites/char_diva_front.png",
		"angry_path": "res://assets/sprites/char_diva_angry.png",
		"fallback_kind": "char_diva",
		"tagline": "Gözlüklü, süslü, alıngan",
		"passive_text": "Pasif: Işıltı (Karanlıkta %50 geniş ışık)",
		"ability_name": "Ayy Terlik Geliyor!",
		"ability_text": "2.5 sn pembe kalkan; çarptığı engeli parçalar.",
		"cooldown": 12.0,
		"duration": 2.5,
		"hitbox_scale": 1.0,
		"gravity_mult": 1.0,
		"flap_mult": 1.0,
		"ability_line": "Ayyy terlik geliyor!",
		"taunt_line": "Ayy ne bakıyorsun, hıyar?!",
		"voice_pitch": 1.30,
		"tap_lines": ["Aaaay dokunmaaa, ojem yeni!", "Fotoğrafım çekilecekse... önce haber verin canım.", "Iııyyy... Bu mutfak bana çok küçük!", "Ben divayım aşkım!"],
		"poke_line": "Dürtme beni ayol, terbiyesiz!",
		"flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "isilti", "name": "Işıltı", "type_label": "PASİF", "desc": "Füze evresinde ışığı %50 geniş; uyarı çizgilerini 0.2 sn erken görür.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "pembe_kalkan", "name": "Ayy Terlik Geliyor!", "type_label": "AKTİF", "desc": "2.5 sn pembe kalkan; çarptığı terlik, füze ve engeli parçalar.", "cooldown": 12.0, "duration": 2.5, "line": "Ayyy terlik geliyor!"},
			{"slot": "aktif2", "id": "kucuk_hissettim", "name": "Kendimi Küçük Hissettim", "type_label": "KÜÇÜLME", "desc": "%60 boyuta küçülür, küçükken düşüş hızı %20 yavaşlar.", "cooldown": 14.0, "duration": 2.5, "scale": 0.6, "gravity_mult": 0.8, "line": "Kimse beni anlamıyor..."},
		],
		"death_lines": [
			"Kaybettin lan g.t!!!",
			"Gözlüğüm kırıldı @#%!",
			"Bu ne biçim terlik be ***!",
			"Makyajım aktı lan!",
			"Gahpe oğlu gahpe!",
			"Aaaa duktur yok mu duktur!",
		],
		"win_lines": ["Terlik mi? Hı hı, kesin!", "Sahne benim canım!", "Makara abi bunlar!", "Makarayız abiiii!"],
	},
	"duktur": {
		"id": "duktur",
		"display_name": "Duktur Böcek",
		"sprite_path": "res://assets/sprites/char_duktur.png",
		"front_path": "res://assets/sprites/char_duktur_front.png",
		"angry_path": "res://assets/sprites/char_duktur_angry.png",
		"fallback_kind": "char_duktur",
		"tagline": "Önlüklü, reçeteli",
		"passive_text": "Pasif: Bağışıklık Sistemi (Sataşmalar %40 kısa)",
		"ability_name": "Serum Takviyesi",
		"ability_text": "4 sn boyunca kontrollü süzülme (yerçekimi ×0.55).",
		"cooldown": 12.0,
		"duration": 4.0,
		"hitbox_scale": 1.0,
		"gravity_mult": 1.0,
		"flap_mult": 1.0,
		"ability_line": "Serumu taktım, rahatım.",
		"taunt_line": "Reçeteni yazdım bile, dangalak.",
		"voice_pitch": 1.05,
		"tap_lines": ["Ağzını aç, aaaa de.", "Bu kırıntı çok yağlı.", "Randevun var mıydı?"],
		"poke_line": "Dürtme, hastayım lan!",
		"flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "bagisiklik", "name": "Bağışıklık Sistemi", "type_label": "PASİF", "desc": "Rakiplerden gelen sataşmaların süresi %40 kısa sürer.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "serum", "name": "Serum Takviyesi", "type_label": "AKTİF", "desc": "4 sn boyunca yerçekimi ×0.55 ve maksimum düşüş hızı ×0.6.", "cooldown": 12.0, "duration": 4.0, "line": "Serumu taktım, rahatım."},
			{"slot": "aktif2", "id": "duktur_mudahalesi", "name": "Duktur Müdahalesi", "type_label": "KÜÇÜLME", "desc": "%50 boyuta (en güçlü küçülme) iner, yerçekimi ×0.7.", "cooldown": 12.0, "duration": 3.0, "scale": 0.5, "gravity_mult": 0.7, "line": "Duktur müdahalesi!"},
		],
		"death_lines": [
			"Kaybettin lan g.t!!!",
			"Reçeteyi yanlış yazdık @#%!",
			"Yandık anam, müdahale yetmedi!",
			"Bu nasıl refleks lan?!",
			"Gahpe oğlu gahpe!",
			"Aaaa duktur yok mu duktur!",
		],
		"win_lines": ["Tıbben kanıtlandı!", "Hepinizi yedim lan!", "Makara abi bunlar!", "Makarayız abiiii!"],
	},
	"halaybasi": {
		"id": "halaybasi",
		"display_name": "Halay Başı Böcek",
		"sprite_path": "res://assets/sprites/char_halaybasi.png",
		"front_path": "res://assets/sprites/char_halaybasi_front.png",
		"angry_path": "res://assets/sprites/char_halaybasi_angry.png",
		"fallback_kind": "char_halaybasi",
		"tagline": "Mendil elde, omuz omuza",
		"passive_text": "Pasif: Davul Zurna (5 Yakın Kaçışta -2 sn CD)",
		"ability_name": "Mendil Sallama",
		"ability_text": "2 sn hayalet fazı; engellerden geçer + konfeti.",
		"cooldown": 14.0,
		"duration": 2.0,
		"hitbox_scale": 1.0,
		"gravity_mult": 1.0,
		"flap_mult": 1.0,
		"ability_line": "Hadi bakalım halaya!",
		"taunt_line": "Halaya gel lan, halaya!",
		"voice_pitch": 1.10,
		"tap_lines": ["Hadi kalk, halaya!", "Mendil nerde mendil?!", "Davulcu nerde kaldı lan?!"],
		"poke_line": "Dürtme, sırayı bozma eşşek!",
		"flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "davul_zurna", "name": "Davul Zurna", "type_label": "PASİF", "desc": "Her 5 Yakın Kaçışta iki aktif yeteneğinin beklemesi 2 sn kısalır.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "mendil_sallama", "name": "Mendil Sallama", "type_label": "AKTİF", "desc": "2 sn hayalet fazı; rakiplerin ekran kenarlarında konfeti uçar.", "cooldown": 14.0, "duration": 2.0, "line": "Hadi bakalım halaya!"},
			{"slot": "aktif2", "id": "omuz_omuza", "name": "Omuz Omuza", "type_label": "KÜÇÜLME", "desc": "%65 boyuta küçülür, halay adımıyla sağa sola sallanır.", "cooldown": 13.0, "duration": 2.5, "scale": 0.65, "gravity_mult": 1.0, "line": "Sıkışın biraz, sıkışın!"},
		],
		"death_lines": [
			"Kaybettin lan g.t!!!",
			"Mendil düştü @#%!",
			"Annem bunu duymasın… kaybettin!",
			"Halay bozuldu lan!",
			"Gahpe oğlu gahpe!",
			"Aaaa duktur yok mu duktur!",
		],
		"win_lines": ["Çek halayı!", "Kim tutar beni!", "Makara abi bunlar!", "Makarayız abiiii!"],
	},
	"plaza": {
		"id": "plaza", "display_name": "Plaza Böceği", "price": 2500, "tagline": "Gömlek, kravat, yaka kartı",
		"sprite_path": "res://assets/sprites/char_plaza.png", "front_path": "", "angry_path": "", "fallback_kind": "char_klasik",
		"passive_text": "Pasif: Excel Gözü (Mıknatıs menzili +%30)", "ability_name": "Hücreyi Genişlet", "ability_text": "1 sn kalkan; çarptığı engel parçasını kırar.",
		"cooldown": 14.0, "duration": 1.0, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Bunu Excel'e sığdırırız.", "taunt_line": "Toplantıya yetişmem lazım, çekil hıyar.",
		"voice_pitch": 1.12, "tap_lines": ["Toplantıdayım, sonra dönerim.", "Bunu mail atar mısın?", "Cuma'ya yetiştiririz."], "poke_line": "Mesai saatindeyim, salak!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "excel_gozu", "name": "Excel Gözü", "type_label": "PASİF", "desc": "Güçlendirmeleri daha uzaktan çeker (Mıknatıs +%30).", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "hucre_genislet", "name": "Hücreyi Genişlet", "type_label": "AKTİF", "desc": "1 sn hücre kalkanı; çarptığı engel parçasını kırar.", "cooldown": 14.0, "duration": 1.0, "line": "Bunu Excel'e sığdırırız."},
			{"slot": "aktif2", "id": "kompakt_mod", "name": "Kompakt Mod", "type_label": "KÜÇÜLME", "desc": "%65 boyuta küçülür.", "cooldown": 12.0, "duration": 2.5, "scale": 0.65, "gravity_mult": 1.0, "line": "Toplantıya sığarım."},
		],
		"death_lines": ["Deadline kaçtı!", "Gahpe oğlu gahpe!"], "win_lines": ["Sunum harikaydı!", "Makara abi bunlar!"],
	},
	"usta": {
		"id": "usta", "display_name": "Sanayi Ustası", "price": 2500, "tagline": "Baret, yelek, usta eli",
		"sprite_path": "res://assets/sprites/char_isci.png", "front_path": "", "angry_path": "", "fallback_kind": "char_duktur",
		"passive_text": "Pasif: Usta Eli (2 Yedek Bacak taşır)", "ability_name": "Motor İnecek", "ability_text": "1 sn anahtar kalkanı; çarptığı engeli söker.",
		"cooldown": 14.0, "duration": 1.0, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Abi motor inecek.", "taunt_line": "Bu orijinal parça değil, dangalak.",
		"voice_pitch": 1.02, "tap_lines": ["Abi motor inecek.", "Bir kahve koy, bakarız.", "Bu orijinal parça değil."], "poke_line": "Çırak mısın lan sen?", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "usta_eli", "name": "Usta Eli", "type_label": "PASİF", "desc": "Yedek Bacak sigortasından 2 tane taşıyabilir.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "motor_inecek", "name": "Motor İnecek", "type_label": "AKTİF", "desc": "1 sn anahtar kalkanı; çarptığı engel parçasını söker.", "cooldown": 14.0, "duration": 1.0, "line": "Abi motor inecek."},
			{"slot": "aktif2", "id": "kaporta_alti", "name": "Kaportanın Altı", "type_label": "KÜÇÜLME", "desc": "%60 boyuta küçülür.", "cooldown": 13.0, "duration": 2.5, "scale": 0.6, "gravity_mult": 1.0, "line": "Altına bi bakayım."},
		],
		"death_lines": ["Conta yaktık!", "Aaaa duktur yok mu duktur!"], "win_lines": ["Sıfır hata!", "Makarayız abiiii!"],
	},
	"emlakci": {
		"id": "emlakci", "display_name": "Emlakçı Böcek", "price": 3000, "tagline": "Takım elbise, anahtar demeti",
		"sprite_path": "res://assets/sprites/char_emlakci.png", "front_path": "", "angry_path": "", "fallback_kind": "char_klasik",
		"passive_text": "Pasif: Komisyon (+%20 Kırıntı)", "ability_name": "Daireyi Gezdir", "ability_text": "Ekranın orta bandına kayar, kısa kalkan.",
		"cooldown": 16.0, "duration": 0.3, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Bakın burası güney cephe.", "taunt_line": "Depozito iki kira, beğenmeyen siktirsin gitsin.",
		"voice_pitch": 1.15, "tap_lines": ["Depozito iki kira.", "Metroya yürüme mesafesi.", "Lavabo altı, ferah daire."], "poke_line": "Komisyonsuz olmaz, hıyar!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "komisyon", "name": "Komisyon", "type_label": "PASİF", "desc": "Maç sonu Kırıntı kazancı +%20 artar.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "daireyi_gezdir", "name": "Daireyi Gezdir", "type_label": "AKTİF", "desc": "Ekranın orta bandına kayar; 0.3 sn kalkanla korunur.", "cooldown": 16.0, "duration": 0.3, "line": "Bakın burası güney cephe."},
			{"slot": "aktif2", "id": "studyo_daire", "name": "Stüdyo Daire", "type_label": "KÜÇÜLME", "desc": "%55 boyuta küçülür.", "cooldown": 13.0, "duration": 2.5, "scale": 0.55, "gravity_mult": 1.0, "line": "1+0'a da sığarım."},
		],
		"death_lines": ["Kira arttı!", "Gahpe oğlu gahpe!"], "win_lines": ["Satıldı!", "Makara abi bunlar!"],
	},
	"siber": {
		"id": "siber", "display_name": "Siber Böcek", "price": 3500, "tagline": "Sırt pili, LED antenler",
		"sprite_path": "res://assets/sprites/char_siber.png", "front_path": "", "angry_path": "", "fallback_kind": "char_diva",
		"passive_text": "Pasif: Pil Tasarrufu (%15 kısa bekleme)", "ability_name": "Uzaktan Kumanda", "ability_text": "3 sn yumuşak süzülme modu.",
		"cooldown": 15.0, "duration": 3.0, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Bağlantı kuruldu.", "taunt_line": "Kullanıcı tespit edildi. Seviye: dangalak.",
		"voice_pitch": 0.95, "tap_lines": ["Sistem başlatıldı.", "Şarjım yüzde on beş.", "Güncelleme var, yükleyeyim mi?"], "poke_line": "Hata kodu dört yüz dört! Dürtme lan!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "pil_tasarrufu", "name": "Pil Tasarrufu", "type_label": "PASİF", "desc": "Tüm bekleme süreleri %15 kısa sürer.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "uzaktan_kumanda", "name": "Uzaktan Kumanda", "type_label": "AKTİF", "desc": "3 sn boyunca kontrollü yumuşak süzülme sağlar.", "cooldown": 15.0, "duration": 3.0, "line": "Bağlantı kuruldu."},
			{"slot": "aktif2", "id": "mikro_mod", "name": "Mikro Mod", "type_label": "KÜÇÜLME", "desc": "%50 boyuta küçülür.", "cooldown": 12.0, "duration": 2.0, "scale": 0.5, "gravity_mult": 1.0, "line": "Boyut optimize edildi."},
		],
		"death_lines": ["Mavi ekran!", "Aaaa duktur yok mu duktur!"], "win_lines": ["%100 verimlilik!", "Makarayız abiiii!"],
	},
	"yurt": {
		"id": "yurt", "display_name": "Yurt Böceği", "price": 3000, "tagline": "Pijama, kulaklık",
		"sprite_path": "res://assets/sprites/char_yurt.png", "front_path": "", "angry_path": "", "fallback_kind": "char_halaybasi",
		"passive_text": "Pasif: Alıştık (Sprey/Çorap işlemez)", "ability_name": "Oda Arkadaşı", "ability_text": "4 sn kalkan; çarpmaları üstlenir.",
		"cooldown": 16.0, "duration": 4.0, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Kanka sen al bunu.", "taunt_line": "Yoklamaya beni de yaz, hıyar.",
		"voice_pitch": 1.18, "tap_lines": ["Yemekhane açık mı?", "Oda arkadaşım yine yok.", "Yoklamaya beni de yaz."], "poke_line": "Etüt saatindeyim lan!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "alistik", "name": "Alıştık", "type_label": "PASİF", "desc": "Böcek ilacı bulutu ve Kirli Çorap ona etki etmez.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "oda_arkadasi", "name": "Oda Arkadaşı", "type_label": "AKTİF", "desc": "4 sn oda arkadaşı kalkanı; süre boyunca çarpmaları üstlenir.", "cooldown": 16.0, "duration": 4.0, "line": "Kanka sen al bunu."},
			{"slot": "aktif2", "id": "ranzaya_saklan", "name": "Ranzaya Saklan", "type_label": "KÜÇÜLME", "desc": "%60 boyuta küçülür.", "cooldown": 13.0, "duration": 2.5, "scale": 0.6, "gravity_mult": 1.0, "line": "Yoklama mı var?"},
		],
		"death_lines": ["Yemekhane kapanmış!", "Gahpe oğlu gahpe!"], "win_lines": ["İzin kağıdı onaylandı!", "Makara abi bunlar!"],
	},
	"dayi": {
		"id": "dayi", "display_name": "Kahvehane Dayısı", "price": 2500, "tagline": "Atlet, bıyık, telefon elde",
		"sprite_path": "res://assets/sprites/char_dayi.png", "front_path": "", "angry_path": "", "fallback_kind": "char_duktur",
		"passive_text": "Pasif: Tecrübe (+6 px yakın kaçış)", "ability_name": "Çay Molası", "ability_text": "2 sn olduğu yükseklikte sabit süzülür.",
		"cooldown": 14.0, "duration": 2.0, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Bi çay söyle evladım.", "taunt_line": "Okey dördüncüsü lazım, gel lan buraya.",
		"voice_pitch": 1.06, "tap_lines": ["Bir çay söyle evladım.", "Bizim zamanımızda terlik yoktu.", "Okey dördüncüsü lazım."], "poke_line": "Saygısızlık etme yeğen, eşşoğlueşek!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "tecrube", "name": "Tecrübe", "type_label": "PASİF", "desc": "Yakın kaçış mesafesi +6 px geniş sayılır.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "cay_molasi", "name": "Çay Molası", "type_label": "AKTİF", "desc": "2 sn boyunca olduğu yükseklikte sabit süzülür.", "cooldown": 14.0, "duration": 2.0, "line": "Bi çay söyle evladım."},
			{"slot": "aktif2", "id": "tabureye_sig", "name": "Tabureye Sığ", "type_label": "KÜÇÜLME", "desc": "%65 boyuta küçülür.", "cooldown": 12.0, "duration": 2.5, "scale": 0.65, "gravity_mult": 1.0, "line": "Yer var, yer var."},
		],
		"death_lines": ["Çay soğudu!", "Aaaa duktur yok mu duktur!"], "win_lines": ["Okey döndü!", "Makarayız abiiii!"],
	},
	"taraftar": {
		"id": "taraftar", "display_name": "Taraftar Böcek", "price": 3000, "tagline": "Forma, atkı (sadece renkler)",
		"sprite_path": "res://assets/sprites/char_taraftar.png", "front_path": "", "angry_path": "", "fallback_kind": "char_halaybasi",
		"passive_text": "Pasif: Tribün (Elenen rakipte -3 sn CD)", "ability_name": "Frikik", "ability_text": "1.2 sn top kalkanı; çarptığı engeli deler.",
		"cooldown": 15.0, "duration": 1.2, "hitbox_scale": 1.0, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Doksana!", "taunt_line": "Bu sene bizim sene, ezik!",
		"voice_pitch": 1.16, "tap_lines": ["Bu sene bizim sene!", "Hakem kör mü lan?!", "Doksana takarım!"], "poke_line": "Sarı kart mı o, şerefsiz?!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "tribun", "name": "Tribün", "type_label": "PASİF", "desc": "Her elenen rakip için bekleme süreleri 3 sn kısalır.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "frikik", "name": "Frikik", "type_label": "AKTİF", "desc": "1.2 sn top kalkanı; çarptığı engeli delip geçer.", "cooldown": 15.0, "duration": 1.2, "line": "Doksana!"},
			{"slot": "aktif2", "id": "baraj", "name": "Baraj", "type_label": "KÜÇÜLME", "desc": "%60 boyuta küçülür.", "cooldown": 13.0, "duration": 2.5, "scale": 0.6, "gravity_mult": 1.0, "line": "Barajı kurdum."},
		],
		"death_lines": ["Ofsayt var!", "Gahpe oğlu gahpe!"], "win_lines": ["Şampiyon!", "Makara abi bunlar!"],
	},
	"saftirik": {
		"id": "saftirik", "display_name": "Saftirik Böcek", "price": 2000, "tagline": "İki dişli, şaşkın otobüs yolcusu",
		"sprite_path": "res://assets/sprites/char_saftirik.png", "front_path": "", "angry_path": "", "fallback_kind": "char_klasik",
		"passive_text": "Pasif: Şaşkın Bakış (Çarpma alanı %10 küçük)", "ability_name": "Otobüsü Kaçırdım!", "ability_text": "1.8 sn şaşkınlık kalkanı; çarptığı engeli savurur.",
		"cooldown": 13.0, "duration": 1.8, "hitbox_scale": 0.9, "gravity_mult": 1.0, "flap_mult": 1.0,
		"ability_line": "Abi durak burası mı?!", "taunt_line": "Akbil basmadı galiba.",
		"voice_pitch": 1.24, "tap_lines": ["Abi bu otobüs Taksim'e gider mi?", "Akbilim bitmiş ya...", "Bana mı baktın abi?"], "poke_line": "Dürtme, koltuktan düşecem!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "saskin_bakis", "name": "Şaşkın Bakış", "type_label": "PASİF", "desc": "Çarpma alanı %10 küçük, masum bakışlarla sıyrılır.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "otobus_kacirdim", "name": "Otobüsü Kaçırdım!", "type_label": "AKTİF", "desc": "1.8 sn şaşkınlık kalkanı; çarptığı engeli savurur.", "cooldown": 13.0, "duration": 1.8, "line": "Abi durak burası mı?!"},
			{"slot": "aktif2", "id": "koltuk_arasi", "name": "Koltuk Arası", "type_label": "KÜÇÜLME", "desc": "%60 boyuta küçülür.", "cooldown": 12.0, "duration": 2.5, "scale": 0.6, "gravity_mult": 1.0, "line": "Ben şuraya sıkışırım."},
		],
		"death_lines": ["İnecek var!", "Aaaa duktur yok mu duktur!"], "win_lines": ["Koltuk buldum!", "Makara abi bunlar!"],
	},
	"deli": {
		"id": "deli", "display_name": "Deli Böcek", "price": 2500, "tagline": "Beyaz önlük, sıfır fren",
		"sprite_path": "res://assets/sprites/char_deli.png", "front_path": "", "angry_path": "", "fallback_kind": "char_klasik",
		"passive_text": "Pasif: Deli Cesareti (Kanat %8 keskin)", "ability_name": "Tımarhane Firarı", "ability_text": "2 sn deli kalkanı; çarptığı engeli parçalar.",
		"cooldown": 13.0, "duration": 2.0, "hitbox_scale": 0.95, "gravity_mult": 1.0, "flap_mult": 1.08,
		"ability_line": "Benim raporum var!", "taunt_line": "Gömleği arkadan bağlamışlar, şerefsizler.",
		"voice_pitch": 1.28, "tap_lines": ["Benim raporum var!", "Terlikler uçuyor mu?", "Doktor bey kapıyı aç!"], "poke_line": "Bana iğne yapma lan!", "flee_line": "Tamam, ben kaçtım!",
		"skills": [
			{"slot": "pasif", "id": "deli_cesareti", "name": "Deli Cesareti", "type_label": "PASİF", "desc": "Kanat çırpması %8 daha keskindir.", "cooldown": 0.0, "duration": 0.0, "line": ""},
			{"slot": "aktif1", "id": "timarhane_firari", "name": "Tımarhane Firarı", "type_label": "AKTİF", "desc": "2 sn koruma kalkanı; çarptığı engeli parçalar.", "cooldown": 13.0, "duration": 2.0, "line": "Benim raporum var!"},
			{"slot": "aktif2", "id": "deli_gomlegi", "name": "Deli Gömleği", "type_label": "KÜÇÜLME", "desc": "%55 boyuta sıkışıp küçülür.", "cooldown": 12.0, "duration": 2.5, "scale": 0.55, "gravity_mult": 1.0, "line": "Kollarım bağlı ama sığarım!"},
		],
		"death_lines": ["Rapor bitti!", "Gahpe oğlu gahpe!"], "win_lines": ["Firar tamam!", "Makarayız abiiii!"],
	},
}


## Verilen kimliğe ait karakter sözlüğünü döner (yoksa klasik).
## Kart/profil için önden portre (char_<id>_front.png); yoksa yandan uçuş görseli.
const SKIN_SHADER: Shader = preload("res://assets/shaders/skin_recolor.gdshader")
static var _skin_mats: Dictionary = {}


## Kostüm bilgisi: {name, hue, sat, val} ya da boş (anahtar "<böcek>_kostum_<1|2>").
static func skin_info(skin_key: String) -> Dictionary:
	var parts: PackedStringArray = skin_key.rsplit("_kostum_", true, 1)
	if parts.size() != 2 or not GameConfig.CHAR_SKINS.has(parts[0]):
		return {}
	var idx: int = int(parts[1]) - 1
	var pals: Array = GameConfig.CHAR_SKINS[parts[0]] as Array
	if idx < 0 or idx >= pals.size() or not GameConfig.SKIN_PALETTES.has(str(pals[idx])):
		return {}
	var pal: Array = GameConfig.SKIN_PALETTES[str(pals[idx])] as Array
	return {"name": str(pal[0]), "hue": float(pal[1]) / 360.0, "sat": float(pal[2]), "val": float(pal[3])}


## Kostümü bir görsel düğüme uygular (boş/geçersiz anahtar: varsayılan renk).
static func apply_skin(node: CanvasItem, skin_key: String) -> void:
	if node == null:
		return
	var info: Dictionary = skin_info(skin_key)
	if info.is_empty():
		if node.material != null and node.material.get_meta("skin", false):
			node.material = null
		return
	if not _skin_mats.has(skin_key):
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = SKIN_SHADER
		mat.set_shader_parameter("hue_shift", float(info["hue"]))
		mat.set_shader_parameter("sat_mul", float(info["sat"]))
		mat.set_shader_parameter("val_mul", float(info["val"]))
		mat.set_meta("skin", true)
		_skin_mats[skin_key] = mat
	node.material = _skin_mats[skin_key] as ShaderMaterial


static func portrait_texture(char_id: String) -> Texture2D:
	var p: String = "res://assets/sprites/char_%s_front.png" % char_id
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	var cdata: Dictionary = get_character(char_id)
	return AssetHelper.texture(str(cdata["sprite_path"]), str(cdata["fallback_kind"]), GameConfig.PLAYER_SPRITE_SIZE)


static func get_character(char_id: String) -> Dictionary:
	if CHARACTERS.has(char_id):
		return CHARACTERS[char_id] as Dictionary
	return CHARACTERS["klasik"] as Dictionary


static func get_skill(char_id: String, slot_name: String) -> Dictionary:
	var cdata: Dictionary = get_character(char_id)
	var skills: Array = cdata.get("skills", []) as Array
	for sk: Variant in skills:
		var d: Dictionary = sk as Dictionary
		if str(d.get("slot", "")) == slot_name:
			return d
	return {}


## 1.4.7 Pazar kostümü takası: [süre çarpanı, bekleme çarpanı]. Yalnız Aktif 1'in süresi ve
## beklemesi değişir; fizik katsayıları, çarpışma alanı, puan ve Kırıntı değişmez.
## Uzun/seyrek ×1.2 (Duktur, Yurt ×1.25), kısa/sık ×0.8 (Dayı ×0.75). Açık kalma payı (S/B)
## aynı kalır. Ustalık kostümleri (diğer yuva) 1.4.8'e kadar varsayılan yetenekle oynar.
const SKIN_ACTIVE1_MULT: Dictionary = {
	"klasik_kostum_2": [1.2, 1.2], "diva_kostum_1": [0.8, 0.8], "duktur_kostum_1": [1.25, 1.25],
	"halaybasi_kostum_1": [0.8, 0.8], "plaza_kostum_1": [0.8, 0.8], "usta_kostum_1": [1.2, 1.2],
	"emlakci_kostum_2": [0.8, 0.8], "siber_kostum_1": [1.2, 1.2], "yurt_kostum_1": [1.25, 1.25],
	"dayi_kostum_1": [0.75, 0.75], "taraftar_kostum_1": [1.2, 1.2], "saftirik_kostum_1": [0.8, 0.8],
	"deli_kostum_1": [1.2, 1.2],
}


## Kostümün bu böcekte etkisi var mı?
static func skin_has_effect(char_id: String, skin_key: String) -> bool:
	return skin_key.begins_with(char_id + "_kostum_") and SKIN_ACTIVE1_MULT.has(skin_key)


## Aktif 1'in kostüm uygulanmış kopyası (paylaşılan sözlük değişmez).
static func get_active1(char_id: String, skin_key: String = "") -> Dictionary:
	var d: Dictionary = get_skill(char_id, "aktif1").duplicate()
	if d.is_empty() or not skin_has_effect(char_id, skin_key):
		return d
	var m: Array = SKIN_ACTIVE1_MULT[skin_key] as Array
	d["duration"] = snappedf(float(d.get("duration", 1.0)) * float(m[0]), 0.01)
	d["cooldown"] = snappedf(float(d.get("cooldown", 10.0)) * float(m[1]), 0.01)
	return d


## Tekli maçtaki gerçek bekleme (Player._cooldown_mult ile aynı: Siber ×0.85, böcek seviyesi).
static func active1_cooldown_solo(char_id: String, skin_key: String = "") -> float:
	var cd: float = float(get_active1(char_id, skin_key).get("cooldown", 10.0))
	if char_id == "siber":
		cd *= 0.85
	if Monetization.bug_mastery_active():
		cd *= Monetization.bug_cooldown_mult(char_id)
	return cd


## Sayıyı en fazla iki ondalıkla yazar (Türkçede virgül).
static func fmt_sec(v: float) -> String:
	var t: String = ("%.2f" % v).rstrip("0").rstrip(".")
	if TranslationServer.get_locale().begins_with("tr"):
		t = t.replace(".", ",")
	return t


## Pazar satırı için "Süre 2,5 → 2 sn · Bekleme 12 → 9,6 sn" (bekleme Siber çarpanıyla).
static func skin_effect_text(char_id: String, skin_key: String) -> String:
	if not skin_has_effect(char_id, skin_key):
		return ""
	var base: Dictionary = get_skill(char_id, "aktif1")
	var mod: Dictionary = get_active1(char_id, skin_key)
	var cm: float = 0.85 if char_id == "siber" else 1.0
	return TranslationServer.translate("Süre %s → %s sn · Bekleme %s → %s sn") % [
		fmt_sec(float(base.get("duration", 0.0))), fmt_sec(float(mod.get("duration", 0.0))),
		fmt_sec(float(base.get("cooldown", 0.0)) * cm), fmt_sec(float(mod.get("cooldown", 0.0)) * cm)]


static func get_voice_pitch(char_id: String) -> float:
	var cdata: Dictionary = get_character(char_id)
	return float(cdata.get("voice_pitch", 1.15))


# Elenme / kazanma sesleri: ElevenLabs replikleri data/VoiceLines.gd'de (tools/ses_elevenlabs.py üretir).
# Burada yalnızca videodan alınan gerçek kayıtlar durur.
const DEATH_VIRAL_MALE: Array[Dictionary] = [
	{"text": "Aaaa duktur yok mu duktur!", "sound": "res://assets/sounds/duktur_yok_mu.ogg"},
	{"text": "Oçuz abi, piçiz abi!", "sound": "res://assets/sounds/ocuz.ogg"},
]
const WIN_VIRAL_MALE: Array[Dictionary] = [
	{"text": "Oçuz abi!", "sound": "res://assets/sounds/ocuz_abi.ogg"},
]
const WIN_VIRAL_DIVA: Array[Dictionary] = [
	{"text": "Ben divayım aşkım!", "sound": "res://assets/sounds/diva_ben_divayim.ogg"},
]
## Karakterin kendi havuzu varsa ondan seçilme olasılığı (kalanı ortak havuz)
const OWN_LINE_CHANCE: float = 0.5
## Faz 14: en son seçilen kaydın sesi (aynı replik art arda gelmesin)
static var _last_pick_sound: String = ""


## Karakterin VoiceLines klibinden {text, sound, clip} listesi (ör. önek "kufur_", "sinir_").
static func _clip_entries(char_id: String, prefix: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var clips: Dictionary = VoiceLines.CLIPS.get(char_id, {}) as Dictionary
	for clip: String in clips.keys():
		if clip.begins_with(prefix):
			out.append({"text": str(clips[clip]), "sound": "res://assets/sounds/chars/%s/%s.ogg" % [char_id, clip], "clip": clip})
	return out


## Ortak (erkek sesi) havuzdan verilen öneklerle başlayanlar.
static func _shared_entries(prefixes: Array[String]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for name: String in VoiceLines.SHARED.keys():
		for pre: String in prefixes:
			if name.begins_with(pre):
				out.append(VoiceLines.SHARED[name] as Dictionary)
				break
	return out


## Argo modu kapalıyken bip'li sürümü olmayan küfürlü kaydı havuzdan çıkarır.
## Ses Türkçe olduğu için kontrol her dilde Türkçe metin ve Türkçe kalıplarla yapılır.
static func _censor_filter(pool: Array[Dictionary]) -> Array[Dictionary]:
	if not AudioManager.is_censor_enabled:
		return pool
	var out: Array[Dictionary] = []
	for e: Dictionary in pool:
		var txt: String = str(e["text"])
		if GameConfig.censor_for(txt, "tr") == txt or VoiceLines.BIP.has(str(e["sound"])):
			out.append(e)
	return out


## Seçilen kaydın kopyası; yazı etkin dile çevrilmiş altyazıdır (ses Türkçe kalır).
static func _localized(e: Dictionary) -> Dictionary:
	return {"text": GameConfig.translated(str(e["text"])), "sound": str(e.get("sound", "")), "clip": str(e.get("clip", ""))}


static func _pick(own_in: Array[Dictionary], shared_in: Array[Dictionary], fallback_text: String) -> Dictionary:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	var own: Array[Dictionary] = _censor_filter(own_in)
	var shared: Array[Dictionary] = _censor_filter(shared_in)
	var pool: Array[Dictionary] = own
	if own.is_empty() or (not shared.is_empty() and rng.randf() >= OWN_LINE_CHANCE):
		pool = shared
	if pool.is_empty():
		return {"text": GameConfig.translated(fallback_text), "sound": "", "clip": ""}
	# Faz 14: son seçilen replik art arda gelmesin (havuzda başka seçenek varsa)
	var pick: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	var tries: int = 0
	while pool.size() > 1 and str(pick.get("sound", "")) == _last_pick_sound and tries < 4:
		pick = pool[rng.randi_range(0, pool.size() - 1)]
		tries += 1
	_last_pick_sound = str(pick.get("sound", ""))
	return _localized(pick)


## Elenmede ekrandaki yazı ile birebir eşleşen replik + ses çiftini döner.
## Diva yalnızca kendi (kadın) sesiyle; diğerleri kendi küfürleri + ortak erkek havuzu.
static func get_random_death_entry(char_id: String) -> Dictionary:
	var own: Array[Dictionary] = _clip_entries(char_id, "kufur_")
	var shared: Array[Dictionary] = []
	if char_id != "diva":
		shared = _shared_entries(["kufur_", "gahpe"])
		shared.append_array(DEATH_VIRAL_MALE)
	return _pick(own, shared, "Ayy terlik!")


## Kazanmada ekrandaki yazı ile birebir eşleşen replik + ses çiftini döner.
static func get_random_win_entry(char_id: String) -> Dictionary:
	var own: Array[Dictionary] = _clip_entries(char_id, "sevinc_")
	var shared: Array[Dictionary] = []
	if char_id == "diva":
		own.append_array(WIN_VIRAL_DIVA)
	else:
		shared = _shared_entries(["sevinc_", "makara_"])
		shared.append_array(WIN_VIRAL_MALE)
	return _pick(own, shared, "Kim tutar beni!")


## Sinirli portre: karakterin sinir_N klibinden {text, sound, clip}; klip yoksa LOSE_LINES yazısı (sessiz).
static func get_random_lose_entry(char_id: String) -> Dictionary:
	var own: Array[Dictionary] = _clip_entries(char_id, "sinir_")
	if own.is_empty():
		var pool: Array = LOSE_LINES.get(char_id, LOSE_LINES["klasik"]) as Array
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.randomize()
		return {"text": GameConfig.translated(str(pool[rng.randi_range(0, pool.size() - 1)])), "sound": "", "clip": ""}
	return _pick(own, [], "Az kalmıştı…")


## Karakterin elenme repliklerinden rastgele birini seçer (görsel RNG).
static func get_random_death_line(char_id: String) -> String:
	return str(get_random_death_entry(char_id)["text"])


## Karakterin kazanma repliklerinden rastgele birini seçer (görsel RNG).
static func get_random_win_line(char_id: String) -> String:
	return str(get_random_win_entry(char_id)["text"])


# Faz 10.3: Önden sinirli portre için yedek yazılar (ses klibi varsa VoiceLines sinir_N kullanılır).
const LOSE_LINES: Dictionary = {
	"klasik": ["Bu mutfakta bir daha görüşeceğiz!", "Işığı kim açtı lan?!", "Eski böceğe bu yapılır mı?"],
	"diva": ["Bu terlik bana mı fırlatıldı?! Avukatım arayacak!", "Ayy makyajım aktı, bakmayın!", "Bu mutfak beni hak etmiyor!"],
	"duktur": ["Bu bir tıbbi hataydı, rapor yazıyorum!", "Teşhis: terlik. Tedavi: intikam!", "Randevusuz terlik atılmaz!"],
	"halaybasi": ["Halayı bozdunuz ya, halayı!", "Davulcu nerede, ritim kaçtı!", "Mendilimi geri verin!"],
	"plaza": ["Bunu İK'ya bildiriyorum!", "Toplantı iptal, herkes dağılsın!", "Bu performans değerlendirmeme yazılmasın!"],
	"usta": ["Abi bu parça orijinal değildi!", "Kaporta gitti abi, kaporta!", "Bunu sanayide konuşuruz!"],
	"emlakci": ["Depozitonu yaktım, haberin olsun!", "Bu daire kiralık değil artık!", "Komisyonumu kim ödeyecek?!"],
	"siber": ["HATA 404: Hayat bulunamadı.", "Sistem çöktü, yeniden başlatılıyor…", "Pilim bitmeden intikam alacağım!"],
	"yurt": ["Yurttan atılmak bundan iyiydi!", "Oda arkadaşım nerede kaldı?!", "Yoklamayı da kaçırdım şimdi!"],
	"dayi": ["Bizim zamanımızda böyle terlik yoktu!", "Çayım soğudu, sinirim değil!", "Okeyde de böyle yenilmedim!"],
	"taraftar": ["Hakem! Penaltı bu, penaltı!", "VAR'a gidin, VAR'a!", "Bu maç tekrar oynanacak!"],
	"saftirik": ["Ama ben bir şey yapmadım ki!", "Neden herkes bana terlik atıyor?", "Bu çok ayıp oldu ama…"],
	"deli": ["Hahaha… şaka şaka. ÇOK SİNİRLİYİM!", "Terliği yiyeceğim, bak yiyeceğim!", "Kimse durduramaz beni… ah dur!"],
}

const PORTRAIT_TINTS: Dictionary = {
	"klasik": Color("#8B5A3C"), "diva": Color("#B9707F"), "duktur": Color("#9C7A5B"),
	"halaybasi": Color("#A0522D"), "plaza": Color("#7A5C4B"), "usta": Color("#6B4E3D"),
	"emlakci": Color("#7D5A4F"), "siber": Color("#66737B"), "yurt": Color("#8A6A55"),
	"dayi": Color("#6E4F3A"), "taraftar": Color("#7A4E3A"), "saftirik": Color("#A47551"),
	"deli": Color("#8E4B3B"),
}


## Karakterin sinirli portre repliklerinden birini döner (görsel RNG).
static func get_random_lose_line(char_id: String) -> String:
	return str(get_random_lose_entry(char_id)["text"])


## Önden portrenin yedek çiziminde kullanılan gövde rengi.
static func get_portrait_tint(char_id: String) -> Color:
	return PORTRAIT_TINTS.get(char_id, GameConfig.COLOR_BROWN) as Color
