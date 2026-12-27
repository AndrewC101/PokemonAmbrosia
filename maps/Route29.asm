	object_const_def
	const ROUTE29_COOLTRAINER_M1
	const ROUTE29_YOUNGSTER
	const ROUTE29_TEACHER1
	const ROUTE29_FRUIT_TREE
	const ROUTE29_FISHER
	const ROUTE29_COOLTRAINER_M2
	const ROUTE29_TUSCANY
	const ROUTE29_POKE_BALL
	const ROUTE29_FIELDMON_1
	const ROUTE29_FIELDMON_3
	const ROUTE29_FIELDMON_4
	const ROUTE29_FIELDMON_5
	const ROUTE29_FIELDMON_6
	;const ROUTE29_FIELDMON_7
	const ROUTE29_FIELDMON_8
	const ROUTE29_FIELDMON_9
	const ROUTE29_FIELDMON_10

Route29_MapScripts:
	def_scene_scripts
	scene_script Route29Noop1Scene, SCENE_ROUTE29_NOOP
	scene_script Route29Noop2Scene, SCENE_ROUTE29_CATCH_TUTORIAL

	def_callbacks
	callback MAPCALLBACK_OBJECTS, Route29TuscanyCallback

Route29Noop1Scene:
	end

Route29Noop2Scene:
	end

Route29TuscanyCallback:
; Pokemon which always appear
    appear ROUTE29_FIELDMON_1
    appear ROUTE29_FIELDMON_4
    appear ROUTE29_FIELDMON_5
    appear ROUTE29_FIELDMON_6
    ;appear ROUTE29_FIELDMON_7
    appear ROUTE29_FIELDMON_9
    appear ROUTE29_FIELDMON_10

; Pokemon that sometimes appear
    random 5
    ifequal 1, .spawn8
    disappear ROUTE29_FIELDMON_8
    sjump .checkNight
.spawn8
    appear ROUTE29_FIELDMON_8

.checkNight
; Pokemon that only appear at night
    checktime NITE
	iffalse .tuscany

;    random 2
;    ifequal 1, .spawn2
;    disappear ROUTE29_FIELDMON_2
;    sjump .mon3
;.spawn2
;    appear ROUTE29_FIELDMON_2

.mon3
    random 6
    ifequal 1, .spawn3
    disappear ROUTE29_FIELDMON_3
    sjump .tuscany
.spawn3
    appear ROUTE29_FIELDMON_3

; Pokemon that don't appear at night
    ;disappear ROUTE29_FIELDMON_7

.tuscany
	checkflag ENGINE_ZEPHYRBADGE
	iftrue .DoesTuscanyAppear

.TuscanyDisappears:
	disappear ROUTE29_TUSCANY
	endcallback

.DoesTuscanyAppear:
	readvar VAR_WEEKDAY
	ifnotequal TUESDAY, .TuscanyDisappears
	appear ROUTE29_TUSCANY
	endcallback

Route29Tutorial1:
    setscene SCENE_ROUTE29_NOOP
    checkitem REPULSOR
    iftrue .end
	turnobject ROUTE29_COOLTRAINER_M1, UP
	showemote EMOTE_SHOCK, ROUTE29_COOLTRAINER_M1, 15
	applymovement ROUTE29_COOLTRAINER_M1, DudeMovementData1a
	turnobject PLAYER, LEFT
	setevent EVENT_DUDE_TALKED_TO_YOU
	opentext
	writetext CatchingTutorialIntroText
	closetext
	applymovement ROUTE29_COOLTRAINER_M1, DudeMovementData1b
.end
	setevent EVENT_LEARNED_TO_CATCH_POKEMON
	end

Route29Tutorial2:
    setscene SCENE_ROUTE29_NOOP
    checkitem REPULSOR
    iftrue .end
	turnobject ROUTE29_COOLTRAINER_M1, UP
	showemote EMOTE_SHOCK, ROUTE29_COOLTRAINER_M1, 15
	applymovement ROUTE29_COOLTRAINER_M1, DudeMovementData2a
	turnobject PLAYER, LEFT
	setevent EVENT_DUDE_TALKED_TO_YOU
	opentext
	writetext CatchingTutorialIntroText
	closetext
	applymovement ROUTE29_COOLTRAINER_M1, DudeMovementData2b
