class_name HMain
extends Node2D

@onready var main_quest: HStoryline = %MainQuest
@onready var side_quest: HStoryline = %SideQuest
@onready var encounter_view: HEncounterView = %EncounterView

const START_SIDE_QUEST_AT := 6

func _ready() -> void:
  SignalBus.open_encounter.connect(_handle_open_encounter)
  SignalBus.encounter_completed.connect(_handle_encounter_completed)
  SignalBus.game_state_loaded.connect(_handle_game_state_loaded)

func _start_game() -> void:
  seed(Global.seed)

  var randomized_cards := Global.cards.duplicate()
  randomized_cards.shuffle()

  main_quest.init(randomized_cards.slice(0, 20), Global.main_quest_rewards)
  main_quest.completed = Global.main_quest_completed

  side_quest.init(randomized_cards.slice(20, 24), Global.side_quest_rewards)
  side_quest.completed = Global.side_quest_completed

  if Global.game_started:
    main_quest.set_step(Global.main_quest_completed + 1, false)
    if Global.main_quest_completed >= START_SIDE_QUEST_AT:
      side_quest.set_step(Global.side_quest_completed + 1, false)
    else:
      side_quest.set_step(0, false)
  else:
    main_quest.set_step(0, false)
    side_quest.set_step(0, false)

func _handle_game_state_loaded() -> void:
  _start_game()

func _handle_open_encounter(encounter: HEncounter) -> void:
  var isMainStoryline := main_quest.contains(encounter)
  var title: String
  var action: HEncounterView.Action

  if isMainStoryline:
    title = "Main Quest %d / %d" % [
      main_quest.step_number_of(encounter),
      main_quest.step_count
    ]
    action = (HEncounterView.Action.CLOSE
      if main_quest.is_completed(encounter)
      else HEncounterView.Action.COMPLETE)
  else:
    title = "Side Quest %d / %d" % [
      side_quest.step_number_of(encounter),
      side_quest.step_count
    ]
    action = (HEncounterView.Action.CLOSE
      if side_quest.is_completed(encounter)
      else HEncounterView.Action.COMPLETE)

  encounter_view.open(encounter, title, action)

func _handle_encounter_completed(encounter: HEncounter) -> void:
  var isMainStoryline := main_quest.contains(encounter)

  if isMainStoryline:
    Global.main_quest_completed += 1
    main_quest.completed = Global.main_quest_completed
    main_quest.set_step(main_quest.completed + 1, true)

    if Global.main_quest_completed == START_SIDE_QUEST_AT:
      side_quest.set_step(1, true)
  else:
    Global.side_quest_completed += 1
    side_quest.completed = Global.side_quest_completed
    side_quest.set_step(side_quest.completed + 1, true)

  SignalBus.emit_game_state_updated()
