/datum/job/assistant
	title = "Assistant"
	department = "Civilian"
	department_flag = CIV

	total_positions = 0
	spawn_positions = 0
	supervisors = "absolutely everyone"
	starting_money = 750
	access = list()
	alt_titles = list("Technical Assistant","Medical Intern","Research Assistant","Visitor")
	outfit_type = /singleton/hierarchy/outfit/job/assistant

/datum/job/assistant/get_access()
	return list()
