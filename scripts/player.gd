extends CharacterBody3D
class_name PlayerCharacter

enum STATES {
  IDLE,
  RUN_FORWARD,
  RUN_BACK,
  RUN_LEFT,
  RUN_RIGHT,
  SHEATH,
  UNSHEATH,
  ATTACK_COMBO,
  ATTACK_COMBO_2,
  MAGIC,
  MAGIC_CHANNEL,
  MAGIC_END
}

var STATE_TO_ANIMATION = {
  STATES.IDLE: 'idle',
  STATES.RUN_FORWARD: 'running_forward',
  STATES.RUN_BACK: 'running_back',
  STATES.RUN_LEFT: 'running_left',
  STATES.RUN_RIGHT: 'running_right',
  STATES.SHEATH: 'sheath',
  STATES.UNSHEATH: 'unsheath',
  STATES.ATTACK_COMBO: 'attack-combo-1',
  STATES.ATTACK_COMBO_2: 'attack-combo-2',
  STATES.MAGIC: 'magic-2-hand',
  STATES.MAGIC_CHANNEL: 'magic-2-hand-channel',
  STATES.MAGIC_END: 'magic-2-hand-channel-end',
}

enum CAMERA_MODE {
  FIRST_PERSON,
  THIRD_PERSON
}

var stateMachine: FSM = FSM.new([
  STATES.IDLE,
  STATES.RUN_FORWARD,
  STATES.RUN_BACK,
  STATES.RUN_LEFT,
  STATES.RUN_RIGHT,
  STATES.SHEATH,
  STATES.UNSHEATH,
  STATES.ATTACK_COMBO,
  STATES.ATTACK_COMBO_2,
  STATES.MAGIC,
  STATES.MAGIC_CHANNEL,
  STATES.MAGIC_END
])

@onready var health_component: GodotParadiseHealthComponent = $Health;
@onready var stamina_component: GodotParadiseHealthComponent = $Stamina;
@export var healthBar: HealthBar;
@export var staminaBar: HealthBar;

#camera
@export var pivot_target: Node3D = self
@export var mouse_sensitivity := 0.003
@onready var camera = $CharacterModel/Main/Path3D/PathFollow3D/Camera3D
@onready var cameraAnimationPlayer: AnimationPlayer = $CharacterModel/Path3D/PathFollow3D/Camera3D/CameraAnimations
@onready var camera_path = $CharacterModel/Main/Path3D/PathFollow3D
@onready var camera_pivot = $CameraPivot
@onready var camera_pivot_first_person = $CameraFirstPerson
var camera_mode: CAMERA_MODE = CAMERA_MODE.THIRD_PERSON

#animation
@onready var animation_player: AnimationPlayer = $CharacterModel/AnimationPlayer;

#gameplay stataes
var speed := 4.0
var canMove := true
var isSheathed := true
var isBattleMode := false

func _ready():
  # Capture mouse for look control
  stateMachine.set_state(STATES.IDLE);
  
  moveCamera(camera_mode)
  Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
  
  get_window().connect("focus_entered", _on_focus_entered)
  get_window().connect("focus_exited", _on_focus_exited)
  setupHealthBars()

func _process(delta: float):
  # debug drawing
  # var origin = character.global_position;
  # var offset = Vector3(0,5,0)
  # DebugDraw.draw_line(origin - global_transform.basis.x + offset, origin + global_transform.basis.x + offset, Color.RED)
  # DebugDraw.draw_line(origin - global_transform.basis.y + offset, origin + global_transform.basis.y + offset, Color.GREEN)
  # DebugDraw.draw_line(origin - global_transform.basis.z + offset, origin + global_transform.basis.z + offset, Color.BLUE)


  var inputVec2 = Input.get_vector("moveLeft", "moveRight", "moveForward", "moveBack")

  var forward = -global_transform.basis.z.normalized()
  var right = -global_transform.basis.x.normalized()
  var direction = handleMovement(inputVec2, forward, right)

  handleAnimation(direction, forward, right)
  move_and_slide()

