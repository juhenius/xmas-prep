class_name HCard
extends Node2D

@export var expanded_scale: Vector2
@export var expanded_position: Vector2
@export var animation_duration: float = 0.4

@onready var front_visuals: Sprite2D = %FrontVisuals
@onready var back_visuals: Sprite2D = %BackVisuals
@onready var expand_button: TextureButton = %Expand

var _original_position: Vector2
var _original_scale: Vector2
var _tween: Tween
var _is_expanded: bool = false

func _ready() -> void:
  _original_position = position
  _original_scale = scale
  _reset_to_closed()

  SignalBus.card_expanded.connect(_handle_card_expanded)
  SignalBus.card_restored.connect(_handle_card_restored)

func set_visuals(texture: Texture2D) -> void:
  front_visuals.texture = texture

func show_card(delay: float = 0.0) -> void:
  _reset_to_closed()

  _tween = create_tween()
  _tween.set_trans(Tween.TRANS_CUBIC)
  _tween.set_ease(Tween.EASE_OUT)

  _tween.tween_interval(delay)

  _tween.parallel().tween_property(self, "scale", Vector2.ONE, animation_duration)
  _tween.parallel().tween_property(self, "modulate:a", 1.0, animation_duration)

  _tween.tween_interval(0.5)

  _tween.tween_property(self, "scale:x", 0.0, animation_duration)

  _tween.tween_callback(func() -> void:
    front_visuals.visible = true
    back_visuals.visible = false
  )

  _tween.tween_property(self, "scale:x", 1.0, animation_duration)

func expand() -> void:
  _reset_to_opened()

  SignalBus.emit_card_expanded(self)

  _is_expanded = true
  _tween = create_tween()
  _tween.set_trans(Tween.TRANS_CUBIC)
  _tween.set_ease(Tween.EASE_OUT)
  _tween.tween_callback(func() -> void: z_index = 10)
  _tween.parallel().tween_property(self, "position", expanded_position, animation_duration)
  _tween.parallel().tween_property(self, "scale", expanded_scale, animation_duration)

func restore() -> void:
  _reset_to_expanded()

  SignalBus.emit_card_restored(self)

  _is_expanded = false
  _tween = create_tween()
  _tween.set_trans(Tween.TRANS_CUBIC)
  _tween.set_ease(Tween.EASE_OUT)
  _tween.parallel().tween_property(self, "position", _original_position, animation_duration)
  _tween.parallel().tween_property(self, "scale", _original_scale, animation_duration)
  _tween.tween_callback(func() -> void: z_index = 0)

func _reset_to_closed() -> void:
  position = _original_position
  scale = Vector2.ZERO
  modulate.a = 0.0
  front_visuals.visible = false
  back_visuals.visible = true
  _is_expanded = false

  if _tween:
    _tween.kill()

func _reset_to_opened() -> void:
  position = _original_position
  scale = Vector2.ONE
  modulate.a = 1.0
  front_visuals.visible = true
  back_visuals.visible = false
  _is_expanded = false

  if _tween:
    _tween.kill()

func _reset_to_expanded() -> void:
  position = expanded_position
  scale = expanded_scale
  modulate.a = 1.0
  front_visuals.visible = true
  back_visuals.visible = false
  _is_expanded = true

  if _tween:
    _tween.kill()

func _on_expand_pressed() -> void:
  if _is_expanded:
    restore()
  else:
    expand()

func _handle_card_expanded(card: HCard) -> void:
  expand_button.visible = card == self

func _handle_card_restored(_card: HCard) -> void:
  expand_button.visible = true
