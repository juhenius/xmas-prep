extends Node

var path_speed: float = 0.1

@warning_ignore("shadowed_global_identifier")
var seed := 1
var game_started: bool = false
var starts: String = ""
var main_quest_completed: int = 0
var side_quest_completed: int = 0

var cards: Array[Texture2D] = [
  preload("res://art/cards/card_1.PNG"),
  preload("res://art/cards/card_2.PNG"),
  preload("res://art/cards/card_3.PNG"),
  preload("res://art/cards/card_4.PNG"),
  preload("res://art/cards/card_5.PNG"),
  preload("res://art/cards/card_6.PNG"),
  preload("res://art/cards/card_7.PNG"),
  preload("res://art/cards/card_8.PNG"),
  preload("res://art/cards/card_9.PNG"),
  preload("res://art/cards/card_10.PNG"),
  preload("res://art/cards/card_11.PNG"),
  preload("res://art/cards/card_12.PNG"),
  preload("res://art/cards/card_13.PNG"),
  preload("res://art/cards/card_14.PNG"),
  preload("res://art/cards/card_15.PNG"),
  preload("res://art/cards/card_16.PNG"),
  preload("res://art/cards/card_17.PNG"),
  preload("res://art/cards/card_18.PNG"),
  preload("res://art/cards/card_19.PNG"),
  preload("res://art/cards/card_20.PNG"),
  preload("res://art/cards/card_21.PNG"),
  preload("res://art/cards/card_22.PNG"),
  preload("res://art/cards/card_23.PNG"),
  preload("res://art/cards/card_24.PNG"),
]

var main_quest_rewards: Array[Texture2D] = [
  preload("res://art/cards/present_reward.png"),
  preload("res://art/cards/ice_cream_reward.png"),
]

var side_quest_rewards: Array[Texture2D] = [
  preload("res://art/cards/present_reward.png"),
  preload("res://art/cards/candy_reward.png"),
]
