class_name SafeSave
extends RefCounted

## 1.4.8: Kayıt dosyaları yarım yazılamaz, bozulursa yedekten döner.
## Yazma: önce "<dosya>.yeni" yazılır, sonra tek adımda asıl dosyanın yerine taşınır.
## Uygulama yazarken kapatılırsa (güncelleme, pil, sistem) eski dosya olduğu gibi kalır.
## Açılışta (Boot): dosya sağlamsa "<dosya>.yedek" yenilenir; yok, boş ya da okunamıyorsa yedekten geri gelir.

const NEW_EXT: String = ".yeni"
const BACKUP_EXT: String = ".yedek"


## pass_phrase boşsa düz metin yazar. Başarısızsa asıl dosyaya dokunulmaz.
static func save(cfg: ConfigFile, path: String, pass_phrase: String = "") -> Error:
	var tmp: String = path + NEW_EXT
	var err: Error = cfg.save(tmp) if pass_phrase.is_empty() else cfg.save_encrypted_pass(tmp, pass_phrase)
	if err == OK:
		err = DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_warning("Kayıt yazılamadı (%s): %d" % [path.get_file(), err])
	return err


## Dosya okunuyor ve en az bir bölümü var mı? Şifreli dosyada eski düz metin kayıt da geçerlidir.
static func is_healthy(path: String, pass_phrase: String = "") -> bool:
	if not FileAccess.file_exists(path):
		return false
	var cfg: ConfigFile = ConfigFile.new()
	if not pass_phrase.is_empty() and cfg.load_encrypted_pass(path, pass_phrase) == OK:
		return not cfg.get_sections().is_empty()
	cfg = ConfigFile.new()
	return cfg.load(path) == OK and not cfg.get_sections().is_empty()


## Açılışta bir kez. Döner: "saglam", "geri_yuklendi", "yok" (yeni oyuncu) ya da "kayip" (yedek de yok).
static func protect(path: String, pass_phrase: String = "") -> String:
	var backup: String = path + BACKUP_EXT
	if is_healthy(path, pass_phrase):
		var tmp: String = backup + NEW_EXT
		if DirAccess.copy_absolute(path, tmp) == OK:
			DirAccess.rename_absolute(tmp, backup)
		return "saglam"
	var existed: bool = FileAccess.file_exists(path)
	if is_healthy(backup, pass_phrase):
		if existed:
			SaveMigration.backup_unreadable(path)
		if DirAccess.copy_absolute(backup, path + NEW_EXT) == OK and DirAccess.rename_absolute(path + NEW_EXT, path) == OK:
			return "geri_yuklendi"
	return "kayip" if existed else "yok"
