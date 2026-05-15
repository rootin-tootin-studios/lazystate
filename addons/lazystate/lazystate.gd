@tool
extends EditorPlugin

var machine_editor = null
var _in_panel = false

func _enter_tree() -> void:
	machine_editor = preload("editor/machine_editor.tscn").instantiate()
	machine_editor.hide()

func _exit_tree() -> void:
	if machine_editor:
		_remove_from_panel()
		machine_editor.queue_free()

func _handles(object: Object) -> bool:
	var can_handle = object is LazyStateMachine or object is LazyStateGroup or object is LazyState

	if can_handle and machine_editor and not _in_panel:
		add_control_to_bottom_panel(machine_editor, "State Machine")
		_in_panel = true
	elif not can_handle and _in_panel:
		_remove_from_panel()
		hide_bottom_panel()

	return can_handle

func _make_visible(visible: bool) -> void:
	if machine_editor and _in_panel:
		if visible:
			make_bottom_panel_item_visible(machine_editor)
		else:
			hide_bottom_panel()

func _edit(object: Object) -> void:
	if not machine_editor or not object: return

	#var target_machine = object if object is LazyStateMachine else _find_parent_machine(object)
	#if target_machine:
		#machine_editor.load_machine(target_machine)

func _remove_from_panel() -> void:
	if machine_editor and _in_panel:
		remove_control_from_bottom_panel(machine_editor)
		_in_panel = false

func _find_parent_machine(node: Node) -> LazyStateMachine:
	var p = node.get_parent()
	while p:
		if p is LazyStateMachine: return p
		p = p.get_parent()
	return null
