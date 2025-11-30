class_name HPath
extends Line2D

@export var fade_length: float = 0.001

var _progress: float = 0.0
var progress: float = 0.0:
  get:
    return _progress
  set(value):
    var moving_forward := value > _progress
    var index_0 := minf(0.99, value)
    var index_1 := minf(1.0, value + fade_length)
    _progress = value

    if moving_forward:
      gradient.set_offset(1, index_1)
      gradient.set_offset(0, index_0)
    else:
      gradient.set_offset(0, index_0)
      gradient.set_offset(1, index_1)


func _ready() -> void:
  gradient = gradient.duplicate(true)
