extends Node

signal quest_updated( q : Dictionary )

const QUEST_DATA_LOCATION : String = "res://GUI/quests/"

var quests : Array[ Quest ]
var current_quests : Array


func _ready() -> void:
	gather_quest_data()
	add_quest("Short Quest")
	add_quest("A Long Quest")
	
	# IMPORTANTE: Emitimos una señal vacía o la última para avisar a la UI
	quest_updated.emit( current_quests[-1] ) 
	print("Misiones activas al iniciar: ", current_quests.size())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("test"):
		add_quest( "Short Quest" )
		add_quest( "A Long Quest" )
		
		update_quest( "Short Quest", "Step 1" )
	pass


func gather_quest_data() -> void:
	# Gather all quest resources and add to quests array
	var quest_files : PackedStringArray = DirAccess.get_files_at( QUEST_DATA_LOCATION )
	quests.clear()
	for q in quest_files:
		if q.ends_with(".tres"):
			quests.append( load( QUEST_DATA_LOCATION + q ) as Quest )
	pass


func add_quest( _title : String ) -> void:
	var q : Quest = find_quest_by_title( _title )
	if q == null:
		print("Quest not found")
		return
	
	# Create quest dictionary and add to current_quests
	var quest_dictionary : Dictionary = {
		title = q.title,
		is_complete = false,
		completed_steps = []
	}
	current_quests.append( quest_dictionary )
	
	quest_updated.emit( quest_dictionary )
	print( current_quests )
	pass


func update_quest( _title : String, _step : String ) -> void:
	# Update the status of a quest
	var index : int = get_quest_index_by_title( _title )
	if index == -1:
		print("Quest not active")
		return
	
	var q : Dictionary = current_quests[ index ]
	var quest_resource : Quest = find_quest_by_title( _title )
	
	if _step not in q.completed_steps:
		q.completed_steps.append( _step )
	
	# Check for completion
	if q.completed_steps.size() == quest_resource.steps.size():
		q.is_complete = true
		disperse_quest_rewards( quest_resource )
	
	sort_quests()
	quest_updated.emit( q )
	
	print( q )
	pass


func disperse_quest_rewards( _quest : Quest ) -> void:
	# Give XP and item rewards to player
	print( "Rewards for: ", _quest.title )
	print( "XP: ", _quest.reward_xp )
	for item in _quest.reward_items:
		print( "Item: ", item.item.name, " x", item.quantity )
	pass


# Provide a quest and return the current quest associated with it
func find_quest( _quest : Quest ) -> Dictionary:
	for q in current_quests:
		if q.title == _quest.title:
			return q
	return { title = "not found", is_complete = false, completed_steps = [''] }


# Take title and find associated Quest resource
func find_quest_by_title( _title : String ) -> Quest:
	for q in quests:
		if q.title.to_lower() == _title.to_lower():
			return q
	return null


# Find quest by title name, and return index in Current Quests array
func get_quest_index_by_title( _title : String ) -> int:
	for i in current_quests.size():
		if current_quests[ i ].title.to_lower() == _title.to_lower():
			return i
	return -1


func sort_quests() -> void:
	var completed : Array = []
	var uncompleted : Array = []
	
	for q in current_quests:
		if q.is_complete:
			completed.append( q )
		else:
			uncompleted.append( q )
			
	current_quests = uncompleted + completed
	pass


func is_quest_complete( _title : String ) -> bool:
	var index : int = get_quest_index_by_title( _title )
	if index == -1:
		return false
	return current_quests[ index ].is_complete


func is_step_complete( _title : String, _step : String ) -> bool:
	var index : int = get_quest_index_by_title( _title )
	if index == -1:
		return false
	return _step in current_quests[ index ].completed_steps
