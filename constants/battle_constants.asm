; significant level values
DEF MAX_LEVEL EQU 100
DEF MIN_LEVEL EQU 1
DEF EGG_LEVEL EQU 1

; maximum moves known per mon
DEF NUM_MOVES EQU 4

; significant stat values
DEF BASE_STAT_LEVEL EQU 7
DEF MAX_STAT_LEVEL EQU 13

; turns that sleep lasts
DEF REST_SLEEP_TURNS EQU 2
DEF TREEMON_SLEEP_TURNS EQU 7

; default move priority
DEF BASE_PRIORITY EQU 1

; type effectiveness factors, scaled by 10
DEF SUPER_EFFECTIVE    EQU 20
DEF MORE_EFFECTIVE     EQU 15
DEF EFFECTIVE          EQU 10
DEF NOT_VERY_EFFECTIVE EQU 05
DEF NO_EFFECT          EQU 00

; wTypeModifier
DEF EFFECTIVENESS_MASK EQU %01111111
	const_def 7
	shift_const STAB_DAMAGE

; enemy AI behavior
DEF BASE_AI_SWITCH_SCORE EQU 10

; wPlayerStatLevels and wEnemyStatLevels indexes (see wram.asm)
; GetStatName arguments (see data/battle/stat_names.asm)
	const_def
	const ATTACK
	const DEFENSE
	const SPEED
	const SP_ATTACK
	const SP_DEFENSE
	const ACCURACY
	const EVASION
	const ABILITY ; used for BattleCommand_Curse
DEF NUM_LEVEL_STATS EQU const_value

; move struct members (see data/moves/moves.asm)
rsreset
DEF MOVE_ANIM   rb ; 0
DEF MOVE_EFFECT rb ; 1
DEF MOVE_POWER  rb ; 2
DEF MOVE_TYPE   rb ; 3
DEF MOVE_ACC    rb ; 4
DEF MOVE_PP     rb ; 5
DEF MOVE_CHANCE rb ; 6
DEF MOVE_LENGTH EQU _RS

; stat constants
; indexes for:
; - wPlayerStats and wEnemyStats (see wram.asm)
; - party_struct and battle_struct members (see macros/ram.asm)
	const_def 1
	const STAT_HP
	const STAT_ATK
	const STAT_DEF
	const STAT_SPD
	const STAT_SATK
DEF NUM_EXP_STATS EQU const_value - 1
	const STAT_SDEF
DEF NUM_STATS EQU const_value - 1
DEF NUM_BATTLE_STATS EQU NUM_STATS - 1 ; don't count HP

	const_def
	const DOUBLES_PLAYER_LEFT
	const DOUBLES_PLAYER_RIGHT
	const DOUBLES_ENEMY_LEFT
	const DOUBLES_ENEMY_RIGHT
DEF NUM_DOUBLES_SLOTS EQU const_value
DEF PERISH_COUNT_START EQU 4
DEF DOUBLES_ENEMY_SLOT_F EQU 1
DEF DOUBLES_MON_LENGTH EQU 14 + 2 * NUM_MOVES + 2 * NUM_BATTLE_STATS
DEF DOUBLES_BATTLER_LENGTH EQU 101
DEF DOUBLES_BATTLER_EXTRA_LENGTH EQU 21

; stat formula constants
DEF STAT_MIN_NORMAL EQU 5
DEF STAT_MIN_HP EQU 10

DEF MAX_STAT_VALUE EQU 999

; shiny dvs
DEF ATKDEFDV_SHINY_1 EQU $FD
DEF SPDSPCDV_SHINY_1 EQU $FE

DEF ATKDEFDV_SHINY_2 EQU $FC
DEF SPDSPCDV_SHINY_2 EQU $FF

; battle classes (wBattleMode values)
	const_def 1
	const WILD_BATTLE
	const TRAINER_BATTLE

DEF SWITCH_IN_ATTACK_DOWN         EQU 1 << 0
DEF SWITCH_IN_SPECIAL_ATTACK_DOWN EQU 1 << 1
DEF SWITCH_IN_REFLECT             EQU 1 << 2
DEF SWITCH_IN_LIGHT_SCREEN        EQU 1 << 3

	const_def $10
	const SWITCH_IN_IMPOSTER
	const SWITCH_IN_RAIN
	const SWITCH_IN_RAIN_SP_DEF
	const SWITCH_IN_SUN
	const SWITCH_IN_SAND
	const SWITCH_IN_DEFOG
	const SWITCH_IN_HAIL_SEED
	const SWITCH_IN_HAIL
	const SWITCH_IN_TAUNT_SP_DEF
	const SWITCH_IN_TAUNT_SP_ATK
	const SWITCH_IN_TAUNT
	const SWITCH_IN_SPECIAL_ATTACK_UP
	const SWITCH_IN_DEFENSE_UP
	const SWITCH_IN_SUBSTITUTE
	const SWITCH_IN_SPEED_TOXIC_SPIKES
	const SWITCH_IN_SPEED_UP
	const SWITCH_IN_ATTACK_UP
	const SWITCH_IN_HAZE
	const SWITCH_IN_DEFENSE_MODE
	const SWITCH_IN_CURE_SEED
	const SWITCH_IN_LEECH_SEED
	const SWITCH_IN_SPECIAL_DEFENSE_UP
	const SWITCH_IN_EVASION_UP
	const SWITCH_IN_RANDOM_STAT
	const SWITCH_IN_SAFEGUARD_RANDOM_STAT
	const SWITCH_IN_SPIKES
	const SWITCH_IN_STEALTH_ROCK
	const SWITCH_IN_TOXIC_SPIKES
	const SWITCH_IN_TRICK_ROOM
	const SWITCH_IN_SCREEN_BREAK
	const SWITCH_IN_SAFEGUARD
	const SWITCH_IN_NATURAL_CURE
	const SWITCH_IN_PERISH_SONG

