// Uçan Hamam Böceği — iOS yerel köprüsü: GDExtension giriş noktası.
// HamamIOS sahne seviyesinde kaydedilir ve Engine tekili olarak sunulur:
// GDScript'te Engine.has_singleton("HamamIOS") / Engine.get_singleton("HamamIOS").

#include <gdextension_interface.h>

#include <godot_cpp/classes/engine.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>

#include "hamam_ios.h"

using namespace godot;

static HamamIOS *hamam_ios = nullptr;

void initialize_hamam_ios(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
	GDREGISTER_CLASS(HamamIOS);
	hamam_ios = memnew(HamamIOS);
	Engine::get_singleton()->register_singleton("HamamIOS", hamam_ios);
}

void uninitialize_hamam_ios(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
	if (hamam_ios) {
		Engine::get_singleton()->unregister_singleton("HamamIOS");
		memdelete(hamam_ios);
		hamam_ios = nullptr;
	}
}

extern "C" {
GDExtensionBool GDE_EXPORT hamam_ios_init(GDExtensionInterfaceGetProcAddress p_get_proc_address, const GDExtensionClassLibraryPtr p_library, GDExtensionInitialization *r_initialization) {
	GDExtensionBinding::InitObject init_obj(p_get_proc_address, p_library, r_initialization);
	init_obj.register_initializer(initialize_hamam_ios);
	init_obj.register_terminator(uninitialize_hamam_ios);
	init_obj.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
	return init_obj.init();
}
}