.end
	setevent EVENT_LEARNED_TO_CATCH_POKEMON
	end

CatchingTutorialDudeScript:
    readmem wNewGamePlus
    ifequal 1, .ngp
    jumptextfaceplayer DifficultyModeExplanationText
 .ngp
    jumptextfaceplayer DifficultyModeExplanationNGPText

DifficultyModeExplanationText:
	text "The Difficulty"
	line "setting in the"
	cont "Option menu"
	cont "changes how tough"
	cont "your adventure is."
	para "Easy is a"
	line "lighthearted"
	cont "experience that"
	cont "still requires"
	cont "occasional"
	cont "engagement."
	para "Hard is an intense"
	line "and focused"
	cont "experience"
	cont "intended for those"
	cont "with some prior"
	cont "knowledge."
	para "Normal is a"
	line "balanced"
	cont "experience that"
	cont "starts out easy"
	cont "and gradually"
	cont "intensifies, being"
	cont "equal to Hard mode"
	cont "by the postgame."
	done

DifficultyModeExplanationNGPText:
	text "This isn't your"
	line "first adventure."
	para "The world has"
	line "changed."
	para "Hard mode is the"
	line "only difficulty"
	cont "that offers a"
	cont "unique experience"
	cont "here."
	para "Easy and Normal"
	line "will both be"
	cont "trivial and"
	cont "boring."
	done


Route29YoungsterScript:
	jumptextfaceplayer Route29YoungsterText

Route29TeacherScript:
	jumptextfaceplayer Route29TeacherText

Route29FisherScript:
	jumptextfaceplayer Route29FisherText

Route29CooltrainerMScript:
	faceplayer
	opentext
	checktime DAY
	iftrue .day_morn
	checktime NITE
	iftrue .nite
.day_morn
	writetext Route29CooltrainerMText_WaitingForNight
	waitbutton
	closetext
	end

.nite
	writetext Route29CooltrainerMText_WaitingForMorning
	waitbutton
	closetext
	end

TuscanyScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_PINK_BOW_FROM_TUSCANY
	iftrue TuscanyTuesdayScript
	readvar VAR_WEEKDAY
	ifnotequal TUESDAY, TuscanyNotTuesdayScript
	checkevent EVENT_MET_TUSCANY_OF_TUESDAY
	iftrue .MetTuscany
	writetext MeetTuscanyText
	promptbutton
	setevent EVENT_MET_TUSCANY_OF_TUESDAY
.MetTuscany:
	writetext TuscanyGivesGiftText
	promptbutton
	verbosegiveitem PINK_BOW
	iffalse TuscanyDoneScript
	setevent EVENT_GOT_PINK_BOW_FROM_TUSCANY
	writetext TuscanyGaveGiftText
	waitbutton
	closetext
	end

TuscanyTuesdayScript:
	writetext TuscanyTuesdayText
	waitbutton
TuscanyDoneScript:
	closetext
	end

TuscanyNotTuesdayScript:
	writetext TuscanyNotTuesdayText
	waitbutton
	closetext
	end

Route29Sign1:
	jumptext Route29Sign1Text

Route29Sign2:
	jumptext Route29Sign2Text

Route29FruitTree:
	fruittree FRUITTREE_ROUTE_29

Route29Potion:
	itemball POTION

DudeMovementData1a:
	step UP
	step UP
	step RIGHT
	step RIGHT
	step_end

DudeMovementData2a:
	step UP
	step RIGHT
	step RIGHT
	step_end

DudeMovementData1b:
	step LEFT
	step LEFT
	step DOWN
	step DOWN
	step_end

DudeMovementData2b:
	step LEFT
	step LEFT
	step DOWN
	step_end

CatchingTutorialIntroText:
	text "I've seen you a"
	line "couple times."

	para "Are #mon"
	line "giving you trouble"
	cont "by always popping"
	cont "up?"

	para "A Repulsor will"
	line "keep weak ones"
	cont "away for good."

	para "There is a woman"
	line "in New Bark Town"
	cont "who has one."
	done

CatchingTutorialDebriefText:
	text "When you're"
	line "outside you never"
	cont "know what the"
	cont "weather will be."
	para "It could be sunny"
	line "or raining or it"
	cont "could be mild."
	para "It's random and"
	line "seems to change"
	cont "when you enter an"
	cont "area."
	done

