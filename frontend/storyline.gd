class_name HStoryline
extends Node2D

@export var encounters: Array[HEncounter]
@export var rewards: Array[HEncounter]
@export var speed_multiplier: float = 1.0
@onready var path: HPath = $Path

var _completed: int = 0
var _step: int = 0
var _steps: Array[HEncounter]

var progress: float = 0.0:
  get:
    return path.progress
  set(value):
    path.progress = value
    _update_encounter_states()

var completed: int = 0:
  get:
    return _completed
  set(value):
    _completed = value
    _update_encounter_states()

var step_count: int:
  get:
    return len(_steps)

func init(encounter_cards: Array[Texture2D], reward_cards: Array[Texture2D]) -> void:
  assert(len(encounter_cards) == len(encounters) * 2, "Invalid card count for the storyline encounters")
  assert(len(reward_cards) == len(rewards) * 2, "Invalid card count for the storyline rewards")

  for encounter in encounters:
    encounter.card1 = encounter_cards.pop_front()
    encounter.card2 = encounter_cards.pop_front()

  for reward in rewards:
    reward.card1 = reward_cards.pop_front()
    reward.card2 = reward_cards.pop_front()

  _steps = encounters + rewards

func set_step(value: int, animate: bool) -> void:
  _step = value

  if not animate:
    progress = _get_step_location(value)
  else:
    var to := _get_step_location(value)
    var duration: float = abs(progress - to) / Global.path_speed / speed_multiplier
    create_tween().tween_property(self, "progress", to, duration)

func contains(encounter: HEncounter) -> bool:
  return _steps.find(encounter) >= 0

func step_number_of(encounter: HEncounter) -> int:
  return _steps.find(encounter) + 1

func is_completed(encounter: HEncounter) -> bool:
  return step_number_of(encounter) < _step

func _get_step_location(step: int) -> float:
  if step == 0:
    return 0.0
  if step > len(_steps):
    return 1.0
  return _steps[step - 1].location

func _update_encounter_states() -> void:
  var lock_limit := path.progress + path.fade_length
  for i in range(_steps.size()):
    var encounter := _steps[i]
    if encounter.location > lock_limit:
      encounter.state = HEncounter.EncounterState.LOCKED
    elif i < _completed:
      encounter.state = HEncounter.EncounterState.COMPLETED
    elif i == _completed:
      encounter.state = HEncounter.EncounterState.UNLOCKED
    else:
      encounter.state = HEncounter.EncounterState.LOCKED
