extends CharacterBody3D
class_name EnemyBase

# --------------------
# Signals
# --------------------
signal hitEnemy(target)
signal tookDamage(amount, from)
signal died
signal staminaEmpty

@export var healthComponent : GodotParadiseHealthComponent;
@export var staminaComponent : GodotParadiseHealthComponent;

var alias = 'Enemy'
var isDead := false
var isStaggered := false

func _ready():
  print('_ready -> EnemyBase')
  setupComponents()

func setupComponents():
  print('setupComponents')
  healthComponent.died.connect(onDied)
  healthComponent.health_changed.connect(onDamaged)
  staminaComponent.health_changed.connect(onStaminaDepleted)

func onDamaged(amount, type: GodotParadiseHealthComponent.TYPES):
  print('onDamaged: ', alias)
  print('onDamaged: ', amount);
  if isDead or type != GodotParadiseHealthComponent.TYPES.DAMAGE:
    return  
  tookDamage.emit(amount, type)
  isStaggered = true
  onStagger()

func onDied():
  print('onDied')
  isDead = true
  died.emit()
  #queue_free()

func onStaminaDepleted(amount : int):
  if staminaComponent.CURRENT_HEALTH - amount <= 0:
    staminaEmpty.emit()

# --------------------
# Hooks for Children
# --------------------
func _physics_process(delta):
  if isDead:
    return

func onStagger():
  # OPTIONAL OVERRIDE
  pass
