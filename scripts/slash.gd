@tool
extends Node3D
@onready var material := $MeshInstance3D.get_active_material(0) as ShaderMaterial;
@onready var collisionShape := $CollisionShape3D;

@export var progress: float= 0;
@export var isCollisionEnabled := true:
  set(value):
    isCollisionEnabled = value
    if (collisionShape):
      collisionShape.disabled = !isCollisionEnabled;
@export var size := Vector3(1.0, .2, .5):
  set(value):
    size = value
    if (collisionShape):
      var hi: BoxShape3D = collisionShape.shape
      hi.size = value
@export var debug := false:
  set(value):
    debug = value
    if material && debug: material.set_shader_parameter('derive_progress', -1)
    elif material: material.set_shader_parameter('derive_progress', 0)

func _ready():
  if debug: material.set_shader_parameter('derive_progress', -1)
  else: material.set_shader_parameter('derive_progress', 0)
  pass;
  
  
func _process(delta: float):
  material.set_shader_parameter('progress', progress);
  pass;
