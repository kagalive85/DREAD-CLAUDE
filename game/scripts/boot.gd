extends Node
## Runs before everything else. DREAD.exe carries the newest scripts inside itself and takes the rest of the game
## from the DREAD.pck beside it, so an update is one small file. Anything already in the exe wins.
func _init() -> void:
	if not OS.has_feature("template"):
		return
	var p := OS.get_executable_path().get_base_dir().path_join("DREAD.pck")
	if not FileAccess.file_exists(p):
		OS.alert("DREAD.pck is missing. It has to be in the same folder as DREAD.exe.", "DREAD")
		return
	if not ProjectSettings.load_resource_pack(p, false):
		OS.alert("DREAD.pck could not be read. It may be damaged.", "DREAD")
