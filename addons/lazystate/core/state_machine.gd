@icon("../icons/state_machine.png")
class_name LazyStateMachine extends Node

@export var initial_state: LazyState = null

var actor: Node = null

var _state_map: Dictionary = {}
var current_state: LazyState

var _transition_queue: Array[Dictionary] = []
var _is_transitioning: bool = false

func _enter_tree() -> void:
	if not actor:
		actor = owner if owner else get_parent()
	await _setup_states(self, [] as Array[LazyState])

func _ready() -> void:
	if not initial_state:
		for child in get_children():
			if child is LazyState:
				initial_state = child
				push_warning("No initial state set for %s. Falling back to: %s" % [name, child.name])
				break

	if initial_state:
		current_state = initial_state
		var init_path: Array[LazyState] = get_state_path(current_state)

		# avoid the last state so it can be marked as a leaf
		for i in range(init_path.size() - 1):
			set_state_active(init_path[i], true)
			init_path[i]._enter(null, false)
		set_state_active(init_path[-1], true)
		init_path[-1]._enter(null, true)

func _setup_states(root: Node, current_path: Array[LazyState]) -> void:
	var state_context = _get_state_context()
	for child in root.get_children():
		if child is LazyState:
			child.context = state_context
			child.transition_requested.connect(_on_transition_requested)

			set_state_active(child, false)

			var child_path: Array[LazyState] = current_path.duplicate()
			child_path.append(child)

			_state_map[child as LazyState] = child_path

			if child is LazyStateGroup:
				_setup_states(child, child_path)

func set_state_active(state: LazyState, active: bool) -> void:
	var mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	state.process_mode = mode

	state.set_process(active)
	state.set_physics_process(active)
	state.set_process_input(active)
	state.set_process_shortcut_input(active)
	state.set_process_unhandled_input(active)
	state.set_process_unhandled_key_input(active)

func get_state_path(state: LazyState) -> Array[LazyState]:
	return _state_map.get(state, [] as Array[LazyState])

func _on_transition_requested(requester: LazyState, event: String, msg: Variant) -> void:
	_transition_queue.append({
		"requester": requester,
		"event": event,
		"msg": msg
	})

	_is_transitioning = true

	while not _transition_queue.is_empty():
		var current_request: Dictionary = _transition_queue.pop_front()
		var req: LazyState = current_request.requester
		var ev: String = current_request.event
		var message: Variant = current_request.msg

		var active_path := get_state_path(current_state)
		if req not in active_path:
			print_verbose("Ignoring stale transition request from inactive state: %s" % req.name)
			continue

		if not req.transitions.has(ev):
			push_error("%s does not define a transition named %s" % [req.name, ev])
			continue

		var new_state: LazyState = req.transitions[ev]
		var old_crumb: Array[LazyState] = active_path
		var new_crumb: Array[LazyState] = _state_map.get(new_state, [] as Array[LazyState])

		var divergence_index: int = 0
		var min_length: int = mini(old_crumb.size(), new_crumb.size())

		for i in range(min_length):
			if old_crumb[i] != new_crumb[i]:
				break
			divergence_index += 1

		# exit old states
		for i in range(old_crumb.size() - 1, divergence_index - 1, -1):
			await set_state_active(old_crumb[i], false)
			await old_crumb[i]._exit()

		await Engine.get_main_loop().process_frame
		current_state = new_state

		# enter new states
		for i in range(divergence_index, new_crumb.size() - 1):
			await set_state_active(new_crumb[i], true)
			await new_crumb[i]._enter(message, false)
		await set_state_active(new_crumb[-1], true)
		await new_crumb[-1]._enter(message, true)

	if not requester.transitions.has(event):
		push_error("%s does not define a transition named %s" % [requester.name, event])
		return

	var new_state: LazyState = requester.transitions[event]
	var old_crumb: Array[LazyState] = get_state_path(current_state)
	var new_crumb: Array[LazyState] = _state_map.get(new_state, [] as Array[LazyState])

	var divergence_index: int = 0
	var min_length: int = mini(old_crumb.size(), new_crumb.size())

	for i in range(min_length):
		if old_crumb[i] != new_crumb[i]:
			break
		divergence_index += 1

	# exit old states
	for i in range(old_crumb.size() - 1, divergence_index - 1, -1):
		await set_state_active(old_crumb[i], false)
		await old_crumb[i]._exit()

	#await Engine.get_main_loop().process_frame
	current_state = new_state

	# enter new states
	for i in range(divergence_index, new_crumb.size() - 1):
		await set_state_active(new_crumb[i], true)
		await new_crumb[i]._enter(msg, false)
	await set_state_active(new_crumb[-1], true)
	await new_crumb[-1]._enter(msg, true)

	_is_transitioning = false

## Constructs a one-time static context payload for the states in the tree during initialization.
func _get_state_context() -> Dictionary:
	return {
		"machine": self,
		"actor": actor
	}
