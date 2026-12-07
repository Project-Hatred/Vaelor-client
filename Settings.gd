extends Node

const CONFIG_PATH = "user://settings.cfg"
var config = ConfigFile.new()

# Значения по умолчанию
var server_url: String = "localhost:8080"

func _ready() -> void:
    load_settings()

func load_settings() -> void:
    var err = config.load(CONFIG_PATH)

    if err == ERR_FILE_NOT_FOUND:
        save_settings()
        return

    elif err != OK:
        push_warning("Не удалось загрузить конфиг (код ошибки: %d)" % err)
        return

    server_url = config.get_value("network", "server_url", server_url)


func save_settings() -> void:
    config.set_value("network", "server_url", server_url)
    config.save(CONFIG_PATH)