Route29YoungsterText:
	text "You can speed"
	line "thing up a lot"
	cont "with the right"
	cont "options."
	para "The Speed menu at"
	line "the bottom of the"
	cont "pause screen can"
	cont "let you go much"
	cont "faster in and"
	cont "out of battle."
	para "The Battle Text"
	line "Option can let you"
	cont "skip most battle"
	cont "text when set to"
	cont "minimum."
	para "You can turn off"
	line "attack animations"
	cont "with Battle Anim"
	cont "for even faster"
	cont "battles if you"
	cont "want."
	done

Route29TeacherText:
	text "You can see"
	line "details of your"
	cont "#mon moves in"
	cont "the Moves option"
	cont "in the menu."
	para "Atk is the moves"
	line "power, ACC is its"
	cont "percent accuracy"
	cont "and Eff is the"
	cont "percent chance of"
	cont "its effect"
	cont "occurring."
	done

Route29FisherText:
	text "Some people talk"
	line "so slowly!"

	para "You can change"
	line "text speed in the"
	cont "Options menu."

	para "There is a new"
	line "Option for instant"
	cont "text called INST."

	para "Great when you're"
	line "impatient like me!"
	done

Route29CooltrainerMText_WaitingForNight:
	text "Watch out!"
	para "There is a rabid"
	line "Raticate out"
	cont "there, it nearly"
	cont "got me."
	para "I'm too afraid to"
	line "leave."
	done

Route29CooltrainerMText_WaitingForMorning:
	text "Get down!"
	para "There is a huge"
	line "violent Ursaring"
	cont "around here at"
	cont "night."
	para "Don't bother"
	line "playing dead, it"
	cont "doesn't work!"
	done

MeetTuscanyText:
	text "Tuscany: I do"
	line "believe that this"

	para "is the first time"
	line "we've met?"

	para "Please allow me to"
	line "introduce myself."

	para "I am Tuscany of"
	line "Tuesday."
	done

TuscanyGivesGiftText:
	text "By way of intro-"
	line "duction, please"

	para "accept this gift,"
	line "a Pink Bow."
	done

TuscanyGaveGiftText:
	text "Tuscany: Wouldn't"
	line "you agree that it"
	cont "is most adorable?"

	para "It strengthens"
	line "normal-type moves."

	para "I am certain it"
	line "will be of use."
	done

TuscanyTuesdayText:
	text "Tuscany: Have you"
	line "met Monica, my"
	cont "older sister?"

	para "Or my younger"
	line "brother, Wesley?"

	para "I am the second of"
	line "seven children."
	done

TuscanyNotTuesdayText:
	text "Tuscany: Today is"
	line "not Tuesday. That"
	cont "is unfortunate…"
	done

Route29Sign1Text:
	text "Route 29"

	para "Cherrygrove City -"
	line "New Bark Town"
	done

Route29Sign2Text:
	text "Route 29"

	para "Cherrygrove City -"
	line "New Bark Town"
	done
	
Route29FieldMon1Script:
	faceplayer
	cry RATICATE
	loadwildmon RATICATE, 12
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_1
	disappear ROUTE29_FIELDMON_1
	end
    
Route29FieldMon3Script:
	faceplayer
	cry URSARING
	loadwildmon URSARING, 31
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_3
	disappear ROUTE29_FIELDMON_3
	end

Route29PokemonAttacksText:
	text "Wild #mon"
	line "attacks!"
	done
	
Route29FieldMon4Script:
	faceplayer
	cry BUNEARY
	pause 15
	loadwildmon BUNEARY, 6
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_4
	disappear ROUTE29_FIELDMON_4
	end

Route29FieldMon5Script:
	faceplayer
	cry NIDORAN_M
	pause 15
	loadwildmon NIDORAN_M, 6
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_5
	disappear ROUTE29_FIELDMON_5
	end

Route29FieldMon6Script:
	faceplayer
	cry CLEFAIRY
	pause 15
	loadwildmon CLEFAIRY, 5
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_6
	disappear ROUTE29_FIELDMON_6
	end
	