; battle types (wBattleType values)
	const_def
;	const BATTLETYPE_DEBUG              ; not used
	const BATTLETYPE_NORMAL             ; nothing special
	const BATTLETYPE_CANLOSE            ; not strictly needed. using reloadmap rather than reloadmapafterbattle does this.
;	const BATTLETYPE_TUTORIAL           ; used for catching tutorial, a lot of code for this small part of game
	const BATTLETYPE_FISH               ; lure ball works better against fished mon, hooked a mon text
	const BATTLETYPE_ROAMING            ; roaming mon (Riakou, Entei) have different structs, keep hp and moves
	const BATTLETYPE_CONTEST            ; use bug contest battle menu, park balls
	const BATTLETYPE_SHINY              ; enemy has shiny dvs
	const BATTLETYPE_TREE               ; enemies in trees, may be asleep at night
	const BATTLETYPE_SUICUNE            ; Suicune plays right music
	const BATTLETYPE_SETNOITEMS         ; can't use items or set mode - no set no items
	const BATTLETYPE_REMATCH            ; no set no items
	const BATTLETYPE_PERFECT            ; enemy has max dvs and you can't escape - 10% chance of shiny dvs (15, 13, 15, 15)
	const BATTLETYPE_PERFECT_ESCAPE     ; enemy has max dvs and you can escape
	const BATTLETYPE_BOSS_BATTLE        ; enemy has max stat exp + no set no items
	const BATTLETYPE_BATTLE_FRONTIER    ; don't gain money/exp on a win, max stat exp + no set no items
	const BATTLETYPE_WEAK_BATTLE        ; enemy has 0 stat exp
	const BATTLETYPE_SUPER_BOSS_BATTLE  ; duplicate of boss battle that also bypasses easy-mode benefits

; BattleVarPairs indexes (see home/battle_vars.asm)
	const_def
	const BATTLE_VARS_SUBSTATUS1
	const BATTLE_VARS_SUBSTATUS2
	const BATTLE_VARS_SUBSTATUS3
	const BATTLE_VARS_SUBSTATUS4
	const BATTLE_VARS_SUBSTATUS5
	const BATTLE_VARS_SUBSTATUS1_OPP
	const BATTLE_VARS_SUBSTATUS2_OPP
	const BATTLE_VARS_SUBSTATUS3_OPP
	const BATTLE_VARS_SUBSTATUS4_OPP
	const BATTLE_VARS_SUBSTATUS5_OPP
	const BATTLE_VARS_STATUS
	const BATTLE_VARS_STATUS_OPP
	const BATTLE_VARS_MOVE_ANIM
	const BATTLE_VARS_MOVE_EFFECT
	const BATTLE_VARS_MOVE_POWER
	const BATTLE_VARS_MOVE_TYPE
	const BATTLE_VARS_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	const BATTLE_VARS_LAST_MOVE
	const BATTLE_VARS_LAST_MOVE_OPP
DEF NUM_BATTLE_VARS EQU const_value

; BattleVarLocations indexes (see home/battle_vars.asm)
	const_def
	const PLAYER_SUBSTATUS_1
	const ENEMY_SUBSTATUS_1
	const PLAYER_SUBSTATUS_2
	const ENEMY_SUBSTATUS_2
	const PLAYER_SUBSTATUS_3
	const ENEMY_SUBSTATUS_3
	const PLAYER_SUBSTATUS_4
	const ENEMY_SUBSTATUS_4
	const PLAYER_SUBSTATUS_5
	const ENEMY_SUBSTATUS_5
	const PLAYER_STATUS
	const ENEMY_STATUS
	const PLAYER_MOVE_ANIMATION
	const ENEMY_MOVE_ANIMATION
	const PLAYER_MOVE_EFFECT
	const ENEMY_MOVE_EFFECT
	const PLAYER_MOVE_POWER
	const ENEMY_MOVE_POWER
	const PLAYER_MOVE_TYPE
	const ENEMY_MOVE_TYPE
	const PLAYER_CUR_MOVE
	const ENEMY_CUR_MOVE
	const PLAYER_COUNTER_MOVE
	const ENEMY_COUNTER_MOVE
	const PLAYER_LAST_MOVE
	const ENEMY_LAST_MOVE
