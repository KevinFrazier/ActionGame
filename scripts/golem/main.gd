extends EnemyBase
class_name Golem

@export var move_speed := 1
@export var rotation_speed := .25

@export var target: Node3D
@export var reaction_delay_min := 0.15
@export var reaction_delay_max := 0.35

@onready var anim: AnimationPlayer = $GolemModel/AnimationPlayer
@onready var rightFoot = $GolemModel/Root/Skeleton3D/RightFootAttachment
@onready var reaction_timer :Timer = $ReactionTimer
@onready var commit_timer :Timer = $CommitTimer
@onready var attack_cooldown :Timer = $AttackCooldown
@onready var rotateCooldown: Timer = $RotateCooldownTimer;
@onready var rotateCommit: Timer = $RotateCommitTimer;

var stompRange = 8;
var attackRange = 12;
var sightRange = 400;
enum State {
  IDLE,
  MOVE,
  ROTATE_L,
  ROTATE_R,
  ATTACK_L,
  ATTACK_R,
  STOMP,
  RECOVERY
}

var stateMachine = FSM.new(
  [
    State.IDLE,
    State.MOVE,
    State.ROTATE_L,
    State.ROTATE_R,
    State.ATTACK_L,
    State.ATTACK_R,
    State.STOMP,
    State.RECOVERY
  ],
  State.IDLE, 
  manageStateHelper,
  handleAnimationHelper
);

var attack_timer := 0.0
var use_left_attack := true

func _ready():
  alias = 'Golem'
  super()
  print('_ready -> golem')
  pass
func angle_aligned(angle: float) -> bool:
  return abs(angle) < deg_to_rad(45)

func angle_to_target() -> float:
  var to_target: Vector3 = target.global_position - global_position
  to_target.y = 0.0
  to_target = to_target.normalized()

  var forward: Vector3 = global_transform.basis.z
  forward.y = 0.0
  forward = forward.normalized()

  return forward.signed_angle_to(to_target, Vector3.UP)

func manageStateHelper(
  state: int
) -> State:
  var to_target = target.global_position - global_position
  var direction = global_position.direction_to(target.global_position)
  var distance = to_target.length()
  to_target.y = 0
  var in_sight: bool = target.global_position.distance_to(global_position) <= sightRange
  var angle_to_target : float = angle_to_target()
  var attack_ready = attack_cooldown.is_stopped() and commit_timer.is_stopped()
  
   #and (commit_timer <= 0.0)
  var isAnimationFinished: bool = anim && (not anim.is_playing())
  
  #print(State.keys()[state], ' ', in_sight, ' ', attack_ready, ' ', distance, ' ',angle_to_target, ' ', isAnimationFinished)
  match state:
    
    State.IDLE:
      
      if in_sight and attack_ready:
        return State.MOVE
      return State.IDLE

    State.MOVE:
      var rng = randi() % 10;
      
      if (attack_cooldown.is_stopped() and (stompRange <= distance and distance <= attackRange ) and rng < 2):
        attack_cooldown.start(4.9)
      #print('rng: ', rng)
      if not in_sight:
        return State.IDLE
      if attack_cooldown.is_stopped() and distance <= stompRange:
        return State.STOMP
      elif rng < 5 and attack_cooldown.is_stopped() and distance <= attackRange:
        return pick_attack_or_rotate(angle_to_target)
      elif distance <= sightRange and not angle_aligned(angle_to_target):
        if not rotateCooldown.is_stopped():
          return State.MOVE
        return get_rotate_state(angle_to_target);
      move_towards(to_target, _delta)
      
      move_and_slide()
      return State.MOVE

    State.ROTATE_L, State.ROTATE_R:
      #print('rotate: ', angle_aligned(angle_to_target))
      var isRotateCommitted = not rotateCommit.is_stopped()
      if (rotateCommit.is_stopped()):
        rotateCooldown.start(0);
      if distance <= stompRange:
        return State.STOMP
      elif not isRotateCommitted and angle_aligned(angle_to_target):
        return State.IDLE
      else:
        var target_rot := atan2(direction.x, direction.z)
        rotation.y = lerp_angle(rotation.y, target_rot, _delta * rotation_speed)
        #rotate to target  
      
      return state

    State.ATTACK_L, State.ATTACK_R, State.STOMP:
      if isAnimationFinished:
        return State.RECOVERY
      return state

    State.RECOVERY:
      if attack_ready:
        return State.MOVE
      return State.RECOVERY
    
  return State.IDLE

func get_rotate_state(angle:float) -> State:

  rotateCommit.start(0)
  if angle > 0:
    return State.ROTATE_L
  else:
    return State.ROTATE_R
    
func pick_attack_or_rotate(angle: float) -> State:
  if abs(angle) < deg_to_rad(40):
    return pick_attack_side()

  return get_rotate_state(angle)

func pick_attack_side() -> State:
  if randf() < 0.6:
    return State.ATTACK_L
  return State.ATTACK_R

func handleAnimationHelper(next: State) -> void:
  #print('handleAnimationHelper: ', next)
  if not anim: return
  
  match next:
    State.IDLE:
      anim.play("Idle")
    State.MOVE:
      anim.play("Move")
    State.ROTATE_L:
      # no animation, just rotation logic
      anim.play("Idle")
      pass

    State.ROTATE_R:
      anim.play("Idle")
      pass

    State.ATTACK_L:
      anim.play("AttackLeft")

    State.ATTACK_R:
      anim.play("AttackRight")

    State.STOMP:
      anim.play("Stomp")

    State.RECOVERY:
      anim.play("Idle")
  
var _delta : float;
func _physics_process(delta):
  _delta = delta
  stateMachine.manageState()
  
func move_towards(dir: Vector3, delta: float) -> void:
  var desired := dir.normalized() * move_speed
  velocity.x = desired.x
  velocity.z = desired.z
  
  # Face target smoothly
  var target_rot := atan2(dir.x, dir.z)
  rotation.y = lerp_angle(rotation.y, target_rot, _delta * rotation_speed)

func start_reaction_delay() -> void:
  reaction_timer.start(0)

func start_attack_cooldown() -> void:
  attack_cooldown.start(0)

func start_commit_for_state(s: State) -> void:
  match s:
    State.ATTACK_L, State.ATTACK_R:
      commit_timer.start(0)
    State.STOMP:
      commit_timer.start(0)