;Route29FieldMon7Script:
;	faceplayer
;	cry JOLTIK
;	pause 15
;	loadwildmon JOLTIK, 7
;	startbattle
;	reloadmapafterbattle
;	setevent EVENT_FIELD_MON_7
;	disappear ROUTE29_FIELDMON_7
;	end

Route29FieldMon8Script:
	faceplayer
	cry RIOLU
	pause 15
	loadwildmon RIOLU, 8
	loadvar VAR_BATTLETYPE, BATTLETYPE_SHINY
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_8
	disappear ROUTE29_FIELDMON_8
	end

Route29FieldMon9Script:
	faceplayer
	cry NIDORAN_F
	pause 15
	loadwildmon NIDORAN_F, 6
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_9
	disappear ROUTE29_FIELDMON_9
	end

Route29FieldMon10Script:
	faceplayer
	cry CHIKORITA
	pause 15
	loadwildmon CHIKORITA, 5
	startbattle
	reloadmapafterbattle
	setevent EVENT_FIELD_MON_10
	disappear ROUTE29_FIELDMON_10
	end

Route29_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 27,  1, ROUTE_29_ROUTE_46_GATE, 3

	def_coord_events
	coord_event 53, 16, SCENE_ROUTE29_CATCH_TUTORIAL, Route29Tutorial1
	coord_event 53, 17, SCENE_ROUTE29_CATCH_TUTORIAL, Route29Tutorial2

	def_bg_events
	bg_event 51, 15, BGEVENT_READ, Route29Sign1
	bg_event  5,  3, BGEVENT_READ, Route29Sign2

	def_object_events
	object_event 50, 18, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CatchingTutorialDudeScript, -1
	object_event 27, 24, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, MAPOBJECT_DARK_SKIN, Route29YoungsterScript, -1
	object_event 15, 19, SPRITE_BEAUTY, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Route29TeacherScript, -1
	object_event 12, 10, SPRITE_FRUIT_TREE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Route29FruitTree, -1
	object_event 24,  5, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Route29FisherScript, -1
	object_event 26, 14, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Route29CooltrainerMScript, -1
	object_event 29, 20, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, TuscanyScript, EVENT_ROUTE_29_TUSCANY_OF_TUESDAY
	object_event 52,  2, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route29Potion, EVENT_ROUTE_29_POTION

	object_event 37, 12, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_WANDER_CHASE, 2, 2, RATICATE, -1, PAL_NPC_DEEP_RED, OBJECTTYPE_SCRIPT, 2, Route29FieldMon1Script, EVENT_FIELD_MON_1
	;object_event 19,  8, SPRITE_BIRD, SPRITEMOVEDATA_WANDER, 2, 2, -1, NITE, PAL_NPC_DEEP_RED, OBJECTTYPE_TRAINER, 2, Route29FieldMon2Script, EVENT_FIELD_MON_2
	object_event 29, 3, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_WANDER_CHASE, 2, 2, URSARING, NITE, PAL_NPC_DEEP_RED, OBJECTTYPE_SCRIPT, 0, Route29FieldMon3Script, EVENT_FIELD_MON_3
	object_event 21, 4, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_MIMIC, 2, 2, BUNEARY, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, Route29FieldMon4Script, EVENT_FIELD_MON_4
	object_event 46, 6, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_PLAYFUL, 2, 2, NIDORAN_M, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Route29FieldMon5Script, EVENT_FIELD_MON_5
	object_event 11, 3, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_WATCH, 2, 2, CLEFAIRY, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, Route29FieldMon6Script, EVENT_FIELD_MON_6
	;object_event  5, 15, SPRITE_MONSTER, SPRITEMOVEDATA_WANDER, 2, 2, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Route29FieldMon7Script, EVENT_FIELD_MON_7
	object_event 52,  4, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_CURIOUS, 2, 2, RIOLU, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, Route29FieldMon8Script, EVENT_FIELD_MON_8
	object_event 32, 23, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_SKITTISH, 2, 2, NIDORAN_F, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, Route29FieldMon9Script, EVENT_FIELD_MON_9
	object_event 47, 15, SPRITE_DYNAMIC_POKEMON, SPRITEMOVEDATA_MON_FORAGE, 2, 2, CHIKORITA, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Route29FieldMon10Script, EVENT_FIELD_MON_10