func playAnimation(animation: String):
  var blend_time = 0.2
  animation_player.play(animation, blend_time)
  return animation

func playCameraAnimation(animation: String, enable = false):
  if enable && cameraAnimationPlayer && cameraAnimationPlayer.current_animation != animation:
    cameraAnimationPlayer.play(animation)
  return animation
func handleAnimation(direction: Vector3, forward: Vector3, right: Vector3):
  var nextState = getNextAnimationState(direction, forward, right)
  var hasAnimationChanged = nextState != stateMachine.currentState
  if hasAnimationChanged:
    stateMachine.set_state(nextState)
    playAnimation(STATE_TO_ANIMATION[nextState])

func getAttackAnimations():
  if Input.is_action_just_pressed("attack"):
    if not isSheathed:
      return STATES.ATTACK_COMBO
    return STATES.UNSHEATH
  if Input.is_action_just_pressed("spell1"):
    return STATES.MAGIC
  return 
func getNextAnimationState(direction: Vector3, forward: Vector3, right: Vector3) -> STATES:
  var isAnimationFinished = not animation_player.is_playing()

  match stateMachine.currentState:
    STATES.IDLE:
      canMove = true
      
      if typeof(getAttackAnimations()) == TYPE_INT:
        return getAttackAnimations()

      if canMove:
        var f_dot = direction.dot(forward)
        var r_dot = direction.dot(right)
        var threshold := 0.1
        var abs_f_dot = abs(f_dot)
        var abs_r_dot = abs(r_dot)
        
        if abs_f_dot > abs_r_dot:
          if f_dot > threshold:
            return STATES.RUN_BACK
          elif f_dot < -threshold:
            return STATES.RUN_FORWARD
        else:
          if r_dot < -threshold:
            return STATES.RUN_LEFT
          elif r_dot > threshold:
              return STATES.RUN_RIGHT
    STATES.RUN_FORWARD,STATES.RUN_BACK, STATES.RUN_LEFT, STATES.RUN_RIGHT:
      if typeof(getAttackAnimations()) == TYPE_INT:
        return getAttackAnimations()
      # Use threshold instead of exact zero for better responsiveness
      if direction.length() < 0.1:
        return STATES.IDLE
      
      # Handle diagonal inputs explicitly (same logic as IDLE)
      if direction.y > 0.1 && direction.x > 0.1:  # up and right
        return STATES.RUN_LEFT
      elif direction.y < -0.1 && direction.x < -0.1:  # down and left
        return STATES.RUN_BACK
      elif direction.y < -0.1 && direction.x > 0.1:  # down and right
        return STATES.RUN_BACK
      elif direction.y > 0.1 && direction.x < -0.1:  # up and left
        return STATES.RUN_RIGHT
      # Handle single direction inputs
      else:
        var f_dot = direction.dot(forward)
        var r_dot = direction.dot(right)
        var threshold := 0.1
        var abs_f_dot = abs(f_dot)
        var abs_r_dot = abs(r_dot)
        
        if abs_f_dot > abs_r_dot:
          if f_dot > threshold:
            return STATES.RUN_BACK
          elif f_dot < -threshold:
            return STATES.RUN_FORWARD
        else:
          if r_dot < -threshold:
            return STATES.RUN_LEFT
          elif r_dot > threshold:
            return STATES.RUN_RIGHT
    STATES.UNSHEATH:
      isSheathed = false
      canMove = false
      if isAnimationFinished:
        return STATES.ATTACK_COMBO
    STATES.SHEATH:
      # isSheathed = true
      canMove = false
      if isAnimationFinished:
        return STATES.IDLE
    STATES.ATTACK_COMBO:
      canMove = false
      playCameraAnimation('camera_attack_combo')
      const window = .25; # last 50% of the animation
      if Input.is_action_just_pressed("attack") && animation_player.get_current_animation_position() > (animation_player.get_current_animation_length() - window):
        return STATES.ATTACK_COMBO_2
      elif isAnimationFinished:
        playCameraAnimation('camera_attack_combo_end')
        return STATES.IDLE
    STATES.ATTACK_COMBO_2:
      if isAnimationFinished:
        playCameraAnimation('camera_attack_combo_end')
        return STATES.IDLE
    STATES.MAGIC:
      playCameraAnimation('camera_attack_combo')
      canMove = false
      if Input.is_action_pressed("spell1") && isAnimationFinished:
        return STATES.MAGIC_CHANNEL
      elif isAnimationFinished:
        return STATES.MAGIC_END
    STATES.MAGIC_CHANNEL:
      if !Input.is_action_pressed("spell1") &&isAnimationFinished:
        return STATES.MAGIC_END
    STATES.MAGIC_END:
      if isAnimationFinished:
        playCameraAnimation('camera_attack_combo_end')
        return STATES.IDLE
  return stateMachine.currentState

