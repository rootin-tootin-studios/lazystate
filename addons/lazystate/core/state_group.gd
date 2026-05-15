## A state used to group states together.
##
## A group has free control to transition to any one of its immediate children.
## As such, if a transition to one of its children does not exist at runtime,
## one will be created under [code]child_name.to_lower()[/code].
@icon("../icons/state_group.png")
class_name LazyStateGroup extends LazyState

func _ready() -> void:
	var transition_states = transitions.values()
	for child in get_children():
		if child is LazyState and child not in transition_states:
			transitions.merge({child.name.to_lower(): child})
