/datum/job/magos_biologis
	title = "Magos Biologis"
	head_position = 1
	department = "Medical"
	department_flag = MED|COM

	total_positions = 1
	spawn_positions = 1
	supervisors = "the captain"
	selection_color = "#026865"
	req_admin_notify = 1
	starting_money = 2500
	access = list(access_medical, access_medical_equip, access_medical_command, access_bridge, access_heads,
			access_chemistry, access_virology, access_cmo, access_surgery, access_RC_announce,
			access_keycard_auth, access_sec_doors, access_psychiatrist, access_eva, access_maint_tunnels, access_external_airlocks)

	minimal_player_age = 14
	ideal_character_age = 50
	outfit_type = /singleton/hierarchy/outfit/job/medical/cmo

/datum/job/medicae
	title = "Medical Doctor"
	department = "Medical"
	department_flag = MED

	minimal_player_age = 3
	total_positions = 5
	spawn_positions = 3
	supervisors = "the chief medical officer"
	selection_color = "#013d3b"
	starting_money = 1600
	access = list(access_medical, access_medical_equip, access_medical_command, access_surgery, access_chemistry, access_virology)
	alt_titles = list(
		"Surgeon" = /singleton/hierarchy/outfit/job/medical/doctor/surgeon,
		"Emergency Physician" = /singleton/hierarchy/outfit/job/medical/doctor/emergency_physician,
		"Nurse" = /singleton/hierarchy/outfit/job/medical/doctor/nurse,
		"Virologist" = /singleton/hierarchy/outfit/job/medical/doctor/virologist)
	outfit_type = /singleton/hierarchy/outfit/job/medical/doctor

//Chemist is a medical job damnit	//YEAH FUCK YOU SCIENCE	-Pete	//Guys, behave -Erro
/datum/job/pharmacologis
	title = "Pharmacist"
	department = "Medical"
	department_flag = MED

	minimal_player_age = 7
	total_positions = 2
	spawn_positions = 2
	supervisors = "the chief medical officer"
	selection_color = "#013d3b"
	starting_money = 1600
	access = list(access_medical, access_medical_equip, access_medical_command, access_surgery, access_chemistry, access_virology)
	outfit_type = /singleton/hierarchy/outfit/job/medical/chemist

/datum/job/geneticist
	title = "Geneticist"
	department = "Medical"
	department_flag = MED

	total_positions = 0
	spawn_positions = 0
	minimal_player_age = 7
	supervisors = "the Chief Medical Officer and Chief Science Officer"
	selection_color = "#013d3b"
	starting_money = 1800
	access = list(access_medical, access_medical_command, access_surgery, access_chemistry, access_virology, access_research)
	outfit_type = /singleton/hierarchy/outfit/job/medical/geneticist

/datum/job/rogue_guest
	title = "Psychiatrist"
	department = "Medical"
	department_flag = MED

	total_positions = 1
	spawn_positions = 1
	starting_money = 1500
	minimal_player_age = 3
	supervisors = "the chief medical officer"
	selection_color = "#013d3b"
	access = list(access_medical, access_medical_equip, access_medical_command, access_surgery, access_chemistry, access_virology, access_psychiatrist)
	outfit_type = /singleton/hierarchy/outfit/job/medical/psychiatrist

/datum/job/Paramedic
	title = "Paramedic"
	department = "Medical"
	department_flag = MED

	total_positions = 2
	spawn_positions = 2
	supervisors = "the chief medical officer"
	selection_color = "#013d3b"
	starting_money = 1200
	minimal_player_age = 7
	access = list(access_medical, access_medical_equip, access_medical_command, access_surgery, access_chemistry, access_virology, access_eva, access_maint_tunnels, access_external_airlocks, access_psychiatrist)
	alt_titles = list("Emergency Medical Technician" = /singleton/hierarchy/outfit/job/medical/paramedic/emt)
	outfit_type = /singleton/hierarchy/outfit/job/medical/paramedic
