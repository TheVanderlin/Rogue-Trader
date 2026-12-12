/datum/job/enforcer_sergeant
	title = "Warden"
	department = "Security"
	department_flag = SEC

	total_positions = 1
	spawn_positions = 1
	supervisors = "the head of security"
	selection_color = "#601c1c"
	starting_money = 1800
	access = list(access_restricted, access_eva, access_sec_doors, access_brig, access_restricted_command, access_maint_tunnels, access_medical_command, access_external_airlocks)
	minimal_player_age = 7
	outfit_type = /singleton/hierarchy/outfit/job/security/warden

/datum/job/guardsman
	title = "Detective"
	department = "Security"
	department_flag = SEC
	total_positions = 2
	spawn_positions = 2
	supervisors = "the head of security"
	selection_color = "#601c1c"
	alt_titles = list("Forensic Technician" = /singleton/hierarchy/outfit/job/security/detective/forensic)
	starting_money = 1100
	access = list(access_restricted, access_sec_doors, access_forensics_lockers, access_medical_command, access_maint_tunnels)
	minimal_player_age = 7
	outfit_type = /singleton/hierarchy/outfit/job/security/detective

/datum/job/security
	title = "Security Officer"
	department = "Security"
	department_flag = SEC

	total_positions = 4
	spawn_positions = 4
	supervisors = "the head of security"
	selection_color = "#601c1c"
	alt_titles = list("Junior Officer")
	starting_money = 1200
	access = list(access_restricted, access_eva, access_sec_doors, access_brig, access_maint_tunnels, access_medical_command, access_external_airlocks)
	minimal_player_age = 7
	outfit_type = /singleton/hierarchy/outfit/job/security/officer
