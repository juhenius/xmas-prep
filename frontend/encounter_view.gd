class_name HEncounterView
extends Control

enum Action { COMPLETE, CLOSE }

@onready var _left_card: HCard = %LeftCard
@onready var _right_card: HCard = %RightCard
@onready var _encounter_title: Label = %Title
@onready var _action_title: Label = %Action

var _encounter: HEncounter
var _action: Action

func _ready() -> void:
  visible = false

func open(encounter: HEncounter, title: String, action: Action) -> void:
  _encounter = encounter
  _action = action
  _action_title.text = "COMPLETE" if action == Action.COMPLETE else "CLOSE"
  _encounter_title.text = title
  visible = true
  _left_card.set_visuals(encounter.card1)
  _left_card.show_card(0.5)
  _right_card.set_visuals(encounter.card2)
  _right_card.show_card(1.0)

func close() -> void:
  visible = false

func _on_close_pressed() -> void:
  close()

func _on_complete_pressed() -> void:
  if _action == Action.COMPLETE:
    SignalBus.emit_encounter_completed(_encounter)

  close()
