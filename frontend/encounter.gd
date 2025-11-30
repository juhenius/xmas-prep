class_name HEncounter
extends Node2D

enum EncounterState {
  LOCKED,
  UNLOCKED,
  COMPLETED,
}

@export var location: float

@onready var unlocked: Sprite2D = %Unlocked
@onready var locked: Sprite2D = %Locked
@onready var completed: Sprite2D = %Completed

var card1: Texture2D
var card2: Texture2D

var _state: EncounterState
var state: EncounterState = EncounterState.LOCKED:
  get:
    return _state
  set(value):
    _state = value
    locked.visible = value == EncounterState.LOCKED
    unlocked.visible = value == EncounterState.UNLOCKED
    completed.visible = value == EncounterState.COMPLETED

func _on_texture_button_pressed() -> void:
  if state != EncounterState.LOCKED:
    SignalBus.emit_open_encounter(self)
