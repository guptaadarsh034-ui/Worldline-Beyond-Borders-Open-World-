extends Node
const SAVE_PATH := "user://savegame.json"
signal save_completed(success: bool)
signal load_completed(success: bool)

func save_game() -> bool:
    var data: Dictionary = GameManager.get_save_payload()
    data["saved_at_unix"] = int(Time.get_unix_time_from_system())
    var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
    if file == null:
        save_completed.emit(false); return false
    file.store_string(JSON.stringify(data,"\t")); file.close()
    save_completed.emit(true); return true

func load_game() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        load_completed.emit(false); return false
    var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
    if file == null:
        load_completed.emit(false); return false
    var value: Variant = JSON.parse_string(file.get_as_text()); file.close()
    if typeof(value) != TYPE_DICTIONARY:
        load_completed.emit(false); return false
    GameManager.apply_save_payload(value)
    load_completed.emit(true); return true

func delete_save() -> bool:
    if not FileAccess.file_exists(SAVE_PATH): return true
    return DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH)) == OK
