@tool
extends Node3D

@export var color1: Color = Color.WHITE
@export var color2: Color = Color.BLUE

@onready var shaderMaterial: ShaderMaterial = $MeshInstance3D.material_override
func _ready():
  shaderMaterial.set_shader_parameter("color", color1)
  shaderMaterial.set_shader_parameter("color2", color2)
  pass

