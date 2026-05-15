@icon("../icons/state.png")
class_name LazyState extends Node

## Emitted when the state wants to trigger a transition.
## The Machine listens for this and looks up the 'event' in its table.
signal transition_requested(requester: LazyState, event: String, msg: Variant)

@export var transitions: Dictionary[StringName, LazyState]

var context: Dictionary

## Called when this state becomes part of the active branch.
## Since parent and child states run concurrently, this fires for every state
## along the active breadcrumb path from the root down to the leaf.
func _enter(msg: Variant, leaf: bool) -> void:
	pass

func _exit() -> void:
	pass

func dispatch(event: String, msg: Variant = null) -> void:
	transition_requested.emit(self, event, msg)
