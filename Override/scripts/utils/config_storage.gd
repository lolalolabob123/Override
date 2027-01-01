class_name ConfigStorage
extends RefCounted


static func save_safely(
	config: ConfigFile,
	path: String
) -> Error:
	var temp_path: String = path + ".tmp"

	var error: Error = config.save(temp_path)

	if error != OK:
		return error

	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temp_path),
		ProjectSettings.globalize_path(path)
	)