assert const_value % 2 == 0
DEF NUM_BATTLE_VAR_LOCATION_PAIRS EQU const_value / 2

; status condition bit flags
DEF SLP EQU %111
	const_def 3
	const PSN
	const BRN
	const FRZ
	const PAR

DEF ALL_STATUS EQU (1 << PSN) | (1 << BRN) | (1 << FRZ) | (1 << PAR) | SLP
DEF MON_TOXIC_F EQU 7

; wPlayerSubStatus1 or wEnemySubStatus1 bit flags
	const_def
	const SUBSTATUS_NIGHTMARE
	const SUBSTATUS_CURSE
	const SUBSTATUS_PROTECT
	const SUBSTATUS_UNUSED_1
	const SUBSTATUS_PERISH
	const SUBSTATUS_ENDURE ; not used
	const SUBSTATUS_ROLLOUT
	const SUBSTATUS_IN_LOVE

; wPlayerSubStatus2 or wEnemySubStatus2 bit flags
	const_def
	const SUBSTATUS_CURLED

; wPlayerSubStatus3 or wEnemySubStatus3 bit flags
	const_def
	const SUBSTATUS_UNUSED_2
	const SUBSTATUS_RAMPAGE
	const SUBSTATUS_IN_LOOP
	const SUBSTATUS_FLINCHED
	const SUBSTATUS_CHARGED
	const SUBSTATUS_UNDERGROUND
	const SUBSTATUS_FLYING
	const SUBSTATUS_CONFUSED

; wPlayerSubStatus4 or wEnemySubStatus4 bit flags
	const_def
	const SUBSTATUS_X_ACCURACY
	const SUBSTATUS_UNUSED_3
	const SUBSTATUS_FOCUS_ENERGY
	const_skip
	const SUBSTATUS_SUBSTITUTE
	const SUBSTATUS_RECHARGE
	const SUBSTATUS_UNUSED_4
	const SUBSTATUS_LEECH_SEED

; wPlayerSubStatus5 or wEnemySubStatus5 bit flags
	const_def
	const SUBSTATUS_TOXIC
	const_skip
	const_skip
	const SUBSTATUS_TRANSFORMED
	const SUBSTATUS_ENCORED
	const SUBSTATUS_LOCK_ON
	const SUBSTATUS_DESTINY_BOND
	const SUBSTATUS_CANT_RUN

; wPlayerScreens or wEnemyScreens bit flags
	const_def
	const SCREENS_SPIKES
	const_skip
	const SCREENS_SAFEGUARD
	const SCREENS_LIGHT_SCREEN
	const SCREENS_REFLECT
	const SCREENS_STEALTH_ROCK
	const SCREENS_TOXIC_SPIKES
	const SCREENS_STICKY_WEB

; values in wBattleWeather
	const_def
	const WEATHER_NONE
	const WEATHER_RAIN
	const WEATHER_SUN
	const WEATHER_SANDSTORM
	const WEATHER_HAIL
	const WEATHER_RAIN_END
	const WEATHER_SUN_END
	const WEATHER_SANDSTORM_END
	const WEATHER_HAIL_END

; wBattleAction
	const_def
	const BATTLEACTION_MOVE1
	const BATTLEACTION_MOVE2
	const BATTLEACTION_MOVE3
	const BATTLEACTION_MOVE4
	const BATTLEACTION_SWITCH1
	const BATTLEACTION_SWITCH2
	const BATTLEACTION_SWITCH3
	const BATTLEACTION_SWITCH4
	const BATTLEACTION_SWITCH5
	const BATTLEACTION_SWITCH6
	const_skip
	const_skip
	const_skip
	const BATTLEACTION_SKIPTURN
	const BATTLEACTION_STRUGGLE
	const BATTLEACTION_FORFEIT

; wBattlePlayerAction
	const_def
	const BATTLEPLAYERACTION_USEMOVE
	const BATTLEPLAYERACTION_USEITEM
	const BATTLEPLAYERACTION_SWITCH

; wBattleResult
	const_def
	const WIN
	const LOSE
	const DRAW

DEF BATTLERESULT_CAUGHT_CELEBI EQU 6
DEF BATTLERESULT_BOX_FULL EQU 7
DEF BATTLERESULT_BITMASK EQU (1 << BATTLERESULT_CAUGHT_CELEBI) | (1 << BATTLERESULT_BOX_FULL)

; link_battle_record struct
DEF LINK_BATTLE_RECORD_LENGTH EQU 2 + (NAME_LENGTH - 1) + 2 * 3
DEF NUM_LINK_BATTLE_RECORDS EQU 5

DEF FIELD_EFFECT_DURATION EQU 6
