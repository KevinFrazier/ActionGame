extends Area3D
class_name HitBox

@export var damage := 10;

var collisions: Array[CollisionShape3D]= []

@onready var collisionShape := $CollisionShape3D;


@export var isCollisionEnabled := false:
  set(value):
      isCollisionEnabled = value
      if (not collisions.is_empty()):
        for col in collisions:
          col.disabled = !value

func _ready():
  for child in get_children():
    if child is CollisionShape3D:
      collisions.append(child)
      
func _on_body_entered(body: Node3D) -> void:
  #print('hitBox -> body: ', body)
  #print('hitBox -> self: ', get_parent())
  if body is EnemyBase:
    body.healthComponent.damage(damage)
  if body is PlayerCharacter:
    body.health_component.damage(damage)
  pass # Replace with function body.
