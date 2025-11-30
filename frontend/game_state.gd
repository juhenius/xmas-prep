class_name HGameState
extends Node2D

@onready var get_game_state: HTTPRequest = $GetGameState
@onready var save_game_state: HTTPRequest = $SaveGameState
@onready var password: LineEdit = %Password
@onready var password_view: Control = %PasswordView

@onready var starts_view: Control = %StartsView
@onready var game_starts_label: Label = %GameStartsLabel


var host: String:
  get:
    if OS.has_feature("web"):
      return "https://example.com"
    return "http://localhost:3000"

var apikey: String = ""

func _ready() -> void:
  get_game_state.request_completed.connect(_on_get_game_state)
  save_game_state.request_completed.connect(_on_save_game_state)
  SignalBus.game_state_updated.connect(_handle_game_state_update)
  password_view.visible = true
  starts_view.visible = false
  _try_read_apikey()

func _get_game_state() -> void:
  var headers := ["x-api-key: %s" % apikey]
  get_game_state.request("%s/game-state" % host, headers)

func _save_game_state() -> void:
  var headers := ["x-api-key: %s" % apikey, "Content-Type: application/json"]
  var data := JSON.stringify(GameState.from_global().to_dto())
  save_game_state.request("%s/game-state" % host, headers, HTTPClient.METHOD_POST, data)

func _on_get_game_state(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
  if response_code == 401:
    clear_apikey()
    return

  var json: Variant = JSON.parse_string(body.get_string_from_utf8())
  if json is not Dictionary:
    clear_apikey()
    return

  var dto: Dictionary = json
  GameState.from_dto(dto).write_to_global()
  password_view.visible = false

  if not Global.game_started:
    starts_view.visible = true
    game_starts_label.text = format_time(Global.starts)

func _on_save_game_state(_result: int, _response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
  pass

func _handle_game_state_update() -> void:
  _save_game_state()

func set_apikey(key: String) -> void:
  apikey = key
  save_apikey(apikey)
  _get_game_state()

func clear_apikey() -> void:
  password_view.visible = true
  apikey = ""
  save_apikey("")

func _try_read_apikey() -> void:
  var key := load_apikey()
  if key != "":
    set_apikey(key)

func _on_submit() -> void:
  set_apikey(password.text)

func _on_keyboard_submit(_new_text: String) -> void:
  set_apikey(password.text)

func save_apikey(value: String) -> void:
  if OS.has_feature("web"):
    JavaScriptBridge.eval("localStorage.setItem('apikey', '" + value.c_escape() + "');")
  else:
    var file := FileAccess.open("user://apikey.txt", FileAccess.WRITE)
    file.store_string(value)
    file.close()

func load_apikey() -> String:
  if OS.has_feature("web"):
    var result: Variant= JavaScriptBridge.eval("localStorage.getItem('apikey');")
    return result if result != null else ""
  elif FileAccess.file_exists("user://apikey.txt"):
    var file := FileAccess.open("user://apikey.txt", FileAccess.READ)
    var text := file.get_as_text()
    file.close()
    return text
  return ""

func format_time(value: String) -> String:
  var timezone := Time.get_time_zone_from_system()
  var offset: int = timezone["bias"] * 60
  var unix := Time.get_unix_time_from_datetime_string(value)
  var dict := Time.get_datetime_dict_from_unix_time(unix + offset)
  return "%d.%d.%d" % [dict["day"], dict["month"], dict["year"]]

class GameState extends RefCounted:
  var started: bool
  var starts: String
  var main: int
  var side: int

  func write_to_global() -> void:
    Global.game_started = started
    Global.starts = starts
    Global.main_quest_completed = main
    Global.side_quest_completed = side
    SignalBus.emit_game_state_loaded()

  func to_dto() -> Dictionary:
    return {
      "started": started,
      "main": main,
      "side": side,
    }

  static func from_global() -> GameState:
    var result := GameState.new()
    result.started = Global.game_started
    result.main = Global.main_quest_completed
    result.side = Global.side_quest_completed
    return result

  static func from_dto(data: Dictionary) -> GameState:
    var result := GameState.new()
    result.started = data.get("started", false)
    result.starts = data.get("starts", "")
    result.main = get_int(data, "main", 0)
    result.side = get_int(data, "side", 0)
    return result

  static func get_int(data: Dictionary, key: String, default: int) -> int:
    var value: Variant = data.get(key, default)
    return value