func handleMovement(inputVec2: Vector2, forward: Vector3, right: Vector3):
  if !canMove:
    velocity = Vector3.ZERO
    return Vector3.ZERO

  var direction = (right * inputVec2.x + forward * inputVec2.y).normalized()

  if direction != Vector3.ZERO:
    velocity = direction * speed
  else:
    velocity = Vector3.ZERO
  
  return direction

# ===== CAMERA =====
func moveCamera(mode: CAMERA_MODE):
  if mode == CAMERA_MODE.THIRD_PERSON:
    camera_pivot = camera_pivot
  else:
    camera_pivot = camera_pivot_first_person
  camera.global_position = camera_pivot.global_position 

func toggleCameraMode():
  camera_mode = CAMERA_MODE.THIRD_PERSON if camera_mode == CAMERA_MODE.FIRST_PERSON else CAMERA_MODE.FIRST_PERSON
  moveCamera(camera_mode)

func handleCameraRotateEvent(event):
  if event is InputEventMouseMotion:

    pivot_target.rotate_y(-event.relative.x * mouse_sensitivity)
    camera_pivot.rotation_degrees.y = clamp(camera_pivot.rotation_degrees.y, -90, 90)
    camera.rotate_x(-event.relative.y * mouse_sensitivity)
    camera.rotation_degrees.x = clamp(camera.rotation_degrees.x, -90, 90)
    camera_pivot.rotation_degrees.x = clamp(camera_pivot.rotation_degrees.x, -90, 90)

# ===== CAMERA END =====


# ===== HEALTH =====
func onDied():
  print('CHARACTER IS DEAD')
  
func setupHealthBars():
  health_component.health_changed.connect(updateHealthBar)
  stamina_component.health_changed.connect(updateStaminaBar)
  health_component.died.connect(onDied)
  if healthBar: healthBar.max_value = health_component.MAX_HEALTH
  if staminaBar: staminaBar.max_value = stamina_component.MAX_HEALTH

func updateHealthBar(amount: int, type: GodotParadiseHealthComponent.TYPES):
  print('updateHealthBar -> amount: ', amount)
  print('updateHealthBar -> type: ', GodotParadiseHealthComponent.TYPES.keys()[type])
  if healthBar: healthBar.update_bar(health_component.CURRENT_HEALTH)

func updateStaminaBar(amount: float, type: GodotParadiseHealthComponent.TYPES):
  if staminaBar: staminaBar.update_bar(stamina_component.CURRENT_HEALTH)
# ===== HEALTH END =====

# ===== INPUT =====
func _on_focus_entered():
  print("focus entered")
  Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_focus_exited():
  print("focus exited")
  Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _input(event):
  if (Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED):
    handleCameraRotateEvent(event)

  if Input.is_action_just_pressed('toggle_camera_mode'):
    toggleCameraMode()

# ===== INPUT END =====
