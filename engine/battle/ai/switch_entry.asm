PreviewReserveEntry:
	newfarcall GetEnemySpecies
	newfarcall GetSwitchInEffect
	ld c, a
	ld hl, ReserveEntryWeather
	ld de, 2
	call IsInArray
	jr nc, .effect
	inc hl
	ld a, [hl]
	ld b, 255
	push bc
	newfarcall TryStartBattleWeather
	pop bc
.effect
	ld a, c
	cp SWITCH_IN_IMPOSTER
	jr c, .defensive_effects
	cp SWITCH_IN_DEFOG
	jp z, PreviewReserveDefog
	cp SWITCH_IN_HAZE
	jp z, PreviewReserveHaze
	cp SWITCH_IN_TRICK_ROOM
	jp z, PreviewReserveTrickRoom
	cp SWITCH_IN_STEALTH_ROCK
	jr z, .stealth_rock
	cp SWITCH_IN_DEFENSE_MODE
	jr z, .aegislash
	cp SWITCH_IN_SPEED_TOXIC_SPIKES
	jr z, .speed
	cp SWITCH_IN_SPEED_UP
	jr z, .speed
	cp SWITCH_IN_RAIN_SP_DEF
	jr z, .special_defense
	cp SWITCH_IN_TAUNT_SP_DEF
	jr z, .special_defense
	cp SWITCH_IN_SPECIAL_DEFENSE_UP
	jr z, .special_defense
	cp SWITCH_IN_TAUNT_SP_ATK
	jr z, .special_attack
	cp SWITCH_IN_SPECIAL_ATTACK_UP
	jr z, .special_attack
	cp SWITCH_IN_DEFENSE_UP
	ld a, DEFENSE
	jr z, .boost
	ld a, c
	cp SWITCH_IN_ATTACK_UP
	ld a, ATTACK
	jr z, .boost
	ld a, c
	cp SWITCH_IN_EVASION_UP
	ret nz
	ld a, EVASION
	jr .boost
.defensive_effects
	ld b, a
	and SWITCH_IN_ATTACK_DOWN | SWITCH_IN_SPECIAL_ATTACK_DOWN
	jr nz, .drop
	bit 2, b
	call nz, .reflect
	bit 3, b
	jr nz, .light_screen
	ret
.stealth_rock
	ld hl, wPlayerScreens
	set SCREENS_STEALTH_ROCK, [hl]
	ret
.aegislash
	ld a, BASE_STAT_LEVEL + 2
	ld [wEnemyDefLevel], a
	ld [wEnemySDefLevel], a
	jr ApplyReserveStatStages
.speed
	ld a, SPEED
	jr .boost
.special_defense
	ld a, SP_DEFENSE
	jr .boost
.special_attack
	ld a, SP_ATTACK
.boost
	ld hl, wEnemyStatLevels
	ld e, a
	ld d, 0
	add hl, de
	inc [hl]
	cp ACCURACY
	ret nc
	jr ApplyReserveStatStages
.drop
	push bc
	newfarcall PlayerHasClearBody
	pop bc
	ret c
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld hl, wPlayerAtkLevel
	bit 0, b
	call nz, .lower
	ld hl, wPlayerSAtkLevel
	bit 1, b
	call nz, .lower
	call SetPlayerTurn
	newfarjp CalcPlayerStats
.lower
	ld a, [hl]
	cp 1
	ret z
	dec [hl]
	ret
.reflect
	ld hl, wEnemyScreens
	bit SCREENS_REFLECT, [hl]
	ret nz
	set SCREENS_REFLECT, [hl]
	ld a, FIELD_EFFECT_DURATION
	ld [wEnemyReflectCount], a
	ret
.light_screen
	ld hl, wEnemyScreens
	bit SCREENS_LIGHT_SCREEN, [hl]
	ret nz
	set SCREENS_LIGHT_SCREEN, [hl]
	ld a, FIELD_EFFECT_DURATION
	ld [wEnemyLightScreenCount], a
	ret

ApplyReserveStatStages:
	ld hl, wEnemyStatLevels
	ld de, wEnemyMonStats
	ld bc, wEnemyMonStats
	ld a, NUM_BATTLE_STATS
	newfarjp CalcBattleStats

PreviewReserveHaze:
	call SetEnemyTurn
	newfarcall BattleTargetHasDeathEffectImmunity
	ret c
	ld a, BASE_STAT_LEVEL
	ld hl, wPlayerStatLevels
	ld bc, NUM_LEVEL_STATS
	call ByteFill
	call SetPlayerTurn
	newfarjp CalcPlayerStats

PreviewReserveDefog:
	ld a, [wBattleWeather]
	and a
	jr z, .screens
	xor a
	ld b, a
	newfarcall TryChangeBattleWeather
.screens
	call SetEnemyTurn
	newfarjp ClearDefogSwitchScreens

PreviewReserveTrickRoom:
	newfarjp TrySetSwitchInTrickRoom

ReserveEntryWeather:
	db SWITCH_IN_RAIN, WEATHER_RAIN
	db SWITCH_IN_RAIN_SP_DEF, WEATHER_RAIN
	db SWITCH_IN_SUN, WEATHER_SUN
	db SWITCH_IN_SAND, WEATHER_SANDSTORM
	db SWITCH_IN_HAIL_SEED, WEATHER_HAIL
	db SWITCH_IN_HAIL, WEATHER_HAIL
	db -1

AddForecastWeatherChip:
	ld a, [wBattleWeather]
	cp WEATHER_HAIL
	jr z, .hail
	cp WEATHER_SANDSTORM
	ret nz
	ld hl, wEnemyMonType1
	ld a, [hli]
	call .sand_immune
	ret z
	ld a, [hl]
	call .sand_immune
	ret z
	jr .damage
.hail
	ld a, [wEnemyMonType1]
	cp ICE
	ret z
	ld a, [wEnemyMonType2]
	cp ICE
	ret z
.damage
	push de
	ld a, 1
	newfarcall BattleSideHasMagicGuard
	jr c, .immune
	ld hl, wEnemyMonMaxHP
	call GetForecastSixteenthMaxHP
	pop hl
	add hl, bc
	ld d, h
	ld e, l
	ret
.immune
	pop de
	ret
.sand_immune
	cp ROCK
	ret z
	cp GROUND
	ret z
	cp STEEL
	ret

GetForecastSixteenthMaxHP:
	ld a, [hli]
	ld b, a
	ld c, [hl]
	srl b
	rr c
	jp DivideHPByEight
