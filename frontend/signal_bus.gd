extends Node

signal game_state_loaded
signal game_state_updated
signal open_encounter(encounter: HEncounter)
signal encounter_completed(encounter: HEncounter)
signal card_expanded(card: HCard)
signal card_restored(card: HCard)

func emit_game_state_loaded() -> void:
  game_state_loaded.emit()

func emit_game_state_updated() -> void:
  game_state_updated.emit()

func emit_open_encounter(encounter: HEncounter) -> void:
  open_encounter.emit(encounter)

func emit_encounter_completed(encounter: HEncounter) -> void:
  encounter_completed.emit(encounter)

func emit_card_expanded(card: HCard) -> void:
  card_expanded.emit(card)

func emit_card_restored(card: HCard) -> void:
  card_restored.emit(card)
