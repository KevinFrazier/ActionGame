extends Object
class_name FSM

signal stateChanged(from: int, to: int)
# Map of state name -> NodePath (to a child node that extends `State`)
var states: Dictionary[int, int] = {}
var stateTransitionFunctions: Callable;
var currentState: int
var _in_transition := false

#optional Params
var animationHelper: Callable;

func noop(currentState):
  return currentState;
  
func _init(
  _states: Array[int],
  _currentState = null	,
  managedAnimationHelper: Callable = noop,
  handleAnimationHelper: Callable = noop
):
  for s: int in _states:
    states[s] = s
    
  if !_currentState: 
    currentState = _states[0]
  
  stateTransitionFunctions = managedAnimationHelper
  animationHelper = handleAnimationHelper 

func setState(name: int) -> void:
  set_state(name)

func getState() -> int:
  return currentState

func set_state(name: int, data := {}) -> void:
  if not states.has(name): 
    assert(false,"FSM: Unknown state '%s'" % name)
    return
  if currentState == name: 
    return
  if _in_transition: 
    return

  _in_transition = true
  var prev := currentState

  currentState = name
  _in_transition = false
  stateChanged.emit(prev, currentState)

func manageState():
  var nextState = stateTransitionFunctions.call(currentState)
  
  #print('manageState: ', currentState, ' ' , nextState)
  if currentState != nextState:
    animationHelper.call(nextState);
    currentState = nextState
