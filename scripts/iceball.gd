@tool
extends Node3D


@export var rotateAxis = Vector3.UP;
@export var rotateSpeed := .025;
func _ready():
  pass

func _process(delta: float):

  rotate(rotateAxis, rotateSpeed);
  pass
