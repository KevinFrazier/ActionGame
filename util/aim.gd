extends Node3D
class_name Aim

@export var AOE: float = 25.0
@export var show_aim := true
@export var aim_high := true

@export var what_to_throw:PackedScene;

@export var spawn_parent: Node3D

@export var throwOwner: Node3D = null
@export var raycast: RayCast3D = null
@export var default_target: Marker3D = null;
var target: Node3D;
var last_target_pos: Vector3
var target_velocity: Vector3
var target_rotation_y: float = 0.0

func _ready():
  if not default_target:
    assert(false, "Default target is not set")

  if not raycast:
    assert(false, "Raycast is not set")

  if not throwOwner:
    assert(false, "Throw owner is not set")

func _physics_process(delta: float) -> void:
  # Draw aim
  if show_aim:
    draw_aim()

  if raycast.is_colliding():
    target = raycast.get_collider()
  else:
    target = default_target

  # print('target: ', target)

func get_forward_direction() -> Vector3:
  return -self.global_transform.basis.z

func do_attack(currentTarget: Node3D) -> void:
    var itemToThrow = what_to_throw.instantiate() as Projectile3D
    if not currentTarget is Node3D:
        push_error("Target is not a Vector3")
        return
    if not itemToThrow:
      push_error('Item is not the correct type')
      return
    #itemToThrow.add_collision_exception_with(throwOwner)
    spawn_parent.add_child(itemToThrow)
    itemToThrow.global_position = raycast.global_position
  
    var target_position = itemToThrow.global_position.direction_to(currentTarget.global_position).normalized()
    var throw_speed = 50.0
    
    itemToThrow.speed = throw_speed
    itemToThrow.direction = target_position
    # itemToThrow.linear_velocity = target_position * throw_speed

func draw_aim() -> void:
  var vel: Vector3 = get_forward_direction()
  vel *= AOE

  var tstep := 0.1 # How much time in each iteration
  var start_pos := raycast.global_position
  var g: float = -ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

  var line_start := start_pos
  var line_end := start_pos
  var colors = [Color.BLACK, Color.BLUE]
  for i in range(1, 51): # from 1 to 5
    var dt := (i * tstep)
    line_end.x = dt * vel.x
    line_end.z = dt * vel.z
    line_end.y = dt * vel.y + (g*dt*dt)/2.0

    line_end += start_pos
    # Draw line 
    DebugDraw.draw_line(line_start, line_end, colors[i%2])
    line_start = line_end


func _input(event):
  if event.is_action_pressed("attack"):
    do_attack(target)
